# Task 5 — Find and Fix the Bug

``` terraform
data "aws_iam_policy_document" "roleC_trust" {
    statement {
        effect = "Allow"
        actions = ["sts:AssumeRole"]
        principals {type = "AWS" identifiers = ["arn:aws:iam::000000000000:user/roleB"]}}}

resource "aws_iam_role" "roleC" {
    name = "roleC"
    assume_role_policy = data.aws_iam_policy_document.roleC_trust.json
}
resource "aws_iam_role_policy" "roleC_s3" {
    name = "roleC-s3-access"
    role = aws_iam_role.roleC.id
    policy = jsonencode({
        Version = "2012-10-17"
        Statement = [{
            Effect   = "Allow"
            Action   = "s3:*"
            Resource = "*"
        }]
    })
}
```

## Bugs:

1. **identifiers = ["arn:aws:iam::000000000000:user/roleB"]**

Instead of "user", we should write "role", as roleB is an IAM Role and not an IAM User.

2. **Statement = [{
            Effect   = "Allow"
            Action   = "s3:*"
            Resource = "*"
        }]:**
   
The statement is wrong as it is giving FULL unrestricted access to roleC on S3.

## Fixed Code
```terraform
data "aws_iam_policy_document" "roleC_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::000000000000:role/roleB"]
    }
  }
}

resource "aws_iam_role" "roleC" {
  name               = "roleC"
  assume_role_policy = data.aws_iam_policy_document.roleC_trust.json
}

resource "aws_iam_role_policy" "roleC_s3" {
  name = "roleC-s3-access"
  role = aws_iam_role.roleC.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = "s3:*"
      Resource = [
        aws_s3_bucket.target.arn,
        "${aws_s3_bucket.target.arn}/*",
      ]
    }]
  })
}
```