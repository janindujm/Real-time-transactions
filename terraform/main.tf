
# S3 Bucket
resource "aws_s3_bucket" "transaction_bucket" {
  bucket = "janindu-123-transaction-data-lake"
}

# Kinesis Data Stream
resource "aws_kinesis_stream" "transaction_stream" {
  name        = "TransactionStream"
  shard_count = 1
}

# SNS Topic
resource "aws_sns_topic" "transaction_alerts" {
  name = "TransactionAlertTopic"
}

# IAM Role for Lambda
resource "aws_iam_role" "lambda_role" {
  name = "lambda_transaction_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

# IAM Policy for Lambda
resource "aws_iam_role_policy" "lambda_policy" {
  name = "lambda_transaction_policy"
  role = aws_iam_role.lambda_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = ["s3:PutObject","s3:GetObject"]
        Resource = "${aws_s3_bucket.transaction_bucket.arn}/*"
      },
      {
        Effect = "Allow"
        Action = ["sns:Publish"]
        Resource = aws_sns_topic.transaction_alerts.arn
      },
      {
        Effect = "Allow"
        Action = ["logs:CreateLogGroup","logs:CreateLogStream","logs:PutLogEvents"]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = ["kinesis:GetRecords","kinesis:GetShardIterator","kinesis:DescribeStream","kinesis:ListStreams"]
        Resource = aws_kinesis_stream.transaction_stream.arn
      }
    ]
  })
}

# Lambda Function
resource "aws_lambda_function" "transaction_processor" {
  function_name = "TransactionProcessor"
  runtime       = "python3.9"
  role          = aws_iam_role.lambda_role.arn
  handler       = "transaction_processor.lambda_handler"
  filename      = "${path.module}/lambda/transaction_processor.zip"
  source_code_hash = filebase64sha256("${path.module}/lambda/transaction_processor.zip")
  
  environment {
    variables = {
      BUCKET_NAME   = aws_s3_bucket.transaction_bucket.bucket
      SNS_TOPIC_ARN = aws_sns_topic.transaction_alerts.arn
    }
  }
}

# Lambda Kinesis Trigger
resource "aws_lambda_event_source_mapping" "kinesis_trigger" {
  event_source_arn = aws_kinesis_stream.transaction_stream.arn
  function_name    = aws_lambda_function.transaction_processor.arn
  starting_position = "LATEST"
  batch_size        = 100
}
