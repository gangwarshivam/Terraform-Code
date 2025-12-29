provider "aws" {
  region = "ap-south-1"
}

# Creating VPC in ap-south-1 region
resource "aws_vpc" "arche" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "My First VPC using Terraform"
  }
}

# Creating Public and Private Subnets in the VPC
resource "aws_subnet" "public_subnet_1" {
  vpc_id            = aws_vpc.arche.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "ap-south-1a"

  tags = {
    Name = "public-subnet-1"
  }
}

resource "aws_subnet" "public_subnet_2" {
  vpc_id            = aws_vpc.arche.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "ap-south-1b"

  tags = {
    Name = "public-subnet-2"
  }
}

resource "aws_subnet" "public_subnet_3" {
  vpc_id            = aws_vpc.arche.id
  cidr_block        = "10.0.3.0/24"
  availability_zone = "ap-south-1c"

  tags = {
    Name = "public-subnet-3"
  }
}

resource "aws_subnet" "private_subnet_1" {
  vpc_id            = aws_vpc.arche.id
  cidr_block        = "10.0.10.0/24"
  availability_zone = "ap-south-1a"
  tags = {
    Name = "private-subnet-1"
  }

}

resource "aws_subnet" "private_subnet_2" {
  vpc_id            = aws_vpc.arche.id
  cidr_block        = "10.0.11.0/24"
  availability_zone = "ap-south-1b"
  tags = {
    Name = "private-subnet-2"
  }
}

resource "aws_subnet" "private_subnet_3" {
  vpc_id            = aws_vpc.arche.id
  cidr_block        = "10.0.12.0/24"
  availability_zone = "ap-south-1c"
  tags = {
    Name = "private-subnet-3"
  }
}

# Creating Internet Gateway for the VPC
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.arche.id

  tags = {
    Name = "Demo IGW using Terraform"
  }
}

# Creating Route Table for the VPC
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.arche.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}

# Associating Route Table with Public Subnets
resource "aws_route_table_association" "public_subnet_1_association" {
  subnet_id      = aws_subnet.public_subnet_1.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "public_subnet_2_association" {
  subnet_id      = aws_subnet.public_subnet_2.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "public_subnet_3_association" {
  subnet_id      = aws_subnet.public_subnet_3.id
  route_table_id = aws_route_table.public_rt.id
}


# Creating Security Group in the VPC

resource "aws_security_group" "arche_sg" {
  name        = "arche_sg"
  description = "Security group for arche VPC"
  vpc_id      = aws_vpc.arche.id

  ingress {
    description = "Allow SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}


# Creating EC2 Instance in ap-south-1 region
resource "aws_instance" "my_first_ec2_instance_ap_south_1" {
  ami                         = "ami-02b8269d5e85954ef"
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public_subnet_1.id
  vpc_security_group_ids      = [aws_security_group.arche_sg.id]
  associate_public_ip_address = true
  user_data                   = <<-EOF
              #!/bin/bash
              sudo apt update -y
              sudo apt install apache2 -y
              sudo systemctl start apache2
              sudo systemctl enable apache2
              cd /var/www/html
              echo "<html><body>Welcome to Ubuntu Terraform Server: $(hostname)</body></html>" > index.html

    EOF
  tags = {
    Name = "First EC2Instance in ap-south-1 created using Terraform"
  }
}

# Printing the Public IP of the EC2 Instance
output "ec2-ip" {
  value = aws_instance.my_first_ec2_instance_ap_south_1.public_ip
}

