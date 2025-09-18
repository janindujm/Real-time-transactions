output "kinesis_stream_name" {
  value = aws_kinesis_stream.transaction_stream.name
}

output "sns_topic_arn" {
  value = aws_sns_topic.transaction_alerts.arn
}

output "s3_bucket_name" {
  value = aws_s3_bucket.transaction_bucket.bucket
}
