data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

resource "aws_instance" "engine" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.private_subnet.id
  vpc_security_group_ids = [aws_security_group.private_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.ssm_profile.name
  user_data              = file("${path.module}/scripts/engine_setup.sh")
  
  tags = { Name = "alchemyst-engine" }
}

resource "aws_instance" "api_gateway" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.public_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.ssm_profile.name
  
  user_data = templatefile("${path.module}/scripts/caller_setup.tftpl", {
    engine_ip = aws_instance.engine.private_ip
  })

  tags = { Name = "alchemyst-api-gateway" }
}

resource "aws_instance" "inference" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.xlarge" 
  subnet_id              = aws_subnet.private_subnet.id
  vpc_security_group_ids = [aws_security_group.private_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.ssm_profile.name

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
  }

  user_data = templatefile("${path.module}/scripts/inference_setup.tftpl", {
    engine_ip = aws_instance.engine.private_ip
  })

  tags = { Name = "alchemyst-inference" }
}

output "api_gateway_public_ip" {
  value = aws_instance.api_gateway.public_ip
}

output "engine_private_ip" {
  value = aws_instance.engine.private_ip
}