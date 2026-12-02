resource "aws_cloudwatch_log_group" "course" {
  name              = var.log_group_name
  retention_in_days = 7

  tags = {
    Course    = "tf100-cloudwatch-logs"
    ManagedBy = "Terraform"
  }
}

resource "aws_cloudwatch_log_stream" "learner" {
  name           = var.log_stream_name
  log_group_name = aws_cloudwatch_log_group.course.name
}
