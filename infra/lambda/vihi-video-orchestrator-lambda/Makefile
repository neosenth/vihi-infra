SHELL := /bin/bash

.PHONY: test build zip

test:
	@go test ./...

build:
	@GOOS=linux GOARCH=amd64 CGO_ENABLED=0 go build -o bootstrap ./cmd/lambda

zip: build
	@rm -f orchestrator.zip
	@zip -q orchestrator.zip bootstrap
	@echo "Created orchestrator.zip"
