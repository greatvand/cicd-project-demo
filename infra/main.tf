locals {
  name      = "${var.student_name}-cicd"
  subnet_id = sort(data.aws_subnets.default.ids)[0]
}

# The default VPC that every AWS account already has
data "aws_vpc" "default" {
  default = true
}

# Its subnets, one per availability zone
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

resource "aws_security_group" "k3s" {
  name        = "${local.name}-sg"
  description = "k3s nodes: SSH, API server, node-to-node, app access"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "SSH, protected by the key pair"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  ingress {
    description = "Kubernetes API server"
    from_port   = 6443
    to_port     = 6443
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  ingress {
    description = "All traffic between nodes in this group"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    self        = true
  }

  ingress {
    description = "HTTP for Traefik ingress"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.name}-sg"
  }
}

resource "aws_key_pair" "main" {
  key_name   = "${local.name}-key-demo" # utkarsh-agarwal-cicd-key-demo
  public_key = file(pathexpand(var.public_key_path))
}

# Latest Ubuntu 26.04 image published by Canonical
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-resolute-26.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "server" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = local.subnet_id
  vpc_security_group_ids      = [aws_security_group.k3s.id]
  key_name                    = aws_key_pair.main.key_name
  associate_public_ip_address = true

  user_data = templatefile("${path.module}/user-data.sh.tftpl", {
    hostname = "${local.name}-server"
  })
  user_data_replace_on_change = true # Recreate the instance if user_data changes

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  tags = {
    Name = "${local.name}-server"
    Role = "server"
  }

  lifecycle {
    ignore_changes = [ami] # Ignore changes to the AMI, so that we don't accidentally replace the instance when a new Ubuntu image is released
  }
}

resource "aws_instance" "worker" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = local.subnet_id
  vpc_security_group_ids      = [aws_security_group.k3s.id]
  key_name                    = aws_key_pair.main.key_name
  associate_public_ip_address = true

  user_data = templatefile("${path.module}/user-data.sh.tftpl", {
    hostname = "${local.name}-worker"
  })
  user_data_replace_on_change = true

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  tags = {
    Name = "${local.name}-worker"
    Role = "worker"
  }

  lifecycle {
    ignore_changes = [ami]
  }
}