resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${var.name_prefix}-ec2-profile"
  role = aws_iam_role.ec2_role.name
}

resource "aws_key_pair" "ec2_key" {
  key_name   = "ec2-key"
  public_key = var.public_key
}


resource "aws_instance" "this" {
  ami           = var.ec2_ami
  instance_type = var.instance_type

  key_name = aws_key_pair.ec2_key.key_name

  iam_instance_profile = aws_iam_instance_profile.ec2_profile.name
  root_block_device {
      volume_size           = 8
      volume_type           = "gp3"
      delete_on_termination = true
      encrypted             = true
    }

  # Additional 20 GB volume (for Cribl staging / auto-logs)
  ebs_block_device {
    device_name           = "/dev/xvdf" # AWS maps to /dev/nvme1n1 on Nitro
    volume_size           = 20
    volume_type           = "gp3"
    iops                  = 3000
    throughput            = 125
    delete_on_termination = true
    encrypted             = true
  }
  vpc_security_group_ids = [
    aws_security_group.ec2_sg.id
  ]

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-ec2"
  })
}
resource "aws_iam_role" "ec2_role" {
  name = "ec2_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      },
    ]
  })
 tags = merge(
    var.tags,
  {
    name = "${var.name_prefix}-ec2-role"
  }
  )
}
resource "aws_iam_policy" "s3_rw_policy" {
  name        = "${var.name_prefix}-s3-rw-policy"
  description = "Allow read/write access to a specific S3 bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:ListBucket",
          "s3:GetObject",
          "s3:PutObject",
        ]
        Resource = [
          "arn:aws:s3:::terraform-ssp-s3",
          "arn:aws:s3:::terraform-ssp-s3/*"
        ]
      }
    ]
  })
}
resource "aws_iam_role_policy_attachment" "policy_policy_attach" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = aws_iam_policy.s3_rw_policy.arn
}
resource "aws_security_group" "ec2_sg" {
  name        = "${var.name_prefix}-ec2-sg"
  description = "Allow SSH access to EC2"

  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "Cribl Edge Web Interface"
    from_port   = 9420
    to_port     = 9420
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-ec2-sg"
  })
}
