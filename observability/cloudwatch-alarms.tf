resource "aws_sns_topic" "eks_alerts" {
  name = "eks-gitops-prod-alerts"
}

resource "aws_cloudwatch_metric_alarm" "eks_node_cpu_high" {
  alarm_name          = "eks-gitops-prod-high-node-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "node_cpu_utilization"
  namespace           = "ContainerInsights"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "Triggers when EKS worker node average CPU exceeds 80%"
  alarm_actions       = [aws_sns_topic.eks_alerts.arn]

  dimensions = {
    ClusterName = "eks-gitops-prod-cluster"
  }
}
