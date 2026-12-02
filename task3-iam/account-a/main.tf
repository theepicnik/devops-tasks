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

# --- Groups ---
resource "aws_iam_group" "group1" {
  name = "group1"
}

resource "aws_iam_group" "group2" {
  name = "group2"
}

# --- group1: CLI / programmatic only (no login profile) ---
resource "aws_iam_user" "engine" {
  name = "engine"
}

resource "aws_iam_user" "ci" {
  name = "ci"
}

resource "aws_iam_group_membership" "group1_members" {
  name  = "group1-membership"
  group = aws_iam_group.group1.name
  users = [
    aws_iam_user.engine.name,
    aws_iam_user.ci.name,
  ]
}

# --- group2: Console + CLI access ---
resource "aws_iam_user" "kalidas" {
  name = "kalidas"
}

resource "aws_iam_user" "ankita" {
  name = "ankita"
}

resource "aws_iam_login_profile" "kalidas_console" {
  user            = aws_iam_user.kalidas.name
  password_length = 16
}

resource "aws_iam_login_profile" "ankita_console" {
  user            = aws_iam_user.ankita.name
  password_length = 16
}

resource "aws_iam_group_membership" "group2_members" {
  name  = "group2-membership"
  group = aws_iam_group.group2.name
  users = [
    aws_iam_user.kalidas.name,
    aws_iam_user.ankita.name,
  ]
}

# --- roleA: Admin to all AWS services except IAM ---
data "aws_iam_policy_document" "role_a_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::000000000000:root"]
    }
  }
}

data "aws_iam_policy_document" "role_a_permissions" {
  statement {
    sid       = "AllowAllServices"
    effect    = "Allow"
    actions   = ["*"]
    resources = ["*"]
  }

  statement {
    sid       = "DenyIAM"
    effect    = "Deny"
    actions   = ["iam:*"]
    resources = ["*"]
  }
}

resource "aws_iam_role" "role_a" {
  name               = "roleA"
  assume_role_policy = data.aws_iam_policy_document.role_a_trust.json
}

resource "aws_iam_role_policy" "role_a_policy" {
  name   = "roleA-all-except-iam"
  role   = aws_iam_role.role_a.id
  policy = data.aws_iam_policy_document.role_a_permissions.json
}

# --- roleB: Only permission is assuming roleC in Account B ---
data "aws_iam_policy_document" "role_b_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::000000000000:root"]
    }
  }
}

data "aws_iam_policy_document" "role_b_permissions" {
  statement {
    sid       = "AllowAssumeRoleCOnly"
    effect    = "Allow"
    actions   = ["sts:AssumeRole"]
    resources = ["arn:aws:iam::111111111111:role/roleC"]
  }
}

resource "aws_iam_role" "role_b" {
  name               = "roleB"
  assume_role_policy = data.aws_iam_policy_document.role_b_trust.json
}

resource "aws_iam_role_policy" "role_b_policy" {
  name   = "roleB-assume-roleC-only"
  role   = aws_iam_role.role_b.id
  policy = data.aws_iam_policy_document.role_b_permissions.json
}