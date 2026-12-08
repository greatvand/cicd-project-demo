output "server_public_ip" {
  description = "Public IP of the k3s server node"
  value       = aws_instance.server.public_ip
}

output "worker_public_ip" {
  description = "Public IP of the k3s worker node"
  value       = aws_instance.worker.public_ip
}

output "server_private_ip" {
  description = "The worker uses this address to join the cluster in Block 3"
  value       = aws_instance.server.private_ip
}

output "worker_private_ip" {
  description = "Private IP of the worker node"
  value       = aws_instance.worker.private_ip
}

output "ssh_server" {
  value = "ssh -i ~/.ssh/cicd-key ubuntu@${aws_instance.server.public_ip}"
}

output "ssh_worker" {
  value = "ssh -i ~/.ssh/cicd-key ubuntu@${aws_instance.worker.public_ip}"
}

output "app_url" {
  description = "Public URL for the smoke test and health check in later blocks"
  value       = "http://${aws_instance.server.public_ip}"
}