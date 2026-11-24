#!/bin/bash
aws s3api create-bucket \
  --bucket my-terraform-state-4240 \
  --region us-east-1

aws s3api put-bucket-versioning \
  --bucket my-terraform-state-4240 \
  --versioning-configuration Status=Enabled

aws s3api put-bucket-encryption \
  --bucket my-terraform-state-4240 \
  --server-side-encryption-configuration '{
    "Rules": [{
      "ApplyServerSideEncryptionByDefault": {
        "SSEAlgorithm": "AES256"
      }
    }]
  }'
