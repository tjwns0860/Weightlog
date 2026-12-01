# WeightLog 인프라 (5주차 · Terraform)

`infra/single`은 기존 VPC의 퍼블릭 서브넷에 **EC2 1대 + 보안 그룹**을 만들고,
첫 부팅 때 이 저장소의 `deploy/compose.yaml`로 앱을 실행한다.
앱 코드·Docker 이미지·Compose는 4주차와 같다.

## 준비 (내 PC)
- AWS CLI v2.32.0 이상, Terraform 1.7 이상 2 미만
- `aws login --profile study` → `aws sts get-caller-identity --profile study`
- 같은 리전(ap-northeast-2)의 키 페어(.pem), Ubuntu 24.04 x86_64 AMI ID, 퍼블릭 서브넷 ID

## 생성
```bash
cd infra/single
cp terraform.tfvars.example terraform.tfvars   # 자기 값으로 수정
terraform init      # 생성된 .terraform.lock.hcl은 커밋
terraform fmt
terraform validate
terraform plan      # Plan: 2 to add 확인
terraform apply
terraform output
```

## 확인
```bash
ssh -i study-key.pem ubuntu@<public_ip>
cloud-init status --wait
cd ~/Weightlog/deploy && sudo docker compose ps
```
브라우저에서 `web_url` 접속 → 운동 종목 등록 → 새로고침 후 조회.
(백엔드는 메모리에 저장하므로 컨테이너를 다시 만들면 데이터가 사라진다.)

## 변경 연습
`terraform.tfvars`의 `web_cidrs`만 내 IP/32로 바꾸고 `terraform plan`에서
**보안 그룹만 `~`(수정)** 되는지 확인 후 `terraform apply`.
`repo_ref`·`image_tag`를 바꾸면 `user_data_replace_on_change` 때문에 EC2가 **교체(-/+)** 된다.

## CI/CD 연결
- GitHub Secrets: `EC2_HOST` ← 새 `public_ip`, `EC2_FINGERPRINT` ← 새 서버의 호스트 키 지문
- workflow는 `~/Weightlog`에서 `git fetch` → `git checkout <sha>` → `bash deploy/deploy.sh`
- GitHub-hosted runner가 SSH로 들어오려면 시연 동안만 `ssh_cidrs = ["0.0.0.0/0"]` 적용 후 다시 내 IP/32로 복원

## 정리
```bash
cd infra/single
terraform destroy
```
지난주 수동 EC2, 서브넷, 키 페어는 이 State가 관리하지 않으므로 콘솔에서 따로 확인한다.

## Git에 올리지 않는 것
`terraform.tfstate*`, `terraform.tfvars`, `.terraform/`, 저장된 plan, `*.pem`, `.env` (`infra/.gitignore`)
