output "k3s_node_public_ip" {
  description = "Adresse IP publique du nœud K3s"
  value       = aws_instance.k3s_node.public_ip
}

output "k3s_node_private_ip" {
  description = "Adresse IP privée du nœud K3s"
  value       = aws_instance.k3s_node.private_ip
}
