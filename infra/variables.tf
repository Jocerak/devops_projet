variable "aws_region" {
  description = "Région AWS pour le déploiement"
  type        = string
  default     = "eu-west-3" # Paris
}

variable "ami_id" {
  description = "ID de l'AMI (image de machine) pour l'instance EC2"
  type        = string
  default     = "ami-0abcdef1234567890" # Exemple d'AMI Ubuntu
}

variable "instance_type" {
  description = "Type d'instance EC2 (taille de la VM)"
  type        = string
  default     = "t2.medium"
}

variable "public_key_path" {
  description = "Chemin vers la clé publique SSH pour l'accès à l'instance"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}
