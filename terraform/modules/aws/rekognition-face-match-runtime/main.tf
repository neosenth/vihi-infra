terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

resource "aws_iam_user" "this" {
  name = var.iam_user_name
  tags = var.tags
}

data "aws_iam_policy_document" "this" {
  statement {
    sid    = "AllowRekognitionFaceMatch"
    effect = "Allow"
    actions = [
      "rekognition:CompareFaces",
      "rekognition:DetectFaces",
    ]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:RequestedRegion"
      values   = [var.aws_region]
    }
  }
}

resource "aws_iam_user_policy" "this" {
  name   = "${var.iam_user_name}-policy"
  user   = aws_iam_user.this.name
  policy = data.aws_iam_policy_document.this.json
}

resource "aws_iam_access_key" "this" {
  count = var.create_access_key ? 1 : 0

  user = aws_iam_user.this.name
}
