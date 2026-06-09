aws_region = "eu-west-1"
project_id = "cmtr-yz7bruip"

vpc_name             = "cmtr-yz7bruip-vpc"
ssh_inbound_name     = "cmtr-yz7bruip-ec2_sg"
http_inbound_name    = "cmtr-yz7bruip-http_sg"
lb_http_inbound_name = "cmtr-yz7bruip-sglb"

iam_instance_profile = "cmtr-yz7bruip-instance_profile"
key_name             = "cmtr-yz7bruip-keypair"

aws_launch_template_name = "cmtr-yz7bruip-template"
aws_asg_name             = "cmtr-yz7bruip-asg"
load_balancer            = "cmtr-yz7bruip-loadbalancer"
