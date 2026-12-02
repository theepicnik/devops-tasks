terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "target" {
  bucket = "task3-account-b-bucket"
}

data "aws_iam_policy_document" "role_c_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::000000000000:role/roleB"]
    }
  }
}

data "aws_iam_policy_document" "role_c_permissions" {
  statement {
    sid     = "SingleBucketFullS3Access"
    effect  = "Allow"
    actions = ["s3:*"]
    resources = [
      aws_s3_bucket.target.arn,
      "${aws_s3_bucket.target.arn}/*",
    ]
  }
}

resource "aws_iam_role" "role_c" {
  name               = "roleC"
  assume_role_policy = data.aws_iam_policy_document.role_c_trust.json
}

resource "aws_iam_role_policy" "role_c_policy" {
  name   = "roleC-single-bucket-access"
  role   = aws_iam_role.role_c.id
  policy = data.aws_iam_policy_document.role_c_permissions.json
}