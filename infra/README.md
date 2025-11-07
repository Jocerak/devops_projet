# Infrastructure as Code (IaC) avec Terraform

Ce répertoire contient les fichiers Terraform pour simuler le déploiement de l'infrastructure cible (ici, sur AWS).

**NOTE IMPORTANTE :**
L'exécution réelle de ces fichiers nécessite :
1.  Des identifiants AWS valides configurés.
2.  Une clé SSH existante au chemin spécifié dans `variables.tf`.
3.  Un AMI ID valide pour la région choisie.

**Commandes à exécuter (dans un environnement réel) :**
1.  `terraform init`
2.  `terraform plan`
3.  `terraform apply`

Les sorties (`outputs.tf`) fourniront l'adresse IP publique du nœud K3s, qui sera utilisée par Ansible pour la configuration.
