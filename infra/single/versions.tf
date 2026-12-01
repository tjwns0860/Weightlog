terraform {
  required_version = ">= 1.7, < 2.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.32.1, < 7.0"
    }
  }
}

provider "aws" {
  region  = var.region
  profile = var.aws_profile

  # 이 구성이 만드는 모든 리소스에 공통 태그를 붙여 콘솔에서 찾기 쉽게 한다.
  default_tags {
    tags = {
      Project   = "weightlog"
      Week      = "week5"
      ManagedBy = "terraform"
    }
  }
}
