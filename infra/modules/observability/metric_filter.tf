resource "aws_cloudwatch_log_metric_filter" "error_count" {
  name           = "${var.environment}-error-filter"
  pattern        = "ERROR"
  log_group_name = aws_cloudwatch_log_group.app_logs.name

  metric_transformation {
    name      = "ErrorCount"
    namespace = "MyApp/Logs"
    value     = "1"
  }
}
