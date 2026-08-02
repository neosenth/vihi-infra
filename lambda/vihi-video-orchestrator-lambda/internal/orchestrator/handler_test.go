package orchestrator

import (
	"testing"

	videov1 "git.xsenth.com/neosenth/vihi-gen-go/video/v1"
)

func TestParseIDsFromObjectKey(t *testing.T) {
	userID, videoID, err := parseIDsFromObjectKey("videos/user-1/video-2/source.mp4")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if userID != "user-1" || videoID != "video-2" {
		t.Fatalf("unexpected ids: %s %s", userID, videoID)
	}
}

func TestParseIDsFromObjectKeyWebM(t *testing.T) {
	userID, videoID, err := parseIDsFromObjectKey("videos/user-1/video-2/source.webm")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if userID != "user-1" || videoID != "video-2" {
		t.Fatalf("unexpected ids: %s %s", userID, videoID)
	}
}

func TestParseIDsFromObjectKey_Invalid(t *testing.T) {
	_, _, err := parseIDsFromObjectKey("videos/user-1/video-2/thumb/default.jpg")
	if err == nil {
		t.Fatal("expected error for invalid key")
	}
}

func TestMediaConvertInputUsesDefaultAudioAndAutoRotate(t *testing.T) {
	input := mediaConvertInput("s3://bucket/input/source.webm")

	if input.FileInput == nil || *input.FileInput != "s3://bucket/input/source.webm" {
		t.Fatalf("unexpected input uri: %#v", input.FileInput)
	}
	selector, ok := input.AudioSelectors["Audio Selector 1"]
	if !ok {
		t.Fatal("expected default audio selector")
	}
	if selector.DefaultSelection == "" {
		t.Fatal("expected default audio selection to be configured")
	}
	if input.VideoSelector == nil || input.VideoSelector.Rotate == "" {
		t.Fatal("expected video selector auto-rotate to be configured")
	}
}

func TestMediaConvertUserMetadataIncludesSourceDetails(t *testing.T) {
	metadata := mediaConvertUserMetadata("user-1", "video-2", ".webm", "video/webm")

	if metadata["user_id"] != "user-1" || metadata["video_id"] != "video-2" {
		t.Fatalf("missing base metadata: %#v", metadata)
	}
	if metadata["source_ext"] != ".webm" || metadata["source_content_type"] != "video/webm" {
		t.Fatalf("missing source metadata: %#v", metadata)
	}
}

func TestMapOutputToVideoFileEntry(t *testing.T) {
	e := mapOutputToVideoFileEntry("videos/u/v/hls/master.m3u8", 123, "bucket")
	if e == nil || e.FileType != videoFileTypeHLS {
		t.Fatalf("expected hls entry for master.m3u8, got %#v", e)
	}
	e = mapOutputToVideoFileEntry("videos/u/v/hls/main.m3u8", 456, "bucket")
	if e == nil || e.FileType != videoFileTypeHLS {
		t.Fatalf("expected hls entry for main.m3u8, got %#v", e)
	}
	e = mapOutputToVideoFileEntry("videos/u/v/audio/speech.flac", 789, "bucket")
	if e == nil || e.FileType != videoFileTypeAudio {
		t.Fatalf("expected audio entry for speech.flac, got %#v", e)
	}
	// Variant playlists are not registered
	e = mapOutputToVideoFileEntry("videos/u/v/hls/master_720p.m3u8", 123, "bucket")
	if e != nil {
		t.Fatalf("expected nil for variant playlist, got %#v", e)
	}
	// Thumbnail and VTT are not registered.
	e = mapOutputToVideoFileEntry("videos/u/v/thumbnails/a.jpg", 123, "bucket")
	if e != nil {
		t.Fatalf("expected nil for thumbnail, got %#v", e)
	}
	e = mapOutputToVideoFileEntry("videos/u/v/captions/en-IN.vtt", 123, "bucket")
	if e != nil {
		t.Fatalf("expected nil for vtt, got %#v", e)
	}
	e = mapOutputToVideoFileEntry("videos/u/v/audio/preview.flac", 123, "bucket")
	if e != nil {
		t.Fatalf("expected nil for non-speech audio, got %#v", e)
	}
}

func TestEntriesContainFileType(t *testing.T) {
	t.Parallel()

	entries := []*videov1.VideoFileEntry{
		{FileType: videoFileTypeHLS},
		{FileType: videoFileTypeAudio},
	}
	if !entriesContainFileType(entries, videoFileTypeHLS) {
		t.Fatal("expected hls entry to be detected")
	}
	if !entriesContainFileType(entries, videoFileTypeAudio) {
		t.Fatal("expected audio entry to be detected")
	}
	if entriesContainFileType(entries, "thumbnail") {
		t.Fatal("expected unrelated file type to be absent")
	}
}
