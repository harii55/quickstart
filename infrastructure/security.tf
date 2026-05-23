
resource "aws_iam_role" "ssm_role" {
  name = "alchemyst-ssm-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm_policy" {
  role       = aws_iam_role.ssm_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ssm_profile" {
  name = "alchemyst-ssm-profile"
  role = aws_iam_role.ssm_role.name
}

resource "aws_security_group" "public_sg" {
  name        = "alchemyst-public-sg"
  description = "Allow inbound HTTP to the API Gateway"
  vpc_id      = aws_vpc.alchemyst_vpc.id

  # Allow HTTP to the iii Caller Worker
  ingress {
    from_port   = 3111
    to_port     = 3111
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow all outbound (to talk to engine and download packages)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "private_sg" {
  name        = "alchemyst-private-sg"
  description = "Allow internal RPC traffic only"
  vpc_id      = aws_vpc.alchemyst_vpc.id

  ingress {
    from_port       = 49134
    to_port         = 49134
    protocol        = "tcp"
    security_groups = [aws_security_group.public_sg.id]
  }
  
  ingress {
    from_port = 49134
    to_port   = 49134
    protocol  = "tcp"
    self      = true
  }

  # Allow all outbound (to download models via NAT)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}