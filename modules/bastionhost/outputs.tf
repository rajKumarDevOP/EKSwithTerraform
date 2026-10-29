output "bastionhost_instance_id" {
  value = aws_instance.bastionhost.id
}

output "bastionhost_public_ip" {
  value = aws_instance.bastionhost.public_ip
}
