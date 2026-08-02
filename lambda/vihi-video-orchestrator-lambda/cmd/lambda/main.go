package main

import (
	"context"
	"encoding/base64"
	"encoding/json"
	"fmt"
	"log"
	"strings"

	"github.com/aws/aws-lambda-go/lambda"

	"vihi-video-orchestrator-lambda/internal/config"
	"vihi-video-orchestrator-lambda/internal/orchestrator"
)

type functionURLRequest struct {
	Body            string            `json:"body"`
	Headers         map[string]string `json:"headers"`
	IsBase64Encoded bool              `json:"isBase64Encoded"`
}

type functionURLResponse struct {
	StatusCode int               `json:"statusCode"`
	Headers    map[string]string `json:"headers,omitempty"`
	Body       string            `json:"body,omitempty"`
}

func normalizeEvent(raw json.RawMessage, bearerToken string) (json.RawMessage, bool, error) {
	var fnReq functionURLRequest
	if err := json.Unmarshal(raw, &fnReq); err != nil {
		return raw, false, nil
	}
	if fnReq.Body == "" {
		return raw, false, nil
	}

	if bearerToken != "" {
		authHeader := ""
		for k, v := range fnReq.Headers {
			if strings.EqualFold(k, "Authorization") {
				authHeader = strings.TrimSpace(v)
				break
			}
		}
		expected := "Bearer " + bearerToken
		if authHeader != expected {
			return nil, true, fmt.Errorf("unauthorized")
		}
	}

	payload := fnReq.Body
	if fnReq.IsBase64Encoded {
		decoded, err := base64.StdEncoding.DecodeString(payload)
		if err != nil {
			return nil, true, fmt.Errorf("decode base64 body: %w", err)
		}
		payload = string(decoded)
	}
	return json.RawMessage(payload), true, nil
}

func main() {
	ctx := context.Background()
	cfg, err := config.Load()
	if err != nil {
		log.Fatalf("load config: %v", err)
	}

	handler, err := orchestrator.New(ctx, cfg)
	if err != nil {
		log.Fatalf("init orchestrator: %v", err)
	}

	lambda.Start(func(ctx context.Context, event json.RawMessage) (any, error) {
		normalized, isHTTPEvent, err := normalizeEvent(event, cfg.WorkerIngestToken)
		if err != nil {
			if isHTTPEvent {
				return functionURLResponse{StatusCode: 401, Body: "Unauthorized"}, nil
			}
			return nil, err
		}
		if err := handler.Handle(ctx, normalized); err != nil {
			if isHTTPEvent {
				return functionURLResponse{StatusCode: 500, Body: "Processing failed"}, nil
			}
			return nil, err
		}
		if isHTTPEvent {
			return functionURLResponse{StatusCode: 202, Body: "Accepted"}, nil
		}
		return nil, nil
	})
}
