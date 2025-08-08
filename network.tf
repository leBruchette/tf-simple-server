resource "aws_vpc" "simpleserver_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "simpleserver-vpc"
  }
}

variable "subnet_azs" {
  description = "List of availability zones for subnets"
  type = list(string)
  default = ["us-east-2a", "us-east-2b", "us-east-2c"]
}

resource "aws_subnet" "simpleserver_subnet" {
  count = length(var.subnet_azs)
  vpc_id                  = aws_vpc.simpleserver_vpc.id
  cidr_block = cidrsubnet("10.0.0.0/16", 8, count.index + 1)
  availability_zone       = var.subnet_azs[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "simpleserver-subnet-${count.index + 1}"
  }
}

resource "aws_internet_gateway" "simpleserver_igw" {
  vpc_id = aws_vpc.simpleserver_vpc.id

  tags = {
    Name = "simpleserver-igw"
  }
}

resource "aws_route_table" "simpleserver_rt" {
  vpc_id = aws_vpc.simpleserver_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.simpleserver_igw.id
  }

  tags = {
    Name = "simpleserver-rt"
  }
}

resource "aws_route_table_association" "simpleserver_rta" {
  subnet_id      = local.subnet_ids[0]
  route_table_id = aws_route_table.simpleserver_rt.id
}