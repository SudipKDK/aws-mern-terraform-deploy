data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_launch_template" "main" {
  name_prefix   = "appserver-lt-"
  image_id      = data.aws_ami.ubuntu.id
  instance_type = var.instance_type
  key_name      = var.key_name

  iam_instance_profile {
    name = var.instance_profile_name
  }

  tag_specifications {
    resource_type = "instance"
    tags          = { Name = "appserver-instance" }
  }

  network_interfaces {
    security_groups             = [var.ec2_security_group]
    associate_public_ip_address = false
  }

  user_data = base64encode(<<-EOT
#!/bin/bash
set -e
exec > /var/log/user-data.log 2>&1

apt-get update -y
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt-get install -y nodejs jq unzip

curl -s "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o /tmp/awscliv2.zip
unzip -q /tmp/awscliv2.zip -d /tmp
/tmp/aws/install

npm install -g pm2

SECRET=$(aws secretsmanager get-secret-value \
  --region ${var.aws_region} \
  --secret-id blog/app-secrets \
  --query SecretString \
  --output text)

MONGO_URI=$(echo $SECRET | jq -r .MONGO_URI)
JWT_SECRET=$(echo $SECRET | jq -r .JWT_SECRET)

mkdir -p /opt/blog-backend
aws s3 cp s3://${var.artifact_bucket}/backend.tar.gz /tmp/backend.tar.gz
tar -xzf /tmp/backend.tar.gz -C /opt/blog-backend

cd /opt/blog-backend
npm install --omit=dev

cat > /opt/blog-backend/.env <<ENVFILE
MONGO_URI=$MONGO_URI
JWT_SECRET=$JWT_SECRET
NODE_ENV=production
PORT=3000
ENVFILE

pm2 start dist/index.js --name blog-backend
pm2 startup systemd -u ubuntu --hp /home/ubuntu
pm2 save
EOT
  )

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_autoscaling_group" "main" {
  name                = "appserver-asg"
  vpc_zone_identifier = var.private_subnet_ids
  target_group_arns   = [var.target_group_arn]
  min_size            = 2
  max_size            = 4
  desired_capacity    = 2

  launch_template {
    id      = aws_launch_template.main.id
    version = "$Latest"
  }

  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 50
    }
  }

  tag {
    key                 = "Name"
    value               = "appserver-asg-worker"
    propagate_at_launch = true
  }
}
