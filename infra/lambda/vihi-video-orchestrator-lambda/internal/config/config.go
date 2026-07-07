package config

import (
	"fmt"
	"os"
	"strconv"
	"time"
)

type Config struct {
	AWSRegion                string
	VideoStagingBucket       string
	MediaConvertQueueARN     string
	MediaConvertRoleARN      string
	MediaConvertJobTemplate  string
	MediaConvertPollInterval time.Duration
	MediaConvertJobTimeout   time.Duration

	R2Endpoint    string
	R2Region      string
	R2AccessKeyID string
	R2SecretKey   string
	R2InputBucket string
	R2FinalBucket string

	GatewayBaseURL     string
	ServiceJWTSecret   string
	ServiceJWTIssuer   string
	ServiceJWTAudience string
	ServiceJWTSubject  string
	ServiceName        string
	WorkerIngestToken  string

	StagingInputPrefix  string
	StagingOutputPrefix string
}

func Load() (*Config, error) {
	cfg := &Config{
		AWSRegion:                getEnv("AWS_REGION", "ap-south-1"),
		VideoStagingBucket:       getEnv("VIDEO_STAGING_BUCKET", ""),
		MediaConvertQueueARN:     getEnv("MEDIACONVERT_QUEUE_ARN", ""),
		MediaConvertRoleARN:      getEnv("MEDIACONVERT_ROLE_ARN", ""),
		MediaConvertJobTemplate:  getEnv("MEDIACONVERT_JOB_TEMPLATE", ""),
		MediaConvertPollInterval: getEnvDuration("MEDIACONVERT_POLL_INTERVAL", 15*time.Second),
		MediaConvertJobTimeout:   getEnvDuration("MEDIACONVERT_JOB_TIMEOUT", 45*time.Minute),
		R2Endpoint:               getEnv("R2_ENDPOINT", ""),
		R2Region:                 getEnv("R2_REGION", "auto"),
		R2AccessKeyID:            getEnv("R2_ACCESS_KEY_ID", ""),
		R2SecretKey:              getEnv("R2_SECRET_ACCESS_KEY", ""),
		R2InputBucket:            getEnv("R2_INPUT_BUCKET", ""),
		R2FinalBucket:            getEnv("R2_FINAL_BUCKET", ""),
		GatewayBaseURL:           getEnv("GATEWAY_BASE_URL", ""),
		ServiceJWTSecret:         getEnv("SERVICE_JWT_SECRET", ""),
		ServiceJWTIssuer:         getEnv("SERVICE_JWT_ISSUER", "vihi-video-orchestrator"),
		ServiceJWTAudience:       getEnv("SERVICE_JWT_AUDIENCE", "vihi-gateway"),
		ServiceJWTSubject:        getEnv("SERVICE_JWT_SUBJECT", "video-orchestrator-lambda"),
		ServiceName:              getEnv("SERVICE_NAME", "video-orchestrator"),
		WorkerIngestToken:        getEnv("WORKER_INGEST_BEARER_TOKEN", ""),
		StagingInputPrefix:       getEnv("STAGING_INPUT_PREFIX", "staging/input"),
		StagingOutputPrefix:      getEnv("STAGING_OUTPUT_PREFIX", "staging/output"),
	}
	if err := cfg.Validate(); err != nil {
		return nil, err
	}
	return cfg, nil
}

func (c *Config) Validate() error {
	required := map[string]string{
		"VIDEO_STAGING_BUCKET":      c.VideoStagingBucket,
		"MEDIACONVERT_QUEUE_ARN":    c.MediaConvertQueueARN,
		"MEDIACONVERT_ROLE_ARN":     c.MediaConvertRoleARN,
		"MEDIACONVERT_JOB_TEMPLATE": c.MediaConvertJobTemplate,
		"R2_ENDPOINT":               c.R2Endpoint,
		"R2_ACCESS_KEY_ID":          c.R2AccessKeyID,
		"R2_SECRET_ACCESS_KEY":      c.R2SecretKey,
		"R2_INPUT_BUCKET":           c.R2InputBucket,
		"R2_FINAL_BUCKET":           c.R2FinalBucket,
		"GATEWAY_BASE_URL":          c.GatewayBaseURL,
		"SERVICE_JWT_SECRET":        c.ServiceJWTSecret,
	}
	for k, v := range required {
		if v == "" {
			return fmt.Errorf("%s is required", k)
		}
	}
	return nil
}

func getEnv(key, fallback string) string {
	v := os.Getenv(key)
	if v == "" {
		return fallback
	}
	return v
}

func getEnvDuration(key string, fallback time.Duration) time.Duration {
	if v := os.Getenv(key); v != "" {
		d, err := time.ParseDuration(v)
		if err == nil {
			return d
		}
	}
	return fallback
}

func getEnvInt(key string, fallback int) int {
	if v := os.Getenv(key); v != "" {
		if i, err := strconv.Atoi(v); err == nil {
			return i
		}
	}
	return fallback
}
