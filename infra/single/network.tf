# data: 이미 있는 서브넷을 "조회"만 한다. (새로 만들지 않음)
data "aws_subnet" "selected" {
  id = var.subnet_id
}

# resource: 새 EC2에 붙일 보안 그룹을 "생성"한다.
resource "aws_security_group" "app" {
  name_prefix = "weightlog-app-"
  description = "WeightLog week5: SSH from ssh_cidrs, web 8080 from web_cidrs"
  vpc_id      = data.aws_subnet.selected.vpc_id

  # 관리용 SSH: 지정한 출발지만 허용
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.ssh_cidrs
  }

  # 웹: EC2 8080 → frontend 컨테이너(Nginx) 80
  ingress {
    description = "Web (Nginx via Compose 8080:80)"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = var.web_cidrs
  }

  # 나가는 통신: apt, git clone, docker pull
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "weightlog-week5-sg"
  }

  # 이름이 바뀌어 교체될 때 새 보안 그룹을 먼저 만들고 기존 것을 지운다.
  lifecycle {
    create_before_destroy = true
  }
}
