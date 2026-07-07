package orchestrator

import (
	"context"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"log"
	"net/http"
	"path"
	"regexp"
	"strings"
	"time"

	"connectrpc.com/connect"
	"github.com/aws/aws-sdk-go-v2/aws"
	awsconfig "github.com/aws/aws-sdk-go-v2/config"
	"github.com/aws/aws-sdk-go-v2/credentials"
	"github.com/aws/aws-sdk-go-v2/service/mediaconvert"
	mediaconverttypes "github.com/aws/aws-sdk-go-v2/service/mediaconvert/types"
	"github.com/aws/aws-sdk-go-v2/service/s3"
	"github.com/aws/smithy-go"
	"github.com/golang-jwt/jwt/v5"

	videov1 "git.xsenth.com/neosenth/vihi-gen-go/video/v1"
	"git.xsenth.com/neosenth/vihi-gen-go/video/v1/videov1connect"

	"vihi-video-orchestrator-lambda/internal/config"
)

var uploadKeyPattern = regexp.MustCompile(`^videos/([^/]+)/([^/]+)/source\.[a-zA-Z0-9]+$`)

const (
	videoFileTypeHLS   = "hls"
	videoFileTypeAudio = "audio"

	speechAudioRelativeKey = "audio/speech.flac"
)

type Handler struct {
	cfg *config.Config

	stagingS3  *s3.Client
	r2S3       *s3.Client
	mcClient   *mediaconvert.Client
	videoAPI   videov1connect.InternalVideoServiceClient
	httpClient *http.Client
}

func New(ctx context.Context, cfg *config.Config) (*Handler, error) {
	awsCfg, err := awsconfig.LoadDefaultConfig(ctx, awsconfig.WithRegion(cfg.AWSRegion))
	if err != nil {
		return nil, fmt.Errorf("load aws config: %w", err)
	}
	staging := s3.NewFromConfig(awsCfg)

	r2Cfg, err := awsconfig.LoadDefaultConfig(ctx,
		awsconfig.WithRegion(cfg.R2Region),
		awsconfig.WithCredentialsProvider(credentials.NewStaticCredentialsProvider(
			cfg.R2AccessKeyID,
			cfg.R2SecretKey,
			"",
		)),
	)
	if err != nil {
		return nil, fmt.Errorf("load r2 aws-compatible config: %w", err)
	}
	r2Client := s3.NewFromConfig(r2Cfg, func(o *s3.Options) {
		o.BaseEndpoint = aws.String(cfg.R2Endpoint)
		o.UsePathStyle = true
	})

	mcClient, err := newMediaConvertClient(ctx, awsCfg)
	if err != nil {
		return nil, err
	}

	httpClient := &http.Client{Timeout: 30 * time.Second}
	videoClient := videov1connect.NewInternalVideoServiceClient(httpClient, cfg.GatewayBaseURL)

	return &Handler{
		cfg:        cfg,
		stagingS3:  staging,
		r2S3:       r2Client,
		mcClient:   mcClient,
		videoAPI:   videoClient,
		httpClient: httpClient,
	}, nil
}

func newMediaConvertClient(ctx context.Context, awsCfg aws.Config) (*mediaconvert.Client, error) {
	tmpClient := mediaconvert.NewFromConfig(awsCfg)
	endpoints, err := tmpClient.DescribeEndpoints(ctx, &mediaconvert.DescribeEndpointsInput{MaxResults: aws.Int32(1)})
	if err != nil {
		return nil, fmt.Errorf("describe mediaconvert endpoints: %w", err)
	}
	if len(endpoints.Endpoints) == 0 || endpoints.Endpoints[0].Url == nil || *endpoints.Endpoints[0].Url == "" {
		return nil, errors.New("mediaconvert endpoint discovery returned no endpoint")
	}
	endpointURL := *endpoints.Endpoints[0].Url

	return mediaconvert.NewFromConfig(awsCfg, func(o *mediaconvert.Options) {
		o.BaseEndpoint = aws.String(endpointURL)
	}), nil
}

