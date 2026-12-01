# 입력한 ami_id가 Canonical의 Ubuntu 24.04 x86_64 이미지인지 확인하며 조회
data "aws_ami" "ubuntu" {
  owners = ["099720109477"] # Canonical

  filter {
    name   = "image-id"
    values = [var.ami_id]
  }

  filter {
    name   = "name"
    values = ["ubuntu/images/*ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

# 같은 리전에 미리 만든 키 페어 조회 (pem 파일 자체는 전달하지 않음)
data "aws_key_pair" "study" {
  key_name = var.key_name
}

resource "aws_instance" "app" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = var.instance_type
  key_name      = data.aws_key_pair.study.key_name
  subnet_id     = data.aws_subnet.selected.id

  associate_public_ip_address = true

  vpc_security_group_ids = [
    aws_security_group.app.id
  ]

  # 내 PC에서 템플릿의 ${...}를 채운 뒤 완성된 스크립트를 첫 부팅 때 실행
  user_data = templatefile("${path.module}/bootstrap.sh.tftpl", {
    repo_url           = var.repo_url
    repo_ref           = var.repo_ref
    app_dir            = var.app_dir
    dockerhub_username = var.dockerhub_username
    image_tag          = var.image_tag
  })

  # 부팅 스크립트나 그 입력값이 바뀌면 EC2를 "교체"한다. (plan에서 -/+ 확인)
  user_data_replace_on_change = true

  # T2/T3 계열 추가 CPU 크레딧 과금 방지
  credit_specification {
    cpu_credits = "standard"
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.root_volume_size
    encrypted             = true
    delete_on_termination = true # 종료 시 루트 디스크도 삭제 → 필요한 데이터는 먼저 백업
  }

  # IMDSv2만 허용
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  tags = {
    Name = "weightlog-week5"
  }
}
