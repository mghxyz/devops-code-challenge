# DevOps code challenge

Three self-contained Terraform tasks. Each folder has its own README with the
detail; this is the map.

| Folder | What it is |
|---|---|
| [`task1-terraform-module/`](task1-terraform-module/) | Reusable VPC + EC2 + RDS modules with S3/DynamoDB remote state and workspaces |
| [`task2-aws-cloud-security/`](task2-aws-cloud-security/) | Security baseline: private EC2 via SSM, CloudTrail, KMS, flow logs, Config, unauthorized-activity alarm |
| [`task3-troubleshooting/`](task3-troubleshooting/) | A broken Lambda/Terraform project, fixed - changes documented in its README |

## Tooling

- Terraform `>= 1.5` (validated with the 1.12 CLI).
- AWS provider pinned to `~> 6.0` in tasks 1 and 2. Task 3 leaves the provider
  block untouched on purpose - that was a constraint of the exercise.

## Validating locally

None of this needs to be applied to a real account to check it. From any task
folder:

```bash
terraform fmt -recursive
terraform init -backend=false
terraform validate
```

All three pass `fmt` and `validate` clean.

## A note on conventions

Code follows the HashiCorp style guide - two-space indent, aligned arguments,
`terraform.tf` / `variables.tf` / `outputs.tf` / `locals.tf` split, descriptive
singular resource names, `for_each` over `count` for sets, encryption on by
default, and least-privilege IAM. Secrets are kept out of state where the
provider supports it (RDS-managed master password in task 1).
