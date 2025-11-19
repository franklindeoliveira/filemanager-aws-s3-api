#!/bin/bash

sudo su
yum update -y
yum install -y docker
service docker start
usermod -a -G docker ec2-user
docker run -p 80:8080 -e AWS_ACCESS_KEY_ID=${aws_access_key_id} -e AWS_SECRET_ACCESS_KEY=${aws_secret_access_key} -e AWS_REGION=${aws_region} -e AWS_S3_BUCKET=${s3_bucket_name} ${docker_hub_image}
