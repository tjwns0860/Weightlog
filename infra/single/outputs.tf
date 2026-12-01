output "public_ip" {
  description = "새 EC2의 공인 IPv4 (GitHub Secret EC2_HOST에 입력)"
  value       = aws_instance.app.public_ip
}

output "web_url" {
  description = "브라우저로 열 웹 주소"
  value       = "http://${aws_instance.app.public_ip}:8080"
}

output "ssh_command" {
  description = "pem 파일이 있는 폴더에서 실행할 SSH 명령"
  value       = "ssh -i ${var.key_name}.pem ubuntu@${aws_instance.app.public_ip}"
}

output "security_group_id" {
  description = "설정 점검용 보안 그룹 ID"
  value       = aws_security_group.app.id
}
