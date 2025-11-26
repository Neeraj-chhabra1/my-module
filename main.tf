locals {
  tags = {
    name = "my-instance"
    email = "neerajchhabra92@gmail.com"
  }
}

provider "aws" {
    region = "us-east-2"
}

provider "aws" {
    alias = "east1"
    region = "us-east-1"
  
}


resource "aws_instance" "my_instance" {
    instance_type = var.instance
    ami = data.aws_ami.linux_ami.id
    tags = local.tags

    lifecycle {
      ignore_changes = [ tags ]
    }
    
}

data "aws_ami" "linux_ami" {
    most_recent = true
    owners = ["099720109477"]

    filter {
      name = "name"
      values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
    }
}

resource "aws_vpc" "my_vpc" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "public" {
    vpc_id = aws_vpc.my_vpc.id
    cidr_block = cidrsubnet("10.0.0.0/16", 4, 2)
}

resource "aws_network_acl" "my-nacl" {
    vpc_id = aws_vpc.my_vpc.id

    ingress {
        protocol ="tcp"
        rule_no = 100
        action = "allow"
        cidr_block = "0.0.0.0/0"
        from_port = 22
        to_port = 22
    }

    egress {
        protocol = "tcp"
        rule_no = 100
        action = "allow"
        cidr_block = "0.0.0.0/0"
        from_port = 22
        to_port = 22
    }
  
}

resource "aws_network_acl_association" "associate" {
    network_acl_id = aws_network_acl.my-nacl.id
    subnet_id = aws_subnet.public.id
}