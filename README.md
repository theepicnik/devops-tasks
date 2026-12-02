# DevOps & Terraform Tasks

Terraform and AWS IAM configurations, notes, and fixes across five tasks.

## Repository Structure

- `task1-and-task2-ec2-statelocking/` — Multi-instance EC2 provisioning (`for_each`, `prevent_destroy`) and S3 + DynamoDB remote state/locking configuration, with `NOTES.md`.
- `task3-iam/` — Multi-account IAM setup across Account A and Account B (`account-a/main.tf`, `account-b/main.tf`, and notes).
- `task4-ecr/` — Least-privilege IAM policy for a `ci` user targeting ECR, ECS, and build artifacts in S3 (`NOTES.md`).
- `task5-policy/` — IAM trust and S3 policy bug identification and fix (`NOTES.md`).

## License

MIT License — see [LICENSE](LICENSE).