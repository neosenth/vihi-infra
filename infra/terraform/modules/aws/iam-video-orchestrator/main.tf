terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

data "aws_iam_policy_document" "assume_lambda" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "this" {
  name               = var.role_name
  assume_role_policy = data.aws_iam_policy_document.assume_lambda.json
  tags               = var.tags
}

data "aws_iam_policy_document" "inline_policy" {
  statement {
    sid    = "AllowCloudWatchLogs"
    effect = "Allow"
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    resources = ["arn:aws:logs:*:*:*"]
  }

  statement {
    sid    = "AllowS3StagingAccess"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:ListBucket"
    ]
    resources = [
      var.staging_bucket_arn,
      "${var.staging_bucket_arn}/*"
    ]
  }

  statement {
    sid    = "AllowMediaConvertJobControl"
    effect = "Allow"
    actions = [
      "mediaconvert:CreateJob",
      "mediaconvert:GetJob",
      "mediaconvert:ListJobs",
      "mediaconvert:DescribeEndpoints"
    ]
    resources = ["*"]
  }

  statement {
    sid       = "AllowQueueUsage"
    effect    = "Allow"
    actions   = ["mediaconvert:DescribeQueues"]
    resources = [var.mediaconvert_queue_arn]
  }

  statement {
    sid    = "AllowPassMediaConvertRole"
    effect = "Allow"
    actions = [
      "iam:PassRole",
    ]
    resources = [
      aws_iam_role.mediaconvert.arn,
    ]
  }
}

resource "aws_iam_role_policy" "this" {
  name   = "${var.role_name}-inline"
  role   = aws_iam_role.this.id
  policy = data.aws_iam_policy_document.inline_policy.json
}

data "aws_iam_policy_document" "assume_mediaconvert" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["mediaconvert.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "mediaconvert" {
  name               = var.mediaconvert_role_name
  assume_role_policy = data.aws_iam_policy_document.assume_mediaconvert.json
  tags               = var.tags
}

data "aws_iam_policy_document" "mediaconvert_inline_policy" {
  statement {
    sid    = "AllowS3ReadWriteForMediaConvert"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:ListBucket",
      "s3:GetBucketLocation",
    ]
    resources = [
      var.staging_bucket_arn,
      "${var.staging_bucket_arn}/*",
    ]
  }
}

resource "aws_iam_role_policy" "mediaconvert" {
  name   = "${var.mediaconvert_role_name}-inline"
  role   = aws_iam_role.mediaconvert.id
  policy = data.aws_iam_policy_document.mediaconvert_inline_policy.json
}
