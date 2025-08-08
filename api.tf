# HTTP API Gateway definition
resource "aws_apigatewayv2_api" "http_api" {
  name          = "simpleserver-http-api"
  protocol_type = "HTTP"
}


# Integration between API Gateway and the Application Load Balancer
resource "aws_apigatewayv2_integration" "simpleserver" {
  api_id = aws_apigatewayv2_api.http_api.id
  integration_type       = "HTTP_PROXY"
  integration_method     = "ANY"
  integration_uri        = "http://${aws_instance.simpleserver.public_ip}:80"
  connection_type        = "INTERNET"
  payload_format_version = "1.0"
  request_parameters     = {
    "overwrite:path" = "/$request.path.proxy" // re-adding the leading slash that is removed in our route_key
  }
}

# Route for forwarding requests to the integration
resource "aws_apigatewayv2_route" "simpleserver" {
  api_id    = aws_apigatewayv2_api.http_api.id
  route_key = "ANY /api/{proxy+}"
  target    = "integrations/${aws_apigatewayv2_integration.simpleserver.id}"
}

# Default stage for API Gateway deployment
resource "aws_apigatewayv2_stage" "simpleserver" {
  api_id      = aws_apigatewayv2_api.http_api.id
  name        = "default"
  auto_deploy = true
}

