# Data source for latest Amazon Linux 2023 AMI
# Looks up the most recent official Amazon Linux 2023 image in your region so you don't hardcode an AMI ID.
data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Jenkins Master EC2 Instance
# Launches the EC2 virtual machine that will run Jenkins in your public subnet.
resource "aws_instance" "jenkins_master" {
  ami           = data.aws_ami.amazon_linux_2023.id
  instance_type = "t3.small"
  key_name      = "devopskey" # IMPORTANT: Must match an existing EC2 Key Pair name in your AWS account (us-east-2)

  vpc_security_group_ids = [aws_security_group.jenkins.id] # Attaches the Jenkins firewall created in Step 3.5
  subnet_id              = aws_subnet.public[0].id         # Places the server in your first public subnet

  root_block_device {
    volume_size = 30     # 30 GB disk space for Jenkins, Docker builds, and workspaces
    volume_type = "gp3"  # Modern general-purpose SSD storage
    encrypted   = true   # Encrypts the root EBS volume at rest
  }

  tags = {
    Name        = "Jenkins Master"
    Environment = var.environment
    Project     = var.project_name
  }
}

# Elastic IP for Jenkins Master
# Assigns a static public IPv4 address so Jenkins' URL doesn't change if the EC2 instance stops/restarts.
resource "aws_eip" "jenkins_master" {
  instance = aws_instance.jenkins_master.id
  domain   = "vpc" # Required for VPC-attached Elastic IPs

  tags = {
    Name        = "${var.project_name}-jenkins-master-eip"
    Environment = var.environment
  }
}