type WorkerEnvelope struct {
	EventID string          `json:"event_id"`
	Payload json.RawMessage `json:"payload"`
}

type SourceObject struct {
	Bucket string
	Key    string
}

type MediaConvertStateChangeEvent struct {
	Source     string `json:"source"`
	DetailType string `json:"detail-type"`
	Detail     struct {
		JobID        string            `json:"jobId"`
		Status       string            `json:"status"`
		UserMetadata map[string]string `json:"userMetadata"`
	} `json:"detail"`
}

func (h *Handler) Handle(ctx context.Context, raw json.RawMessage) error {
	var mcEvent MediaConvertStateChangeEvent
	if err := json.Unmarshal(raw, &mcEvent); err == nil {
		if strings.EqualFold(mcEvent.Source, "aws.mediaconvert") &&
			strings.EqualFold(mcEvent.DetailType, "MediaConvert Job State Change") {
			return h.handleMediaConvertStateChange(ctx, &mcEvent)
		}
	}

	return h.handleUploadSubmission(ctx, raw)
}

func (h *Handler) handleUploadSubmission(ctx context.Context, raw json.RawMessage) error {
	var envelope WorkerEnvelope
	if err := json.Unmarshal(raw, &envelope); err != nil {
		return fmt.Errorf("parse worker envelope: %w", err)
	}

	source, err := extractSourceObject(envelope.Payload)
	if err != nil {
		return fmt.Errorf("extract source object: %w", err)
	}
	if source.Bucket != h.cfg.R2InputBucket {
		log.Printf("Ignoring event for non-input bucket: %s", source.Bucket)
		return nil
	}

	userID, videoID, err := parseIDsFromObjectKey(source.Key)
	if err != nil {
		return fmt.Errorf("parse ids from key %s: %w", source.Key, err)
	}

	if err := h.copyR2ToR2(ctx, h.cfg.R2InputBucket, source.Key, h.cfg.R2FinalBucket, source.Key); err != nil {
		log.Printf("warning: failed to copy source to media bucket for video=%s: %v", videoID, err)
	}

	finalManifestKey := path.Join("videos", userID, videoID, "hls", "master.m3u8")
	alreadyFinalized, err := h.r2ObjectExists(ctx, h.cfg.R2FinalBucket, finalManifestKey)
	if err != nil {
		return fmt.Errorf("check destination manifest: %w", err)
	}
	if alreadyFinalized {
		log.Printf("Skipping submit for video=%s, manifest already exists (%s); re-registering final outputs", videoID, finalManifestKey)
		return h.registerExistingFinalOutputs(ctx, userID, videoID)
	}

	// Preserve extension from source key (e.g. .mp4, .mov) for MediaConvert
	ext := path.Ext(source.Key)
	if ext == "" {
		ext = ".mp4"
	}
	inputKey := path.Join(h.cfg.StagingInputPrefix, videoID, "source"+ext)
	outputPrefix := path.Join(h.cfg.StagingOutputPrefix, videoID) + "/"
	outputURI := fmt.Sprintf("s3://%s/%s", h.cfg.VideoStagingBucket, outputPrefix)

	sourceContentType, err := h.copyR2ToStaging(ctx, source.Bucket, source.Key, inputKey)
	if err != nil {
		_ = h.updateVideoStatus(ctx, videoID, videov1.VideoStatus_VIDEO_STATUS_FAILED, "copy input failed")
		return fmt.Errorf("copy input to staging: %w", err)
	}

	jobID, err := h.submitMediaConvert(
		ctx,
		fmt.Sprintf("s3://%s/%s", h.cfg.VideoStagingBucket, inputKey),
		outputURI,
		userID,
		videoID,
		jobClientRequestToken(source.Key, videoID),
		ext,
		sourceContentType,
	)
	if err != nil {
		_ = h.updateVideoStatus(ctx, videoID, videov1.VideoStatus_VIDEO_STATUS_FAILED, "mediaconvert submit failed")
		return fmt.Errorf("submit mediaconvert: %w", err)
	}

	if err := h.updateVideoStatus(ctx, videoID, videov1.VideoStatus_VIDEO_STATUS_PROCESSING, ""); err != nil {
		log.Printf("warning: failed to mark processing: %v", err)
	}

	log.Printf("Submitted MediaConvert job=%s for video=%s source_ext=%s source_content_type=%s", jobID, videoID, ext, sourceContentType)
	return nil
}

