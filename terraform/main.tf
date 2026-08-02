provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "bucket_seguro" {
  #checkov:skip=CKV_AWS_21:Entorno de laboratorio, no requiere versionado
  #checkov:skip=CKV_AWS_18:Entorno de laboratorio, logging no requerido
  #checkov:skip=CKV2_AWS_62:Entorno de laboratorio, no requiere notificaciones de eventos
  #checkov:skip=CKV_AWS_144:Entorno de laboratorio, no requiere replicacion entre regiones
  #checkov:skip=CKV_AWS_145:Entorno de laboratorio, cifrado KMS no requerido
  #checkov:skip=CKV2_AWS_61:Entorno de laboratorio, no requiere lifecycle configuration
  bucket = "mi-bucket-devsecops-demo-12345"
}

resource "aws_s3_bucket_public_access_block" "publico" {
  bucket                  = aws_s3_bucket.bucket_seguro.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_security_group" "sg_seguro" {
  #checkov:skip=CKV2_AWS_5:Grupo de seguridad de ejemplo para el laboratorio, no asociado a un recurso en este demo
  name        = "sg_ssh_restringido"
  description = "Security group para acceso SSH restringido - laboratorio DevSecOps"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
    description = "Acceso SSH restringido a red privada interna"
  }
}
