# Projet DevOps Complet et Professionnel : De GitHub au Monitoring

Ce projet est une démonstration complète et réaliste d'une chaîne d'intégration et de livraison continues (CI/CD) moderne, intégrant les outils essentiels de l'écosystème DevOps. Il est conçu pour servir de référence professionnelle, permettant de pratiquer et de maîtriser l'ensemble du cycle de vie d'une application, de l'infrastructure au monitoring.

## 1. Architecture Globale

L'architecture est centrée sur un pipeline Jenkins déclenché par GitHub, qui orchestre la construction, l'analyse, le déploiement sur Kubernetes, et la supervision de notre microservice RESTful (FastAPI).

| Composant | Outil | Rôle dans le Pipeline |
| :--- | :--- | :--- |
| **Code Source** | GitHub | Dépôt central, déclencheur du pipeline. |
| **CI/CD** | Jenkins | Moteur d'automatisation du pipeline. |
| **Qualité** | SonarQube | Analyse statique du code et gestion de la "Quality Gate". |
| **Conteneurisation** | Docker | Empaquetage du microservice FastAPI. |
| **Infrastructure (IaC)** | Terraform | Provisionnement simulé de la VM hôte (AWS). |
| **Configuration** | Ansible | Installation et configuration de K3s et Docker sur la VM. |
| **Orchestration** | Kubernetes (K3s) | Gestion du déploiement, de la mise à l'échelle et de la haute disponibilité. |
| **Supervision** | Prometheus & Grafana | Collecte des métriques et visualisation des performances. |
| **Trafic/Sécurité** | Caddy | Reverse Proxy sécurisé avec gestion automatique du HTTPS. |

## 2. Structure du Projet

```
devops-project/
├── app/                      # Microservice FastAPI
│   ├── src/
│   │   └── main.py           # Code source de l'API
│   ├── tests/
│   │   └── test_main.py      # Tests unitaires Pytest
│   ├── Dockerfile            # Définition du conteneur
│   └── requirements.txt      # Dépendances Python
├── ci-cd/
│   └── Jenkinsfile           # Pipeline CI/CD as Code
├── config/
│   ├── inventory.ini         # Inventaire Ansible
│   └── playbooks/
│       └── setup_k3s.yml     # Playbook d'installation K3s
├── infra/
│   ├── main.tf               # Définition des ressources (VPC, VM, SG)
│   ├── variables.tf          # Variables de configuration
│   └── outputs.tf            # Sorties (IP publique de la VM)
├── k8s/
│   ├── deployment.yaml       # Manifest de déploiement Kubernetes
│   └── service.yaml          # Manifest de service (NodePort)
├── monitoring/
│   ├── prometheus.yml        # Configuration des cibles de scraping
│   └── grafana-datasource.yaml # Configuration de la source de données Grafana
├── proxy/
│   └── Caddyfile             # Configuration du Reverse Proxy Caddy
└── sonar-project.properties  # Configuration de l'analyse SonarQube
```

## 3. Détail des Composants et Explications

### 3.1 Application : Microservice FastAPI

Le microservice simule une API de gestion de tâches.

*   **`app/src/main.py`** : Définit les endpoints RESTful (`/`, `/tasks`, `/tasks/{id}`). L'utilisation de `os.environ.get("APP_VERSION")` démontre comment le pipeline CI/CD peut injecter des variables d'environnement (comme le numéro de build) dans l'application conteneurisée.
*   **`app/requirements.txt`** : Liste les dépendances de production (`fastapi`, `uvicorn`) et de test (`pytest`, `httpx`).
*   **`app/Dockerfile`** : Utilise une image Python slim, installe les dépendances et démarre l'application avec `uvicorn`, un serveur ASGI de production, garantissant robustesse et performance.

### 3.2 Infrastructure as Code (IaC) : Terraform

Les fichiers dans `infra/` simulent le provisionnement d'une infrastructure sur AWS.