func (h *Handler) handleMediaConvertStateChange(ctx context.Context, event *MediaConvertStateChangeEvent) error {
	if event.Detail.JobID == "" {
		log.Printf("warning: mediaconvert state-change event missing jobId")
		return nil
	}

	switch strings.ToUpper(event.Detail.Status) {
	case "ERROR", "CANCELED":
		videoID := event.Detail.UserMetadata["video_id"]
		if videoID != "" {
			if err := h.updateVideoStatus(ctx, videoID, videov1.VideoStatus_VIDEO_STATUS_FAILED, "mediaconvert job failed"); err != nil {
				log.Printf("warning: failed to mark failed for %s: %v", videoID, err)
			}
		}
		log.Printf("MediaConvert job=%s ended with status=%s", event.Detail.JobID, event.Detail.Status)
		return nil
	case "COMPLETE":
		// Continue below.
	default:
		// Ignore transitional statuses.
		return nil
	}

	jobResp, err := h.mcClient.GetJob(ctx, &mediaconvert.GetJobInput{Id: aws.String(event.Detail.JobID)})
	if err != nil {
		return fmt.Errorf("get mediaconvert job %s: %w", event.Detail.JobID, err)
	}
	if jobResp.Job == nil {
		log.Printf("warning: mediaconvert job=%s missing from GetJob response", event.Detail.JobID)
		return nil
	}
	if jobResp.Job.Status != mediaconverttypes.JobStatusComplete {
		log.Printf("Ignoring mediaconvert job=%s with status=%s", event.Detail.JobID, jobResp.Job.Status)
		return nil
	}

	userID := jobResp.Job.UserMetadata["user_id"]
	videoID := jobResp.Job.UserMetadata["video_id"]
	if userID == "" || videoID == "" {
		log.Printf("warning: mediaconvert job=%s missing user_id/video_id metadata", event.Detail.JobID)
		return nil
	}

	finalManifestKey := path.Join("videos", userID, videoID, "hls", "master.m3u8")
	alreadyFinalized, err := h.r2ObjectExists(ctx, h.cfg.R2FinalBucket, finalManifestKey)
	if err != nil {
		return fmt.Errorf("check destination manifest: %w", err)
	}
	if alreadyFinalized {
		log.Printf("Final manifest already exists for video=%s (%s); retrying final output registration", videoID, finalManifestKey)
	}

	outputPrefix := path.Join(h.cfg.StagingOutputPrefix, videoID) + "/"
	entries, err := h.copyOutputsToR2AndBuildEntries(ctx, outputPrefix, userID, videoID)
	if err != nil {
		if alreadyFinalized {
			log.Printf("warning: failed to recopy staging outputs for already-finalized video=%s: %v; registering existing final outputs", videoID, err)
			return h.registerExistingFinalOutputs(ctx, userID, videoID)
		}
		_ = h.updateVideoStatus(ctx, videoID, videov1.VideoStatus_VIDEO_STATUS_FAILED, "output copy failed")
		return fmt.Errorf("copy outputs to r2: %w", err)
	}
	if len(entries) == 0 {
		if alreadyFinalized {
			log.Printf("warning: no staging output entries found for already-finalized video=%s; registering existing final outputs", videoID)
			return h.registerExistingFinalOutputs(ctx, userID, videoID)
		}
		_ = h.updateVideoStatus(ctx, videoID, videov1.VideoStatus_VIDEO_STATUS_FAILED, "processed outputs missing required manifest")
		return fmt.Errorf("no finalizable output entries generated for video=%s", videoID)
	}
	if entriesContainFileType(entries, videoFileTypeHLS) && !entriesContainFileType(entries, videoFileTypeAudio) {
		log.Printf("warning: MediaConvert outputs for video=%s missing speech audio at %s; playback will continue without captions",
			videoID,
			path.Join("videos", userID, videoID, speechAudioRelativeKey))
	}
	if err := h.batchAddVideoFiles(ctx, videoID, entries); err != nil {
		_ = h.updateVideoStatus(ctx, videoID, videov1.VideoStatus_VIDEO_STATUS_FAILED, "register processed outputs failed")
		return fmt.Errorf("finalize processed files for %s: %w", videoID, err)
	}

	log.Printf("Finalized MediaConvert job=%s for video=%s", event.Detail.JobID, videoID)
	return nil
}

