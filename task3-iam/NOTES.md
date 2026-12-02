# Task 3: Multi-Account IAM & Cross-Account Access

## Declaration:

**What I Would Handle Differently in Production:**
  - **Account IDs, regions, and naming:** Replace placeholder account IDs and bucket names with real account IDs, target regions, and globally unique S3 bucket names.

## Overview

Task 3 models multi-account identity and access boundaries across two AWS accounts:
- **Account A (`000000000000`):** IAM groups (`group1`, `group2`), IAM users (`engine`, `ci`, `ankita`, `kalidas`), `roleA`, and `roleB`.
- **Account B (`111111111111`):** Target S3 bucket and `roleC`, scoped to allow assumption only by `roleB` from Account A.

---

## Architecture & Access Design

### Account A (`000000000000`)
- **`group1` (CLI Only):**
  - Members: `engine`, `ci`.
  - No `aws_iam_login_profile` is created, so users do not get AWS Management Console password logins.
- **`group2` (Console + CLI Access):**
  - Members: two named users (`ankita`, `kalidas`).
  - Configured with `aws_iam_login_profile` resources so they have console login credentials in addition to CLI/API capability.
- **`roleA` (All AWS Services Except IAM):**
  - Permission policy explicitly allows `*` actions on `*` resources, paired with an explicit `Deny` on `iam:*` across `*` resources.
  - Because an explicit `Deny` always overrides an `Allow` in IAM evaluation, `roleA` cannot perform IAM actions.
- **`roleB` (Assume `roleC` in Account B Only):**
  - Trust policy (`assume_role_policy`) allows principals in Account A (`arn:aws:iam::000000000000:root`) to assume `roleB`.
  - Permission policy (`aws_iam_role_policy`) grants **only** `sts:AssumeRole` on resource `arn:aws:iam::111111111111:role/roleC`.

### Account B (`111111111111`)
- **`roleC` (Single-Bucket S3 Access, Assumable Only by `roleB`):**
  - Trust policy (`assume_role_policy`) restricts `sts:AssumeRole` exclusively to `arn:aws:iam::000000000000:role/roleB`—no other user, group, or role in Account A can assume it.
  - Permission policy (`aws_iam_role_policy`) grants `s3:*` strictly on the single named S3 bucket ARN and its object prefix (`<bucket-arn>/*`).