terraform {
  required_version = "~> 1.5" # Terraform自体のバージョン指定

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # 実務ではここに S3 Backend（Stateファイルの保存先）の設定も書きます
  # backend "s3" { ... }
}

provider "aws" {
  region = "ap-northeast-1"

  default_tags {
    tags = {
      Environment = "dev"
      Project     = "image-analysis"
    }
  }
}