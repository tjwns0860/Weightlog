# ---------- AWS 연결 ----------
variable "region" {
  description = "리소스를 만들 AWS 리전"
  type        = string
  default     = "ap-northeast-2"
}

variable "aws_profile" {
  description = "aws login --profile 로 승인한 AWS CLI 프로필 이름"
  type        = string
  default     = "study"
}

# ---------- 서버 사양 ----------
variable "ami_id" {
  description = "같은 리전의 Canonical Ubuntu 24.04 x86_64 AMI ID"
  type        = string

  validation {
    condition     = can(regex("^ami-[0-9a-f]{8,17}$", var.ami_id))
    error_message = "ami_id는 ami-로 시작하는 실제 AMI ID여야 합니다."
  }
}

variable "instance_type" {
  description = "EC2 인스턴스 유형 (계정의 프리 티어 대상 여부를 확인)"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "같은 리전에 미리 만든 EC2 키 페어 이름 (.pem과 대응)"
  type        = string
}

variable "subnet_id" {
  description = "기존 VPC의 퍼블릭 서브넷 ID (0.0.0.0/0 → igw- 경로가 있어야 함)"
  type        = string

  validation {
    condition     = can(regex("^subnet-[0-9a-f]+$", var.subnet_id))
    error_message = "subnet_id는 subnet-으로 시작해야 합니다."
  }
}

variable "root_volume_size" {
  description = "루트 EBS 크기(GiB)"
  type        = number
  default     = 16
}

# ---------- 접속 경로 ----------
variable "ssh_cidrs" {
  description = "SSH(22) 출발지 CIDR 목록. 평소에는 내 IP/32"
  type        = list(string)

  validation {
    condition     = alltrue([for c in var.ssh_cidrs : can(cidrnetmask(c))])
    error_message = "ssh_cidrs의 각 항목은 203.0.113.10/32 같은 IPv4 CIDR이어야 합니다."
  }
}

variable "web_cidrs" {
  description = "웹(8080) 출발지 CIDR 목록. SSH 규칙과 별개"
  type        = list(string)
  default     = ["0.0.0.0/0"]

  validation {
    condition     = alltrue([for c in var.web_cidrs : can(cidrnetmask(c))])
    error_message = "web_cidrs의 각 항목은 IPv4 CIDR이어야 합니다."
  }
}

# ---------- 첫 부팅 때 실행할 앱 ----------
variable "repo_url" {
  description = "Compose 파일을 가져올 공개 Git 저장소 주소"
  type        = string
  default     = "https://github.com/tjwns0860/Weightlog.git"
}

variable "repo_ref" {
  description = "이미 push한 Git 커밋 SHA (7~40자리, 전체 SHA 권장)"
  type        = string

  validation {
    condition     = can(regex("^[0-9a-f]{7,40}$", var.repo_ref))
    error_message = "repo_ref는 7~40자리 16진수 커밋 SHA여야 합니다."
  }
}

variable "app_dir" {
  description = "EC2의 /home/ubuntu 아래에 clone할 폴더 이름 (GitHub Actions의 원격 작업 경로와 같아야 함)"
  type        = string
  default     = "Weightlog"

  validation {
    condition     = can(regex("^[A-Za-z0-9._-]+$", var.app_dir))
    error_message = "app_dir는 영문·숫자·._- 만 사용할 수 있습니다."
  }
}

variable "dockerhub_username" {
  description = "이미지를 게시한 Docker Hub 사용자 이름"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]+([._-][a-z0-9]+)*$", var.dockerhub_username))
    error_message = "dockerhub_username 형식이 올바르지 않습니다."
  }
}

variable "image_tag" {
  description = "처음 실행할 Docker 이미지 태그 (프론트·백엔드 양쪽에 존재해야 함)"
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9_][A-Za-z0-9._-]{0,127}$", var.image_tag))
    error_message = "image_tag 형식이 올바르지 않습니다."
  }
}