func (h *Handler) copyR2ToR2(ctx context.Context, srcBucket, srcKey, destBucket, destKey string) error {
	copySource := fmt.Sprintf("%s/%s", srcBucket, srcKey)
	_, err := h.r2S3.CopyObject(ctx, &s3.CopyObjectInput{
		Bucket:     aws.String(destBucket),
		Key:        aws.String(destKey),
		CopySource: aws.String(copySource),
	})
	return err
}

func (h *Handler) copyR2ToStaging(ctx context.Context, bucket, key, stagingKey string) (string, error) {
	obj, err := h.r2S3.GetObject(ctx, &s3.GetObjectInput{
		Bucket: aws.String(bucket),
		Key:    aws.String(key),
	})
	if err != nil {
		return "", err
	}
	defer obj.Body.Close()

	contentType := ""
	if obj.ContentType != nil {
		contentType = strings.TrimSpace(*obj.ContentType)
	}

	input := &s3.PutObjectInput{
		Bucket:      aws.String(h.cfg.VideoStagingBucket),
		Key:         aws.String(stagingKey),
		Body:        obj.Body,
		ContentType: obj.ContentType,
	}
	if obj.ContentLength != nil && *obj.ContentLength > 0 {
		input.ContentLength = obj.ContentLength
	}

	_, err = h.stagingS3.PutObject(ctx, input)
	if err != nil {
		return contentType, err
	}
	return contentType, nil
}

func (h *Handler) submitMediaConvert(ctx context.Context, inputURI, outputURI, userID, videoID, clientRequestToken, sourceExt, sourceContentType string) (string, error) {
	resp, err := h.mcClient.CreateJob(ctx, &mediaconvert.CreateJobInput{
		Queue:              aws.String(h.cfg.MediaConvertQueueARN),
		Role:               aws.String(h.cfg.MediaConvertRoleARN),
		JobTemplate:        aws.String(h.cfg.MediaConvertJobTemplate),
		ClientRequestToken: aws.String(clientRequestToken),
		UserMetadata:       mediaConvertUserMetadata(userID, videoID, sourceExt, sourceContentType),
		Settings: &mediaconverttypes.JobSettings{
			Inputs: []mediaconverttypes.Input{
				mediaConvertInput(inputURI),
			},
			OutputGroups: []mediaconverttypes.OutputGroup{
				{
					OutputGroupSettings: &mediaconverttypes.OutputGroupSettings{
						Type: mediaconverttypes.OutputGroupTypeHlsGroupSettings,
						HlsGroupSettings: &mediaconverttypes.HlsGroupSettings{
							Destination: aws.String(outputURI + "hls/master"),
						},
					},
				},
				{
					OutputGroupSettings: &mediaconverttypes.OutputGroupSettings{
						Type: mediaconverttypes.OutputGroupTypeFileGroupSettings,
						FileGroupSettings: &mediaconverttypes.FileGroupSettings{
							Destination: aws.String(outputURI + "audio/speech"),
						},
					},
				},
			},
		},
	})
	if err != nil {
		return "", err
	}
	if resp.Job == nil || resp.Job.Id == nil {
		return "", errors.New("mediaconvert returned empty job id")
	}
	return *resp.Job.Id, nil
}