*   **`infra/main.tf`** : Définit les ressources clés : un VPC, un sous-réseau public, un groupe de sécurité (autorisant SSH et le port de l'application 8080), et une instance EC2 (notre futur nœud K3s).
*   **Explication :** Terraform garantit que l'infrastructure est reproductible et versionnée. L'adresse IP publique de l'instance est exportée via `outputs.tf` pour être utilisée par Ansible.

### 3.3 Configuration Management : Ansible

Ansible prend le relais pour configurer le nœud provisionné.

*   **`config/inventory.ini`** : Définit le groupe `[k3s_master]` et utilise `ansible_host=1.2.3.4` (à remplacer par l'IP réelle de Terraform) pour cibler la VM.
*   **`config/playbooks/setup_k3s.yml`** :
    *   Met à jour le système.
    *   Installe Docker (bien que K3s puisse utiliser containerd, Docker est souvent requis pour Jenkins et le build local).
    *   Installe K3s via le script officiel.
    *   Configure le fichier `kubeconfig` pour l'utilisateur `ubuntu`, permettant l'accès au cluster.

### 3.4 Intégration Continue : Jenkins et SonarQube

Le cœur de l'automatisation.

*   **`ci-cd/Jenkinsfile`** : Pipeline déclaratif structuré en étapes :
    *   **Tests Unitaires :** Exécute `pytest` et publie les résultats.
    *   **Analyse de Code (SonarQube) :** Utilise le plugin SonarQube pour analyser la qualité du code.
    *   **Build & Push Docker Image :** Construit l'image avec un tag unique (`build-${env.BUILD_NUMBER}`) et la pousse vers un registre Docker (nécessite des identifiants Jenkins).
    *   **Déploiement sur K8s :** Met à jour le manifest `k8s/deployment.yaml` avec le nouveau tag d'image et applique les changements au cluster via `kubectl`.
*   **`sonar-project.properties`** : Fournit les métadonnées nécessaires à SonarQube pour l'analyse du code Python.

### 3.5 Orchestration : Kubernetes (K3s)

Les manifests définissent l'état désiré de l'application sur le cluster.

*   **`k8s/deployment.yaml`** : Définit un déploiement avec **3 répliques** pour la haute disponibilité. Il inclut des limites de ressources (`limits`) et un `livenessProbe` pour un redémarrage automatique en cas de défaillance, caractéristiques d'un déploiement professionnel.
*   **`k8s/service.yaml`** : Expose le déploiement via un service de type `NodePort` sur le port **30080**, permettant l'accès depuis l'extérieur du cluster.

### 3.6 Supervision : Prometheus et Grafana

*   **`monitoring/prometheus.yml`** : Configure le scraping de trois cibles : Prometheus lui-même, le nœud K3s (via Node Exporter), et l'application FastAPI. L'utilisation de `kubernetes_sd_configs` pour l'application est la méthode standard pour la découverte automatique des microservices.
*   **`monitoring/grafana-datasource.yaml`** : Manifest Kubernetes (ConfigMap) pour l'auto-configuration de Prometheus comme source de données dans Grafana.

### 3.7 Reverse Proxy : Caddy

*   **`proxy/Caddyfile`** : Configure le domaine `app.devops.local` pour transférer le trafic vers le service Kubernetes exposé sur le port **30080**. Caddy est choisi pour sa simplicité et sa gestion automatique du HTTPS (Let's Encrypt), un standard de sécurité en entreprise.

## 4. Guide d'Exécution (Simulation)

Pour mettre en œuvre ce projet dans un environnement réel, les étapes seraient les suivantes :

1.  **Provisionnement :**
    ```bash
    cd infra
    terraform init
    terraform apply -auto-approve
    # Récupérer l'IP publique : terraform output k3s_node_public_ip
    ```
2.  **Configuration :**
    ```bash
    cd ../config
    # Mettre à jour inventory.ini avec l'IP récupérée
    ansible-playbook -i inventory.ini playbooks/setup_k3s.yml
    ```
3.  **Déploiement du Monitoring :**
    ```bash
    # Déployer Prometheus et Grafana sur le cluster K3s (via Helm ou manifests dédiés)
    # kubectl apply -f monitoring/
    ```
4.  **Configuration Jenkins :**
    *   Créer un job de type Pipeline pointant vers ce dépôt GitHub et le `Jenkinsfile`.
    *   Configurer les identifiants Docker Hub et le serveur SonarQube.
5.  **Lancement du CI/CD :**
    *   Déclencher le build Jenkins (manuellement ou via un webhook GitHub).
6.  **Accès à l'Application :**
    *   Déployer Caddy sur une machine accessible.
    *   Mettre à jour le `Caddyfile` avec l'IP publique du nœud K3s.
    *   Accéder à l'application via le domaine configuré.

---
*Auteur : Manus AI*
*Date : Novembre 2025*
