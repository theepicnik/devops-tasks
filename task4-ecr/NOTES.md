# Task 4 — Least-Privilege Policy for `ci` User

## Declaration:

- **AI Assistance on Task 4 (ECR / ECS):** I have not worked directly with Amazon ECR or ECS in my current role, so I used AI assistance to help structure and draft the least-privilege IAM policy for Task 4. I have reviewed every statement, action, resource ARN, and condition in the policy.
### AI Prompt Used for Task 4
I used the following prompt and then reviewed and verified every IAM action, ARN scope, and condition:

> *"Write a custom least-privilege IAM policy, not a managed policy like PowerUserAccess, for the user `ci`, for CI pipeline only to do below — nothing else:*
> *1. Push a Docker image to a specific ECR repository.*
> *2. Deploy a new task definition to a specific ECS service.*
> *3. Read (not write) a specific S3 bucket used for build artifacts.*
> *Write the required policy JSON, explain line by line."*

## Scope
This custom IAM policy grants the `ci` user only the permissions needed to:
1. Authenticate with ECR and push Docker images to `ci-app-repo`.
2. Register a new ECS task definition and update `ci-app-service` in `ci-cluster` (passing only the approved ECS task/execution roles to `ecs-tasks.amazonaws.com`).
3. Read build artifacts from `ci-build-artifacts-bucket`.

## Policy JSON
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "EcrAuthToken",
      "Effect": "Allow",
      "Action": [
        "ecr:GetAuthorizationToken"
      ],
      "Resource": "*"
    },
    {
      "Sid": "EcrPushToSpecificRepository",
      "Effect": "Allow",
      "Action": [
        "ecr:BatchCheckLayerAvailability",
        "ecr:CompleteLayerUpload",
        "ecr:InitiateLayerUpload",
        "ecr:PutImage",
        "ecr:UploadLayerPart"
      ],
      "Resource": "arn:aws:ecr:us-east-1:000000000000:repository/ci-app-repo"
    },
    {
      "Sid": "EcsRegisterTaskDefinition",
      "Effect": "Allow",
      "Action": [
        "ecs:RegisterTaskDefinition"
      ],
      "Resource": "*"
    },
    {
      "Sid": "EcsUpdateSpecificService",
      "Effect": "Allow",
      "Action": [
        "ecs:DescribeServices",
        "ecs:UpdateService"
      ],
      "Resource": "arn:aws:ecs:us-east-1:000000000000:service/ci-cluster/ci-app-service"
    },
    {
      "Sid": "IamPassRoleForEcsTaskRoles",
      "Effect": "Allow",
      "Action": [
        "iam:PassRole"
      ],
      "Resource": [
        "arn:aws:iam::000000000000:role/ecsTaskExecutionRole",
        "arn:aws:iam::000000000000:role/ecsTaskRole"
      ],
      "Condition": {
        "StringEquals": {
          "iam:PassedToService": "ecs-tasks.amazonaws.com"
        }
      }
    },
    {
      "Sid": "S3ReadOnlyBuildArtifacts",
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:GetObjectVersion",
        "s3:ListBucket"
      ],
      "Resource": [
        "arn:aws:s3:::ci-build-artifacts-bucket",
        "arn:aws:s3:::ci-build-artifacts-bucket/*"
      ]
    }
  ]
}
```