func mediaConvertUserMetadata(userID, videoID, sourceExt, sourceContentType string) map[string]string {
	metadata := map[string]string{
		"user_id":  userID,
		"video_id": videoID,
	}
	if trimmed := strings.TrimSpace(sourceExt); trimmed != "" {
		metadata["source_ext"] = trimmed
	}
	if trimmed := strings.TrimSpace(sourceContentType); trimmed != "" {
		metadata["source_content_type"] = trimmed
	}
	return metadata
}

func mediaConvertInput(inputURI string) mediaconverttypes.Input {
	return mediaconverttypes.Input{
		FileInput: aws.String(inputURI),
		AudioSelectors: map[string]mediaconverttypes.AudioSelector{
			"Audio Selector 1": {
				DefaultSelection: mediaconverttypes.AudioDefaultSelectionDefault,
			},
		},
		VideoSelector: &mediaconverttypes.VideoSelector{
			Rotate: mediaconverttypes.InputRotateAuto,
		},
	}
}

func (h *Handler) copyOutputsToR2AndBuildEntries(ctx context.Context, stagingOutputPrefix, userID, videoID string) ([]*videov1.VideoFileEntry, error) {
	paginator := s3.NewListObjectsV2Paginator(h.stagingS3, &s3.ListObjectsV2Input{
		Bucket: aws.String(h.cfg.VideoStagingBucket),
		Prefix: aws.String(stagingOutputPrefix),
	})

	entries := make([]*videov1.VideoFileEntry, 0)
	for paginator.HasMorePages() {
		list, err := paginator.NextPage(ctx)
		if err != nil {
			return nil, err
		}
		for _, obj := range list.Contents {
			if obj.Key == nil || strings.HasSuffix(*obj.Key, "/") {
				continue
			}
			srcKey := *obj.Key
			rel := strings.TrimPrefix(srcKey, stagingOutputPrefix)
			destKey := path.Join("videos", userID, videoID, rel)

			srcObj, err := h.stagingS3.GetObject(ctx, &s3.GetObjectInput{
				Bucket: aws.String(h.cfg.VideoStagingBucket),
				Key:    aws.String(srcKey),
			})
			if err != nil {
				return nil, fmt.Errorf("get staging object %s: %w", srcKey, err)
			}

			putInput := &s3.PutObjectInput{
				Bucket:      aws.String(h.cfg.R2FinalBucket),
				Key:         aws.String(destKey),
				Body:        srcObj.Body,
				ContentType: srcObj.ContentType,
			}
			if srcObj.ContentLength != nil && *srcObj.ContentLength > 0 {
				putInput.ContentLength = srcObj.ContentLength
			}

			_, err = h.r2S3.PutObject(ctx, putInput)
			_ = srcObj.Body.Close()
			if err != nil {
				return nil, fmt.Errorf("put to r2 %s: %w", destKey, err)
			}

			size := int64(0)
			if obj.Size != nil {
				size = *obj.Size
			}
			entry := mapOutputToVideoFileEntry(destKey, size, h.cfg.R2FinalBucket)
			if entry != nil {
				entries = append(entries, entry)
			}
		}
	}

	return entries, nil
}

