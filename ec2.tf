# key pair login
resource "aws_key_pair" "my_key" {
  key_name   = "terraform-key"
  public_key = file("terra-key-ec2.pub")
}

#vpc & security group
resource "aws_default_vpc" "default" {
}

resource "aws_security_group" "my_security_group" {
   name = "automate_sg"
   description =  "this will add a tf generated security group"
   vpc_id = aws_default_vpc.default.id #interpolation to link the security group to the default vpc

  #inbound rule to allow ssh access
  ingress {
    from_port = 22
    to_port   = 22
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "SSH open"
  }
    ingress {
    from_port = 80
    to_port   = 80
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTP open"
    }

    ingress {
    from_port = 8000
    to_port   = 8000
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Flask app"
    }
  #outbound rule to allow all traffic
    egress {
    from_port = 0
    to_port   = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "All access open outbound"
    }
  
  tags = {
  Name = "automate_sg"
  }
}

#ec2 instance
resource "aws_instance" "my_instance" {
  key_name      = aws_key_pair.my_key.key_name
  vpc_security_group_ids = [aws_security_group.my_security_group.id]
  instance_type = "t2.micro"
  ami = "ami-0786adace1541ca80"  #ubuntu 20.04 in us-west-2

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
  }

  tags = {
    Name = "automate_instance"
  }
}
