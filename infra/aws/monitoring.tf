# SNS topic for application alerts
resource "aws_sns_topic" "helix_alerts" {
  name = "${var.project_name}-alerts"

  tags = {
    Name = "${var.project_name}-alerts"
  }
}

# SNS email subscription
resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.helix_alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

# CloudWatch alarm for application 5XX errors
resource "aws_cloudwatch_metric_alarm" "http_5xx" {
  alarm_name          = "${var.project_name}-http-5xx"
  comparison_operator = "GreaterThanThreshold"

  evaluation_periods = 1
  period             = 60

  metric_name = "HTTPCode_Target_5XX_Count"
  namespace   = "AWS/ApplicationELB"
  statistic   = "Sum"

  threshold = 0

  dimensions = {
    LoadBalancer = aws_lb.helix.arn_suffix
  }

  alarm_description = "Alert when Helix application returns HTTP 5XX errors"

  treat_missing_data = "notBreaching"

  alarm_actions = [
    aws_sns_topic.helix_alerts.arn
  ]

  ok_actions = [
    aws_sns_topic.helix_alerts.arn
  ]
}

# CloudWatch dashboard
resource "aws_cloudwatch_dashboard" "helix" {
  dashboard_name = "${var.project_name}-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6

        properties = {
          title  = "Application Requests"
          region = var.aws_region
          stat   = "Sum"
          period = 60

          metrics = [
            [
              "AWS/ApplicationELB",
              "RequestCount",
              "LoadBalancer",
              aws_lb.helix.arn_suffix
            ]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6

        properties = {
          title  = "HTTP 5XX Errors"
          region = var.aws_region
          stat   = "Sum"
          period = 60

          metrics = [
            [
              "AWS/ApplicationELB",
              "HTTPCode_Target_5XX_Count",
              "LoadBalancer",
              aws_lb.helix.arn_suffix
            ]
          ]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6

        properties = {
          title  = "Application Response Time"
          region = var.aws_region
          stat   = "Average"
          period = 60

          metrics = [
            [
              "AWS/ApplicationELB",
              "TargetResponseTime",
              "LoadBalancer",
              aws_lb.helix.arn_suffix
            ]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 6
        width  = 12
        height = 6

        properties = {
          title  = "Healthy ECS Targets"
          region = var.aws_region
          stat   = "Average"
          period = 60

          metrics = [
            [
              "AWS/ApplicationELB",
              "HealthyHostCount",
              "TargetGroup",
              aws_lb_target_group.helix.arn_suffix,
              "LoadBalancer",
              aws_lb.helix.arn_suffix
            ]
          ]
        }
      }
    ]
  })
}