func (h *Handler) registerExistingFinalOutputs(ctx context.Context, userID, videoID string) error {
	entries, err := h.existingFinalOutputEntries(ctx, userID, videoID)
	if err != nil {
		return err
	}
	if len(entries) == 0 {
		return fmt.Errorf("no existing final output entries found for video=%s", videoID)
	}
	if entriesContainFileType(entries, videoFileTypeHLS) && !entriesContainFileType(entries, videoFileTypeAudio) {
		log.Printf("warning: existing final outputs for video=%s missing speech audio at %s; playback will continue without captions",
			videoID,
			path.Join("videos", userID, videoID, speechAudioRelativeKey))
	}
	if err := h.batchAddVideoFiles(ctx, videoID, entries); err != nil {
		return fmt.Errorf("register existing final outputs for %s: %w", videoID, err)
	}
	return nil
}

func (h *Handler) existingFinalOutputEntries(ctx context.Context, userID, videoID string) ([]*videov1.VideoFileEntry, error) {
	manifestKey := path.Join("videos", userID, videoID, "hls", "master.m3u8")
	manifestSize, manifestExists, err := h.r2ObjectSize(ctx, h.cfg.R2FinalBucket, manifestKey)
	if err != nil {
		return nil, fmt.Errorf("check existing final manifest: %w", err)
	}
	if !manifestExists {
		return nil, fmt.Errorf("existing final manifest missing for video=%s", videoID)
	}

	entries := []*videov1.VideoFileEntry{
		mapOutputToVideoFileEntry(manifestKey, manifestSize, h.cfg.R2FinalBucket),
	}

	audioKey := path.Join("videos", userID, videoID, speechAudioRelativeKey)
	audioSize, audioExists, err := h.r2ObjectSize(ctx, h.cfg.R2FinalBucket, audioKey)
	if err != nil {
		return nil, fmt.Errorf("check existing speech audio: %w", err)
	}
	if audioExists {
		entries = append(entries, mapOutputToVideoFileEntry(audioKey, audioSize, h.cfg.R2FinalBucket))
	}

	filtered := entries[:0]
	for _, entry := range entries {
		if entry != nil {
			filtered = append(filtered, entry)
		}
	}
	return filtered, nil
}

// mapOutputToVideoFileEntry registers only final artifacts that video-service needs.
// Variant playlists, VTT, thumbnails, and intermediate files are intentionally skipped.
func mapOutputToVideoFileEntry(objectKey string, objectSize int64, bucket string) *videov1.VideoFileEntry {
	lower := strings.ToLower(objectKey)
	if strings.HasSuffix(lower, "/"+speechAudioRelativeKey) {
		return &videov1.VideoFileEntry{
			FileType: videoFileTypeAudio,
			S3Bucket: bucket,
			S3Key:    objectKey,
			FileSize: objectSize,
		}
	}
	if !strings.HasSuffix(lower, ".m3u8") {
		return nil
	}
	// Only register master playlist (standard naming)
	if !strings.HasSuffix(lower, "master.m3u8") && !strings.HasSuffix(lower, "main.m3u8") {
		return nil // Skip variant playlists
	}
	return &videov1.VideoFileEntry{
		FileType: videoFileTypeHLS,
		S3Bucket: bucket,
		S3Key:    objectKey,
		FileSize: objectSize,
	}
}

func entriesContainFileType(entries []*videov1.VideoFileEntry, fileType string) bool {
	for _, entry := range entries {
		if entry != nil && entry.FileType == fileType {
			return true
		}
	}
	return false
}

func (h *Handler) batchAddVideoFiles(ctx context.Context, videoID string, entries []*videov1.VideoFileEntry) error {
	token, err := h.signServiceJWT()
	if err != nil {
		return err
	}
	req := connect.NewRequest(&videov1.BatchAddVideoFilesRequest{
		VideoId: videoID,
		Files:   entries,
	})
	req.Header().Set("Authorization", "Bearer "+token)
	resp, err := h.videoAPI.BatchAddVideoFiles(ctx, req)
	if err != nil {
		return err
	}
	if !resp.Msg.Success {
		return errors.New("batch add video files returned success=false")
	}
	return nil
}

