# Application Load Balancer for SimpleServer
resource "aws_lb" "simpleserver_alb" {
  name               = "simpleserver-alb"
  internal           = true
  load_balancer_type = "application"
  subnets            = local.subnet_ids
  security_groups = [aws_security_group.simpleserver_ec2_sg.id]

  tags = {
    Name = "simpleserver-alb"
  }
}

# Target Group for SimpleServer instances
resource "aws_lb_target_group" "simpleserver_tg" {
  name     = "simpleserver-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.simpleserver_vpc.id

  health_check {
    path                = "/api"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = {
    Name = "simpleserver-tg"
  }
}

# Attach SimpleServer EC2 instance to Target Group
resource "aws_lb_target_group_attachment" "simpleserver_attachment" {
  target_group_arn = aws_lb_target_group.simpleserver_tg.arn
  target_id        = aws_instance.simpleserver.id
  port             = 80
}

# Listener for ALB to forward traffic to Target Group
resource "aws_lb_listener" "simpleserver_listener" {
  load_balancer_arn = aws_lb.simpleserver_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.simpleserver_tg.arn
  }
}