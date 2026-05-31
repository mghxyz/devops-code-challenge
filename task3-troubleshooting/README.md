# Task 3 - Lambda / Terraform troubleshooting

The original project wouldn't apply, and even if it had, the Lambda function had
no code and no permissions. This is the fixed version with a rundown of what was
broken and how each change addresses it.

## Files

Restructured into the `terraform/` + `lambda/` layout the challenge brief
describes (the forked repo was flat and missing variables.tf / outputs.tf).

```
task3-troubleshooting/
├── terraform/
│   ├── main.tf         # provider, S3, IAM, Lambda (fixed)
│   ├── variables.tf    # added - names/runtime pulled out as variables
│   └── outputs.tf      # added - bucket + function details
├── lambda/
│   ├── handler.py      # now actually writes to S3
│   └── requirements.txt
└── README.md
```

## What was wrong and what I changed

### 1. S3 bucket used a removed argument

```hcl
# before
resource "aws_s3_bucket" "my_bucket" {
  bucket = "my-super-cool-bucket"
  acl    = "private"
}
```

The inline `acl` argument was deprecated in AWS provider v4 and is gone in
current versions, so `terraform apply` failed before creating anything. Buckets
are private by default now. I removed `acl` and made the original "private"
intent explicit with an `aws_s3_bucket_public_access_block`.

### 2. The bucket name wasn't unique

`my-super-cool-bucket` is a global name and is almost certainly already taken,
which fails the apply with `BucketAlreadyExists`. I append the account id
(`data.aws_caller_identity.current.account_id`) so the name is unique and the
apply is repeatable. Used the account id instead of a random suffix to avoid
pulling in another provider and to keep the name stable across applies.

### 3. The Lambda had no code to run

```hcl
# before - referenced a zip that nothing built or uploaded
s3_bucket = aws_s3_bucket.my_bucket.bucket
s3_key    = "lambda_function_payload.zip"
```

The function pointed at `lambda_function_payload.zip` in the bucket, but nothing
ever created or uploaded that object - so the bucket was empty and the function
creation failed with a missing-key error. I added:

- a `data "archive_file"` that zips `handler.py` at plan time, and
- an `aws_s3_object` that uploads that zip to the expected key.

`source_code_hash` / `source_hash` are wired to the archive's checksum so a
re-apply only re-uploads and re-deploys when the code actually changes (this is
what keeps it idempotent).

### 4. The IAM role had a trust policy but no permissions

The role let Lambda assume it but granted nothing, so the function couldn't even
write logs (and couldn't touch S3). I attached:

- `AWSLambdaBasicExecutionRole` - the standard CloudWatch Logs permissions, and
- a small inline policy scoped to `s3:PutObject` / `s3:GetObject` on this one
  bucket, since the function's job is to store data there. Scoped to the single
  bucket ARN to keep it least-privilege.

### 5. End-of-life runtime

`python3.8` is past end-of-life on Lambda, so new deployments are rejected. The
`lambda_runtime` variable defaults to `python3.12`.

### 6. The handler didn't do its job

The original handler only returned a greeting and never wrote to S3, even though
the brief says it's supposed to store data. It now reads the bucket name from the
`DATA_BUCKET` environment variable (set by Terraform) and writes a small JSON
record to S3 on each invocation, then returns where it stored it.

## What I deliberately did NOT change

To keep this a focused troubleshooting fix rather than a rewrite:

- **No bucket encryption block.** Task 3 never asks for encryption (that's Task
  2), and S3 already applies SSE-S3 to every new bucket by default, so an
  explicit block would be redundant noise here.
- **No provider version pin / `terraform` block** - that would be changing
  provider settings, which the constraints forbid.
- Naming, runtime and bucket base name were pulled into variables, but every one
  keeps a default that matches the original behaviour, so nothing else had to
  move.

## Constraints respected

- **Provider settings untouched** - the `provider "aws"` block is byte-for-byte
  the original (region `us-east-1`, no version pin added). The `archive` provider
  is inferred automatically from the `archive_file` data source, so no provider
  config was changed to use it.
- **No new AWS services** - still only S3, Lambda and IAM. `archive_file` runs
  locally and isn't an AWS service. The one read-only `aws_caller_identity` data
  source calls STS purely to read the account id for a unique bucket name - it
  provisions nothing. If even that read is unwanted, set `bucket_base_name` to a
  globally unique value and drop the data source.
- **All changes are in code.**

## Deploy and test

Run from the `terraform/` folder:

```bash
cd terraform
terraform init
terraform apply
```

Invoke it and confirm it writes to S3:

```bash
aws lambda invoke \
  --function-name "$(terraform output -raw lambda_function_name)" \
  --payload '{}' response.json
cat response.json          # -> {"stored": "s3://<bucket>/events/<ts>.json"}

aws s3 ls "s3://$(terraform output -raw bucket_name)/events/"
```

## Testing done

A real `apply` + invoke needs live AWS credentials. Without an account, the
following was verified locally and all passed:

- `terraform fmt` / `terraform validate` - configuration is valid.
- `archive_file` produces a zip containing exactly `handler.py` at the root, so
  the `handler.handler` entrypoint resolves.
- `handler.py` was run with a mocked S3 client: it reads `DATA_BUCKET`, calls
  `put_object` with an `events/<timestamp>.json` key, and returns a 200 with the
  stored path.

```bash
cd terraform && terraform fmt && terraform init -backend=false && terraform validate
python3 -m py_compile ../lambda/handler.py
```