func (h *Handler) updateVideoStatus(ctx context.Context, videoID string, status videov1.VideoStatus, errMsg string) error {
	token, err := h.signServiceJWT()
	if err != nil {
		return err
	}
	req := connect.NewRequest(&videov1.UpdateVideoStatusRequest{
		VideoId: videoID,
		Status:  status,
	})
	if errMsg != "" {
		req.Msg.ErrorMessage = &errMsg
	}
	req.Header().Set("Authorization", "Bearer "+token)

	resp, err := h.videoAPI.UpdateVideoStatus(ctx, req)
	if err != nil {
		return err
	}
	if !resp.Msg.Success {
		return errors.New("update video status returned success=false")
	}
	return nil
}

func (h *Handler) signServiceJWT() (string, error) {
	now := time.Now()
	claims := jwt.MapClaims{
		"iss":          h.cfg.ServiceJWTIssuer,
		"aud":          h.cfg.ServiceJWTAudience,
		"sub":          h.cfg.ServiceJWTSubject,
		"service_name": h.cfg.ServiceName,
		"iat":          now.Unix(),
		"exp":          now.Add(5 * time.Minute).Unix(),
		"jti":          fmt.Sprintf("%d", now.UnixNano()),
	}
	t := jwt.NewWithClaims(jwt.SigningMethodHS256, claims)
	return t.SignedString([]byte(h.cfg.ServiceJWTSecret))
}

func extractSourceObject(raw json.RawMessage) (*SourceObject, error) {
	var direct struct {
		Bucket string `json:"bucket"`
		Key    string `json:"key"`
		Object struct {
			Key string `json:"key"`
		} `json:"object"`
	}
	_ = json.Unmarshal(raw, &direct)
	if direct.Bucket != "" && direct.Key != "" {
		return &SourceObject{Bucket: direct.Bucket, Key: direct.Key}, nil
	}
	if direct.Bucket != "" && direct.Object.Key != "" {
		return &SourceObject{Bucket: direct.Bucket, Key: direct.Object.Key}, nil
	}

	var wrapped struct {
		Records []struct {
			Bucket string `json:"bucket"`
			Object struct {
				Key string `json:"key"`
			} `json:"object"`
		} `json:"records"`
	}
	if err := json.Unmarshal(raw, &wrapped); err == nil && len(wrapped.Records) > 0 {
		if wrapped.Records[0].Bucket != "" && wrapped.Records[0].Object.Key != "" {
			return &SourceObject{
				Bucket: wrapped.Records[0].Bucket,
				Key:    wrapped.Records[0].Object.Key,
			}, nil
		}
	}

	return nil, errors.New("no source object found in payload")
}

func parseIDsFromObjectKey(key string) (string, string, error) {
	m := uploadKeyPattern.FindStringSubmatch(key)
	if len(m) != 3 {
		return "", "", errors.New("object key does not match expected upload key format")
	}
	return m[1], m[2], nil
}

func jobClientRequestToken(sourceKey, videoID string) string {
	sum := sha256.Sum256([]byte(videoID + ":" + sourceKey))
	return "vihi-" + hex.EncodeToString(sum[:16])
}

func (h *Handler) r2ObjectExists(ctx context.Context, bucket, key string) (bool, error) {
	_, exists, err := h.r2ObjectSize(ctx, bucket, key)
	return exists, err
}

func (h *Handler) r2ObjectSize(ctx context.Context, bucket, key string) (int64, bool, error) {
	head, err := h.r2S3.HeadObject(ctx, &s3.HeadObjectInput{
		Bucket: aws.String(bucket),
		Key:    aws.String(key),
	})
	if err == nil {
		size := int64(0)
		if head.ContentLength != nil {
			size = *head.ContentLength
		}
		return size, true, nil
	}

	var apiErr smithy.APIError
	if errors.As(err, &apiErr) {
		code := apiErr.ErrorCode()
		if code == "NotFound" || code == "NoSuchKey" {
			return 0, false, nil
		}
	}
	return 0, false, err
}
