# Output the public IP address of the Jenkins EC2 instance [cite: 23]
output "jenkins_server_public_ip" {
  description = "Public IP address of the Jenkins EC2 server."
  value       = aws_instance.jenkins_server.public_ip
}

# If you were to add an EKS cluster, you would output its details here [cite: 24]
# output "eks_cluster_endpoint" {
#   description = "Endpoint for the EKS Kubernetes API server."
#   value       = module.eks.cluster_endpoint
# }