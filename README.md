# Instruções

Esse projeto é uma API REST com Spring Boot e Docker que acessa o S3. Toda a infra é provisionada na AWS via Terraform.

## Pré-requisitos

Antes de tudo, você precisa ter:
- Conta AWS (pode ser Free Tier)
- AWS CLI instalado e configurado com suas credenciais (aws configure)
- Conta no Docker Hub para subir a imagem Docker
- Instalado: Terraform, Docker, Git, curl, Maven

## Publicando a API de acesso ao S3 no Docker Hub: 
```
- git clone http://github.com/franklindeoliveira/filemanager-aws-s3-api.git
- cd filemanager-aws-s3-api
- mvn clean package
- docker build -t <seu user dockerhub>/filemanager-aws-s3-api .
- docker login
- docker push <seu user dockerhub>/filemanager-aws-s3-api
```
## Criando a infra (bucket S3 + servidor EC2 com Docker)

Definir as variáveis para criar a infra no "terraform.tfvars", conforme exemplo abaixo:
```
aws_region       = "us-east-1"
s3_user_name    = "filemanager-user"
s3_bucket_name   = "filemanager-bucket-1g84nds73jd41"
docker_hub_image = "franklindeoliveira/filemanager-aws-s3-api"
```

Ao executar o 'terraform apply' abaixo será criado o servidor Linux (EC2) na AWS inicializando no boot (ver user_data.sh) a API hospedada no Docker Hub. Ao final do comando será exibido o <public_dns> a ser usado nos Testes a seguir. 
```
cd infra/
terraform init
terraform plan
terraform apply
```

## Testes

- Upload: curl -F "file=@teste.txt" http://<public_dns>/s3/upload
- Listagem: curl http://<public_dns>/s3/list
- Download: curl "http://<public_dns>/s3/download?key=teste.txt"

## Removendo a infra:
```
terraform destroy
```