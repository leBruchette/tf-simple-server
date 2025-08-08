locals {
  keypair_name = "simpleserver"
  subnet_ids   = [for s in aws_subnet.simpleserver_subnet : s.id]
}

# Fetch the latest Amazon Linux 2023 AMI for x86_64 architecture
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners = ["amazon"]

  filter {
    name = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name = "architecture"
    values = ["x86_64"]
  }

  filter {
    name = "virtualization-type"
    values = ["hvm"]
  }
}

# region and image-specific repository
resource "aws_ecr_repository" "simpleserver" {
  name         = "go-simple-server"
  force_delete = true
}

# Use null_resource with a local-exec provisioner to pull the latest go-simple-server Docker image from source of truth,
# tag it, and push it to the ECR repository in the specified region. Only runs if var.push_image is true.
resource "null_resource" "push_simpleserver_to_ecr" {
  count = var.push_image ? 1 : 0
  provisioner "local-exec" {
    command = <<EOT
      aws ecr get-login-password --region ${var.aws_region} | docker login --username AWS --password-stdin ${aws_ecr_repository.simpleserver.repository_url}
      docker pull --platform linux/amd64 ghcr.io/lebruchette/go-simple-server:latest
      docker tag ghcr.io/lebruchette/go-simple-server:latest ${aws_ecr_repository.simpleserver.repository_url}:latest
      docker push ${aws_ecr_repository.simpleserver.repository_url}:latest
    EOT
  }

  depends_on = [aws_ecr_repository.simpleserver]
}

# Security group for EC2 instance allowing HTTP, HTTPS, and SSH access

resource "aws_security_group" "simpleserver_ec2_sg" {
  name        = "simpleserver-ec2-sg"
  description = "Allow HTTP traffic to EC2"
  vpc_id      = aws_vpc.simpleserver_vpc.id

  ingress {
    from_port = 80
    to_port   = 80
    protocol  = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port = 443
    to_port   = 443
    protocol  = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port = 22
    to_port   = 22
    protocol  = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port = 0
    to_port   = 0
    protocol  = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Generates an RSA private key and saves it locally; used for SSH access.
resource "tls_private_key" "simpleserver_private_key" {
  algorithm = "RSA"
  rsa_bits  = 4096


  provisioner "local-exec" {
    when    = create
    command = <<-EOT
      mkdir -p ${path.module}/keys
      echo '${tls_private_key.simpleserver_private_key.private_key_pem}' > ${path.module}/keys/${local.keypair_name}.pem
      chmod 400 ${path.module}/keys/${local.keypair_name}.pem
    EOT
  }

}

# Creates an AWS EC2 key pair using the generated public key.
# deletes locally-written keys on destroy
resource "aws_key_pair" "simpleserver_key_pair" {
  key_name   = local.keypair_name
  public_key = tls_private_key.simpleserver_private_key.public_key_openssh

  provisioner "local-exec" {
    when    = destroy
    command = <<-EOT
      chmod 777 ${path.module}/keys/${self.key_name}.pem
      rm -rf ${path.module}/keys
    EOT
  }
}

# EC2 instance resource to launch the SimpleServer application
# current installs docker, pulls application image from ECR and starts application on port 80
resource "aws_instance" "simpleserver" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = "t3.micro"
  subnet_id                   = local.subnet_ids[0]
  vpc_security_group_ids = [aws_security_group.simpleserver_ec2_sg.id]
  associate_public_ip_address = true
  key_name                    = aws_key_pair.simpleserver_key_pair.key_name
  iam_instance_profile        = aws_iam_instance_profile.simpleserver_ec2_profile.name

  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install docker -y
    service docker start
    usermod -a -G docker ec2-user
    aws ecr get-login-password --region ${var.aws_region} | docker login --username AWS --password-stdin ${aws_ecr_repository.simpleserver.repository_url}
    docker pull ${aws_ecr_repository.simpleserver.repository_url}:latest
    docker run -d -p 80:8080 ${aws_ecr_repository.simpleserver.repository_url}:latest
  EOF

  tags = {
    Name = "simpleserver-ec2"
  }
  depends_on = [aws_ecr_repository.simpleserver]
}

# Role for EC2 instance to allow ECR access and assume role permissions
resource "aws_iam_role" "simpleserver_ec2_role" {
  name = "simpleserver-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Policy to allow EC2 instance to access ECR for pulling images
resource "aws_iam_role_policy" "simpleserver_ecr_custom_policy" {
  name = "simpleserver-ecr-custom-policy"
  role = aws_iam_role.simpleserver_ec2_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ecr:GetAuthorizationToken",
          "ecr:BatchGetImage",
          "ecr:GetDownloadUrlForLayer"
        ]
        Resource = "*"
      }
    ]
  })
}

# Attach managed policy to the EC2 role for ECR access
resource "aws_iam_role_policy_attachment" "simpleserver_ecr_access" {
  role       = aws_iam_role.simpleserver_ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

# Instance profile to associate the EC2 role with the EC2 instance, enabling it to use the specified IAM permissions
resource "aws_iam_instance_profile" "simpleserver_ec2_profile" {
  name = "simpleserver-ec2-profile"
  role = aws_iam_role.simpleserver_ec2_role.name
}