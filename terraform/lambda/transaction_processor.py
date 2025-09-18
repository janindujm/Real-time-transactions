import json
import boto3
import base64
import os
from datetime import datetime

s3 = boto3.client('s3')
sns = boto3.client('sns')
bucket_name = os.environ['BUCKET_NAME']
sns_topic_arn = os.environ['SNS_TOPIC_ARN']

def lambda_handler(event, context):
    for record in event['Records']:
        # 1️⃣ Decode Base64 first
        payload_bytes = base64.b64decode(record['kinesis']['data'])
        payload_str = payload_bytes.decode('utf-8')  # convert bytes to string
        payload = json.loads(payload_str)  # parse JSON

        user_id = payload['user_id']
        timestamp = int(datetime.utcnow().timestamp()) 
        key = f"processed/{user_id}/{timestamp}.json"

        # Store transaction in S3
        s3.put_object(Bucket=bucket_name, Key=key, Body=json.dumps(payload))

        # Send SNS alert if amount > 500
        if payload['amount'] > 500:
            alert_msg = f"Suspicious transaction! User: {user_id}, Amount: ${payload['amount']}, Merchant: {payload['merchant']}"
            sns.publish(TopicArn=sns_topic_arn, Message=alert_msg, Subject="Transaction Alert")

    return {"status": "success"}
