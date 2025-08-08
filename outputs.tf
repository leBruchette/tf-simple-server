output "api_gateway_url" {
  description = "The public invocation URL for the API Gateway"
  value       = "https://${aws_apigatewayv2_api.http_api.id}.execute-api.${var.aws_region}.amazonaws.com/${aws_apigatewayv2_stage.simpleserver.name}"
}