# Task 2 - AWS cloud security baseline

A Terraform baseline that stands up a network with public and private subnets,
puts a workload host in the private subnet with no inbound access, and turns on
the account-level controls you'd want from day one: CloudTrail, VPC flow logs,
KMS encryption, an unauthorized-activity alarm, and AWS Config.

## Layout

```
task2-aws-cloud-security/
├── modules/
│   ├── network/             # VPC, public/private subnets, flow logs, SSM endpoints
│   ├── secure_compute/      # private EC2 + least-privilege IAM + KMS EBS + secret
│   ├── cloudtrail/          # multi-region trail -> encrypted S3 + CloudWatch Logs
│   ├── security_monitoring/ # metric filter + alarm on unauthorized API calls
│   └── aws_config/          # Config recorder + baseline managed rules
├── terraform.tf
├── providers.tf
├── locals.tf
├── variables.tf
├── main.tf
└── outputs.tf
```

## How the requirements are met

| Requirement | Where |
|---|---|
| VPC with public and private subnets | `modules/network` |
| EC2 in the private subnet | `modules/secure_compute` |
| Security group, only necessary ports | instance SG has **no** inbound, egress 443 only |
| IAM role, least privilege | SSM core + read of one named secret, nothing wildcarded |
| CloudTrail logging API calls | `modules/cloudtrail`, multi-region + log file validation |
| Encryption for storage | KMS on EBS, both S3 buckets, and every log group |
| VPC flow logs | `modules/network`, into an encrypted log group |
| Disable root user | password policy + Config rules for root MFA / root keys (see notes) |

### Bonus items

- **AWS Config** with managed rules (encrypted volumes, S3 public-read prohibited,
  flow logs enabled, root MFA, root access keys, restricted incoming traffic).
- **CloudWatch alarm** that fires on `AccessDenied` / `UnauthorizedOperation`
  events seen in CloudTrail, wired to an SNS topic.
- **Secrets Manager** holds an application secret; the instance role can read
  that one secret and decrypt it with that one KMS key.

## Why no SSH

The private instance has an empty inbound security group. Instead of opening
port 22 and managing keys, it's reached through **SSM Session Manager**, which
rides outbound 443 to a set of interface VPC endpoints (`ssm`, `ssmmessages`,
`ec2messages`) created in the network module. That's the least-privilege answer
to "only necessary ports" - the necessary number of open inbound ports is zero.
It also means the private subnet needs no NAT gateway.

To connect after apply:

```bash
aws ssm start-session --target $(terraform output -raw instance_id)
```

## Prerequisites

- Terraform >= 1.5 (validated on 1.12; AWS provider pinned to 6.x).
- AWS credentials with permission to manage VPC, EC2, IAM, KMS, S3, CloudTrail,
  CloudWatch, SNS, Secrets Manager and Config.
- AWS Config and CloudTrail are account-wide singletons. If the target account
  already has a Config recorder or you hit the trail limit, set
  `enable_aws_config = false` and/or remove the cloudtrail module first.

## What to set before a real deploy

Defaults work out of the box, but for a real account:

| Variable | Why | Default |
|---|---|---|
| `alarm_email` | Address that gets the unauthorized-activity alerts (confirm the SNS email) | `""` (no subscription) |
| `enable_aws_config` | **Set `false` if the account already has a Config recorder** - it's a one-per-account service | `true` |
| `aws_region` | Region you deploy in | `us-east-1` |
| `project_name`, `environment` | Naming prefix for all resources | `secure-baseline` / `prod` |
| `vpc_cidr`, `*_subnet_cidrs` | Change only if they clash with existing networks | `10.20.0.0/16` |

CloudTrail is also account-wide - if a trail already exists you may hit the
trail limit, so reuse the existing one instead of applying this module.

## Deploy

```bash
terraform init
terraform plan
terraform apply
```

To receive alerts, pass an email (you'll get an SNS confirmation link):

```bash
terraform apply -var 'alarm_email=you@example.com'
```

To get the alarm emails, pass an address - you'll get a one-time confirmation
link from SNS:

```bash
terraform apply -var 'alarm_email=you@example.com'
```

## Security choices and assumptions

- **Encryption is customer-managed.** Every module that stores data creates its
  own KMS key with rotation enabled, rather than leaning on the AWS-managed keys,
  so the keys can be audited and scoped independently.
- **KMS key policies are scoped.** The CloudTrail key only lets the CloudTrail
  and Logs services use it under the matching encryption context; the log key is
  similarly restricted to log-group ARNs in this account.
- **Least privilege is literal.** The instance role lists one secret ARN and one
  key ARN. There are no `*` resources in the instance policy.
- **Root user.** There's no API to disable root, so the closest IaC controls are
  in place: a strict account password policy, plus Config rules that flag if root
  has access keys or is missing MFA. Removing root keys and enabling root MFA /
  hardware MFA remains a one-time console action - that's an accepted assumption.
- **The demo secret** is generated with `random_password` and stored in Secrets
  Manager. For a setup where the value must never touch state, swap it for the
  write-only `secret_string_wo` attribute backed by an `ephemeral` resource
  (Terraform >= 1.11) - noted here rather than done to keep the floor at 1.5.
- **Singletons.** CloudTrail and AWS Config are one-per-account services, so this
  is written to own them. In an account that already has them, reuse the existing
  ones instead of letting this clash.

## Validate locally

```bash
terraform fmt -recursive
terraform init -backend=false
terraform validate
```
