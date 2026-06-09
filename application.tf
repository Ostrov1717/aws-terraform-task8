data "aws_vpc" "main" {
  filter {
    name   = "tag:Name"
    values = [var.vpc_name]
  }
}

data "aws_subnet" "public_a" {
  vpc_id     = data.aws_vpc.main.id
  cidr_block = var.subnet1_public_cidr
}

data "aws_subnet" "public_b" {
  vpc_id     = data.aws_vpc.main.id
  cidr_block = var.subnet2_public_cidr
}

data "aws_security_group" "ssh_inbound" {
  name   = var.ssh_inbound_name
  vpc_id = data.aws_vpc.main.id
}

data "aws_security_group" "http_inbound" {
  name   = var.http_inbound_name
  vpc_id = data.aws_vpc.main.id
}

data "aws_security_group" "lb_http_inbound" {
  name   = var.lb_http_inbound_name
  vpc_id = data.aws_vpc.main.id
}

data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_launch_template" "app" {
  name          = var.aws_launch_template_name
  image_id      = data.aws_ami.amazon_linux_2023.id
  instance_type = var.instance_type
  key_name      = var.key_name

  iam_instance_profile {
    name = var.iam_instance_profile
  }

  network_interfaces {
    security_groups       = [data.aws_security_group.ssh_inbound.id, data.aws_security_group.http_inbound.id]
    delete_on_termination = true
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "optional"
  }

  user_data = base64encode(
    file("user_data.sh")
  )

  tag_specifications {
    resource_type = "instance"
    tags = {
      Terraform = "true"
      Project   = var.project_id
      Name      = "${var.project_id}-instance"
    }
  }

  tags = {
    Terraform = "true"
    Project   = var.project_id
  }
}

resource "aws_lb_target_group" "app" {
  name     = "${var.aws_asg_name}-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = data.aws_vpc.main.id

  health_check {
    path                = "/"
    healthy_threshold   = 2
    unhealthy_threshold = 2
    interval            = 30
  }

  tags = {
    Terraform = "true"
    Project   = var.project_id
  }
}

resource "aws_lb" "app" {
  name               = var.load_balancer
  internal           = false
  load_balancer_type = "application"
  security_groups    = [data.aws_security_group.lb_http_inbound.id]
  subnets = [
    data.aws_subnet.public_a.id,
    data.aws_subnet.public_b.id
  ]

  tags = {
    Terraform = "true"
    Project   = var.project_id
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.app.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }

  tags = {
    Terraform = "true"
    Project   = var.project_id
  }
}

resource "aws_autoscaling_group" "app" {
  name             = var.aws_asg_name
  desired_capacity = 2
  min_size         = 1
  max_size         = 2

  vpc_zone_identifier = [
    data.aws_subnet.public_a.id,
    data.aws_subnet.public_b.id
  ]

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }

  lifecycle {
    ignore_changes = [load_balancers, target_group_arns]
  }

  tag {
    key                 = "Terraform"
    value               = "true"
    propagate_at_launch = true
  }

  tag {
    key                 = "Project"
    value               = var.project_id
    propagate_at_launch = true
  }
}

resource "aws_autoscaling_attachment" "app" {
  autoscaling_group_name = aws_autoscaling_group.app.id
  lb_target_group_arn    = aws_lb_target_group.app.arn
}