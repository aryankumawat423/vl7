# Configure the AWS provider
provider "aws" {
  region = var.aws_region
}

# --- Networking Setup --- [cite: 15]

# 1. Create a Virtual Private Cloud (VPC)
resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr
  tags = {
    Name = "Lab-VPC"
  }
}

# 2. Create an Internet Gateway to allow communication with the internet
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "Lab-IGW"
  }
}

# 3. Create a public subnet
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.subnet_cidr
  map_public_ip_on_launch = true # Instances in this subnet get a public IP
  availability_zone       = "${var.aws_region}a" # Or any AZ in your region
  tags = {
    Name = "Lab-Public-Subnet"
  }
}

# 4. Create a route table to route traffic to the Internet Gateway
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0" # Route all traffic
    gateway_id = aws_internet_gateway.main.id
  }
  tags = {
    Name = "Lab-Public-Route-Table"
  }
}

# 5. Associate the route table with the public subnet
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}


# --- Security Group Setup --- [cite: 15]

# Security Group for the Jenkins EC2 instance
resource "aws_security_group" "jenkins_sg" {
  name        = "jenkins-sg"
  description = "Allow traffic for Jenkins and SSH"
  vpc_id      = aws_vpc.main.id

  # Ingress (inbound) rules
  ingress {
    from_port   = 8080 # Jenkins UI
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 22 # SSH access
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # WARNING: For production, restrict this to your IP address.
  }

  # Egress (outbound) rule
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # Allow all outbound traffic
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "Lab-Jenkins-SG"
  }
}


# --- IAM Role Setup for EC2 --- [cite: 17]

resource "aws_iam_role" "ec2_role" {
  name = "jenkins-ec2-role"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

# Attach a policy to the role. For lab purposes, AdministratorAccess is simple.
# WARNING: In a real-world scenario, use a policy with least-privilege permissions.
resource "aws_iam_role_policy_attachment" "ec2_admin_policy" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# Create an instance profile to attach the role to the EC2 instance
resource "aws_iam_instance_profile" "ec2_profile" {
  name = "jenkins-ec2-instance-profile"
  role = aws_iam_role.ec2_role.name
}


# --- EC2 Instance for Jenkins --- [cite: 16]

# Find the latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

# Create the EC2 instance
resource "aws_instance" "jenkins_server" {
  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.jenkins_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2_profile.name
  key_name               = var.key_name

  # User data script to bootstrap Jenkins, Docker, and other tools
  # This automates part of the setup described in Step 2 [cite: 26]
  user_data = <<-EOF
              #!/bin/bash
              sudo yum update -y
              sudo wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
              sudo rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key
              sudo yum upgrade -y
              sudo amazon-linux-extras install java-openjdk11 -y
              sudo yum install jenkins -y
              sudo systemctl enable jenkins
              sudo systemctl start jenkins
              sudo yum install docker -y
              sudo systemctl start docker
              sudo usermod -aG docker jenkins
              sudo usermod -aG docker ec2-user
              sudo systemctl restart jenkins
              EOF
  tags = {
    Name = "Jenkins-Server"
  }
}

# Note: The optional EKS cluster provisioning is a complex task.
# For a lab, it's often easier to use `eksctl` as suggested in the document[cite: 18].
# A full Terraform EKS module would add hundreds of lines of code.s