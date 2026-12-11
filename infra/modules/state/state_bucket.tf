locals {
  bucket_name = var.bucket_name != null ? var.bucket_name : var.state_bucket_name
  kms_key_arn = var.kms_key_arn != null ? var.kms_key_arn : var.kms_master_key_id

  default_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }

  bucket_tags = merge(
    local.default_tags,
    var.tags,
    {
      Name = local.bucket_name
    }
  )
}

resource "aws_s3_bucket" "state_bucket" {
  bucket        = local.bucket_name
  force_destroy = var.force_destroy
  tags          = local.bucket_tags
}

resource "aws_s3_bucket_public_access_block" "state_bucket" {
  bucket = aws_s3_bucket.state_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "state_bucket" {
  bucket = aws_s3_bucket.state_bucket.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "state_bucket" {
  bucket = aws_s3_bucket.state_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = local.kms_key_arn != null ? "aws:kms" : "AES256"
      kms_master_key_id = local.kms_key_arn
    }

    bucket_key_enabled = local.kms_key_arn != null
  }
}