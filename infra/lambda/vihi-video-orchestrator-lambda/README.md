# vihi-video-orchestrator-lambda

Lambda orchestrator for the video pipeline:

- consumes queue-forwarded R2 object-create events
- copies source object from R2 input bucket to AWS S3 staging
- submits and monitors an AWS MediaConvert job
- copies produced outputs from S3 staging to R2 final bucket
- notifies `video-service` through gateway internal RPCs:
  - `InternalVideoService/BatchAddVideoFiles`
  - `InternalVideoService/UpdateVideoStatus`

## Required environment variables

- `AWS_REGION`
- `VIDEO_STAGING_BUCKET`
- `MEDIACONVERT_QUEUE_ARN`
- `MEDIACONVERT_ROLE_ARN`
- `MEDIACONVERT_JOB_TEMPLATE`
- `R2_ENDPOINT`
- `R2_REGION`
- `R2_ACCESS_KEY_ID`
- `R2_SECRET_ACCESS_KEY`
- `R2_INPUT_BUCKET`
- `R2_FINAL_BUCKET`
- `GATEWAY_BASE_URL`
- `SERVICE_JWT_SECRET`
- `SERVICE_JWT_ISSUER`
- `SERVICE_JWT_AUDIENCE`

## Build artifact

```bash
make zip
```

Upload `orchestrator.zip` to your artifact bucket and reference it from Terraform:

- `aws_video_lambda_artifact_bucket`
- `aws_video_lambda_artifact_key`
