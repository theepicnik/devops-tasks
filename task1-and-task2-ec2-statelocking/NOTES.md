# Task 1 and Task 2 - EC2 and State Locking

## Declaration:

- **Local Testing Environment (Floci):** I tested this assignment locally using **Floci** (an AWS emulator) rather than a live AWS account. I am aware that emulators do not always replicate every real-world scenarios, so during production implementation, I will be validating AMI/instance availability, EBS io1/io2 IOPS parameters, path-style vs. virtual-hosted S3 addressing, and real state locking behavior in a live AWS account. Also, I will use remote state (e.g., S3 + locking mechanism) with encryption and strict access controls instead of local state files, and pass non-secret/secret variables safely via CI/CD or secret stores rather than plaintext `.tfvars`.

## Task 1 — Multi-Instance EC2 Provisioning

### 1. Module Design & Input Structure
* **Plan:** Since the requirement was to create only one protected server, I decided to create two separate resource block. One that provisions four ec2 instances and the other one that provisions the protected server.
* **Dynamic Servers Creation:** Four standard instances (`web01`, `api01`, `worker01`, `db02`) are provisioned dynamically from the `instances` map variable using `for_each`, avoiding repetitive hardcoded resource blocks.
* **Instance Customizability:** Each instance has its own `instance_type`, `volume_type`, `volume_size`, `key_name`, `environment`, and `owner`.

---

### 2. Instance & Storage Breakdown (`io1` / `io2`)
* **db01**
  * **Instance Type:** r5.large
  * **Root Volume:** 100 GiB
  * **Environment:** prod
  * **Keypair:** db1-key
  * **Protected:** True
* **db02**
  * **Instance Type:** m5.large
  * **Root Volume:** 80 GiB
  * **Environment:** prod
  * **Keypair:** db2-key
* **web01**
  * **Instance Type:** t3.micro
  * **Root Volume:** 20 GiB
  * **Environment:** prod
  * **Keypair:** web-key
* **api01**
  * **Instance Type:** t3.small
  * **Root Volume:** 30 GiB
  * **Environment:** prod
  * **Keypair:** api-key
* **archive01**
  * **Instance Type:** t3.medium
  * **Root Volume:** 40 GiB
  * **Environment:** uat
  * **Keypair:** archive-key

---

### 3. Tagging Strategy
* Every EC2 instance is tagged with **`Name`**, **`Environment`** (`prod` / `uat`), and **`Owner`** (`Nikhil`) for clear ownership, environment separation, and cost tracking.

---

### 4. db01 (`prevent_destroy`)
prevent_destroy was used to prevent db01 from getting terminated.
  ```hcl
  lifecycle {
    prevent_destroy = true
  }
  ```

---

# Task 2: Remote State (S3) and State Locking (DynamoDB)

## Overview
Migrated the `terraform.tfstate` from local disk to a remote backend which is a S3 bucket named `devops-assignment-tfstate`. For state locking, used DynamoDB table named `terraform-state-locks`.

## Setup & Resources on Floci
* **S3 Bucket:** `devops-assignment-tfstate` (created via `aws s3 mb`)
  * **State Object Key:** `task1-ec2/terraform.tfstate`
* **DynamoDB Lock Table:** `terraform-state-locks`
  * **Partition Key:** `LockID` (String / `HASH`)
  * **Status:** `ACTIVE`
* **Backend Configuration (`task1-ec2/providers.tf`):** Configured `backend "s3"` with `bucket`, `key`, `region = "us-east-1"`, `dynamodb_table = "terraform-state-locks"`, `use_path_style = true`.

## What Happens When Two People Run `terraform apply` Concurrently

* **Centralized state in S3:** All runs read from and write to a single shared `terraform.tfstate` object at `s3://devops-assignment-tfstate/task1-ec2/terraform.tfstate` instead of isolated local files.
* **Mutual exclusion via DynamoDB:** Before modifying state, Terraform writes a lock entry keyed by `LockID` into `terraform-state-locks`. If a second `terraform apply` starts while that lock exists, Terraform blocks it with a state-lock error rather than letting both runs mutate state simultaneously.
* **Lock release:** Once the active run finishes, Terraform removes the lock entry from DynamoDB so the next operation can proceed safely.

## Verification & Notes

* Ran `terraform init` inside `task1-ec2` and confirmed copying existing state (`yes`) for all five instances (`five_instances["api01"]`, `five_instances["archive01"]`, `five_instances["db02"]`, `five_instances["web01"]`, and `protected_instance`).
* Verified `task1-ec2/terraform.tfstate` exists in `s3://devops-assignment-tfstate/task1-ec2/` and ran `terraform plan` (`No changes. Your infrastructure matches the configuration.`).
* **Deprecation warning note:** Terraform v5.100+ prints a deprecation warning for `dynamodb_table` (suggesting `use_lockfile`), which is safe to ignore here because this task specifically requires a DynamoDB table for state locking.