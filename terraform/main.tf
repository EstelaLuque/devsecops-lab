provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "bucket_seguro" {
  bucket = "mi-bucket-devsecops-demo-12345"
}

resource "aws_s3_bucket_public_access_block" "publico" {
  bucket                  = aws_s3_bucket.bucket_seguro.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# CORRECCIÓN: Versionado habilitado
resource "aws_s3_bucket_versioning" "versionado" {
  bucket = aws_s3_bucket.bucket_seguro.id
  versioning_configuration {
    status = "Enabled"
  }
}

# CORRECCIÓN: Bucket separado para guardar logs de acceso
resource "aws_s3_bucket" "bucket_logs" {
  bucket = "mi-bucket-devsecops-demo-12345-logs"
}

# CORRECCIÓN: Logging de acceso habilitado
resource "aws_s3_bucket_logging" "logging" {
  bucket        = aws_s3_bucket.bucket_seguro.id
  target_bucket = aws_s3_bucket.bucket_logs.id
  target_prefix = "log/"
}

# CORRECCIÓN: Notificaciones de eventos (requiere un topic SNS)
resource "aws_sns_topic" "notificaciones_bucket" {
  name = "notificaciones-bucket-devsecops"
}

resource "aws_s3_bucket_notification" "notificaciones" {
  bucket = aws_s3_bucket.bucket_seguro.id

  topic {
    topic_arn = aws_sns_topic.notificaciones_bucket.arn
    events    = ["s3:ObjectCreated:*"]
  }
}

resource "aws_security_group" "sg_seguro" {
  name = "sg_ssh_restringido"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
    # CORRECCIÓN: Descripción obligatoria de la regla
    description = "Acceso SSH restringido a red privada interna"
  }
}

# CORRECCIÓN: Security Group asociado explícitamente a un recurso (ejemplo con ENI)
resource "aws_network_interface" "eni_asociada" {
  subnet_id       = aws_default_subnet.default.id
  security_groups = [aws_security_group.sg_seguro.id]
}

resource "aws_default_subnet" "default" {
  availability_zone = "us-east-1a"
}
