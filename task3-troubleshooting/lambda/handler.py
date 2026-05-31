import json
import os
import time

import boto3

# boto3 ships with the Lambda Python runtime, so it doesn't need to be bundled.
s3 = boto3.client("s3")


def handler(event, context):
    # The bucket name is injected by Terraform via an environment variable -
    # the old code had no way to know where to store anything.
    bucket = os.environ["DATA_BUCKET"]

    # Write a small record so the function actually does its job (store data in
    # S3) instead of only returning a greeting.
    key = "events/{}.json".format(int(time.time() * 1000))
    payload = {
        "message": "Hello from Lambda!",
        "request_id": getattr(context, "aws_request_id", None),
        "received_event": event,
    }

    s3.put_object(
        Bucket=bucket,
        Key=key,
        Body=json.dumps(payload).encode("utf-8"),
        ContentType="application/json",
    )

    return {
        "statusCode": 200,
        "body": json.dumps({"stored": "s3://{}/{}".format(bucket, key)}),
    }
