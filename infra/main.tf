terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.99.1"
    }
  }
}

# Provider
provider "aws" {
  region = var.aws_region
}

# Cria o usuário IAM
resource "aws_iam_user" "filemanager_user_src" {
  name = var.s3_user_name
}

# Cria o bucket S3
resource "aws_s3_bucket" "filemanager_bucket_src" {
  bucket        = var.s3_bucket_name
  force_destroy = true
}

# Política de acesso ao bucket
resource "aws_iam_policy" "filemanager_s3_policy_src" {
  name        = "filemanager_s3_policy"
  description = "Politica de acesso do usuario '${var.s3_user_name}' ao bucket '${var.s3_bucket_name}'"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:ListBucket",
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ]
        Effect = "Allow"
        Resource = [
          aws_s3_bucket.filemanager_bucket_src.arn,
          "${aws_s3_bucket.filemanager_bucket_src.arn}/*"
        ]
      }
    ]
  })
}

# Aplica a permissao de acesso ao s3 ao usuario
resource "aws_iam_user_policy_attachment" "attach_s3_policy" {
  user       = aws_iam_user.filemanager_user_src.name
  policy_arn = aws_iam_policy.filemanager_s3_policy_src.arn
}

# Cria as credenciais do usuario
resource "aws_iam_access_key" "filemanager_access_key" {
  user = aws_iam_user.filemanager_user_src.name
}

# Saídas
output "aws_access_key_id" {
  value = aws_iam_access_key.filemanager_access_key.id
}

output "aws_secret_access_key" {
  value     = aws_iam_access_key.filemanager_access_key.secret
  sensitive = true
}

resource "aws_security_group" "securitygroup" {
  name        = "ec2-securitygroup"
  description = "Libera o acesso HTTP e SSH"

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Gera chave privada (local)
resource "tls_private_key" "ssh_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Envia a chave publica para o EC2 na AWS
resource "aws_key_pair" "ec2_key" {
  key_name   = "filemanager-public-key"
  public_key = tls_private_key.ssh_key.public_key_openssh
}

# Salva chave privada em arquivo local
resource "local_file" "private_key" {
  content  = tls_private_key.ssh_key.private_key_pem
  filename = "filemanager-private-key.pem"
}

resource "aws_instance" "servidor" {
  ami                     = "ami-0cae6d6fe6048ca2c"
  instance_type           = "t3.micro"
  key_name                = aws_key_pair.ec2_key.key_name
  user_data               = templatefile("${path.module}/user_data.sh", {
    aws_region            = var.aws_region
    s3_bucket_name        = var.s3_bucket_name
    aws_access_key_id     = aws_iam_access_key.filemanager_access_key.id
    aws_secret_access_key = aws_iam_access_key.filemanager_access_key.secret
    docker_hub_image      = var.docker_hub_image
  })
  vpc_security_group_ids = [aws_security_group.securitygroup.id]
}

output "public_ip" {
  value = aws_instance.servidor.public_ip
}

output "public_dns" {
  value = aws_instance.servidor.public_dns

}

output "default_ssh_user" {
  value = "ec2-user" # usuario padrao que jah vem na imagem (AMI)
}