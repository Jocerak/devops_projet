# Configuration du fournisseur AWS (simulé)
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# 1. Création du VPC (Virtual Private Cloud)
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "devops-vpc"
  }
}

# 2. Création du sous-réseau public
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  tags = {
    Name = "devops-public-subnet"
  }
}

# 3. Création d'une clé SSH (pour l'accès Ansible)
resource "aws_key_pair" "deployer" {
  key_name   = "devops-key"
  public_key = file(var.public_key_path)
}

# 4. Création du groupe de sécurité (autoriser SSH et le trafic web)
resource "aws_security_group" "web_sg" {
  vpc_id = aws_vpc.main.id

  # Règle pour SSH (port 22)
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Règle pour l'application (port 8080)
  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Règle de sortie (tout trafic autorisé)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "devops-web-sg"
  }
}

# 5. Création de l'instance EC2 (notre nœud K3s)
resource "aws_instance" "k3s_node" {
  ami           = var.ami_id
  instance_type = var.instance_type
  subnet_id     = aws_subnet.public.id
  key_name      = aws_key_pair.deployer.key_name
  security_groups = [aws_security_group.web_sg.name]
  associate_public_ip_address = true

  tags = {
    Name = "k3s-master-node"
  }
}
