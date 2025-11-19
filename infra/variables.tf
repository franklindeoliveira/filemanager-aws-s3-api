variable "aws_region" {
  description = "Regiao AWS onde os recursos serao criados"
  type        = string
  default     = "us-east-1"
}

variable "s3_user_name" {
  description = "Nome do usuario s3 a ser criado"
  type        = string
}

variable "s3_bucket_name" {
  description = "Nome do bucket S3 a ser criado"
  type        = string
}

variable "docker_hub_image" {
  description = "Nome da imagem da API a ser iniciada no boot do servidor"
  type        = string
}
