import boto3
import json
import time
import random

# AWS region
region = "us-east-1"

# Kinesis Stream Name (from Terraform)
stream_name = "TransactionStream"

# Connect to Kinesis
kinesis = boto3.client('kinesis', region_name=region)

# Example merchants
merchants = ["Amazon", "Walmart", "Target", "eBay", "Starbucks"]

print("Starting transaction simulator...")

while True:
    # Simulate a transaction
    transaction = {
        "transaction_id": f"txn-{random.randint(1000,9999)}",
        "user_id": f"user-{random.randint(1,10)}",
        "amount": round(random.uniform(10, 1000), 2),
        "merchant": random.choice(merchants),
        "timestamp": int(time.time())
    }

    # Send to Kinesis
    kinesis.put_record(
        StreamName=stream_name,
        Data=json.dumps(transaction),
        PartitionKey=transaction['user_id']
    )

    print("Sent transaction:", transaction)
    
    # Wait 1–2 seconds before sending next transaction
    time.sleep(2)
