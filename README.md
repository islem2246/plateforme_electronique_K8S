# Plateforme de Paiement Électronique - Guide Kubernetes

## 📋 Table des matières

- [Gestion de Minikube](#gestion-de-minikube)
- [Déploiement des pods](#déploiement-des-pods)
- [Commandes de vérification](#commandes-de-vérification)
- [Gestion des pods](#gestion-des-pods)
- [Accès aux services](#accès-aux-services)
- [Dépannage](#dépannage)

---

## 🧩 Composants

### 1. Frontend (Présentation)

| Composant | Image | Taille | Rôle |
|-----------|-------|--------|------|
| frontend | plateforme-frontend:latest | 49.4MB | Interface utilisateur admin |

### 2. API Gateway (Point d'entrée)

| Composant | Image | Taille | Rôle |
|-----------|-------|--------|------|
| api-gateway | plateforme-gateway:latest | 256MB | Routage, load balancing, sécurité |

### 3. Service Discovery

| Composant | Image | Taille | Rôle |
|-----------|-------|--------|------|
| eureka-server | plateforme-eureka:latest | 260MB | Enregistrement et découverte des services |

### 4. Microservices métier

| Service | Image | Taille | Rôle |
|---------|-------|--------|------|
| user-auth-service | plateforme-userauth:latest | 301MB | Authentification, gestion utilisateurs |
| invoice-service | plateforme-invoice:latest | 294MB | Gestion des factures |
| payment-service | plateforme-payment:latest | 293MB | Traitement des paiements |
| subscription-service | plateforme-subscription:latest | 284MB | Gestion des abonnements |
| notification-service | plateforme-notification:latest | 206MB | Envoi de notifications/emails |
| signature-service | plateforme-signature:latest | 206MB | Signature électronique |

### 5. Infrastructure

| Composant | Image | Taille | Rôle |
|-----------|-------|--------|------|
| postgresql | postgres:15-alpine | 274MB | Base de données relationnelle |
| redis | redis:7-alpine | 41.4MB | Cache et sessions |
| keycloak | quay.io/keycloak/keycloak:22.0 | 443MB | Identity & Access Management (SSO) |

---

## 🗂️ Structure des fichiers

```
plateforme_electronique_k8s/
│
├── namespace.yaml
│
├── infrastructure/
│   ├── postgresql/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   ├── configmap.yaml
│   │   └── pvc.yaml
│   │
│   ├── redis/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   └── pvc.yaml
│   │
│   └── keycloak/
│       ├── deployment.yaml
│       ├── service.yaml
│       └── configmap.yaml
│
├── discovery/
│   └── eureka-server/
│       ├── deployment.yaml
│       └── service.yaml
│
├── gateway/
│   └── api-gateway/
│       ├── deployment.yaml
│       ├── service.yaml
│       └── configmap.yaml
│
├── services/
│   ├── user-auth-service/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   └── configmap.yaml
│   │
│   ├── invoice-service/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   └── configmap.yaml
│   │
│   ├── payment-service/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   └── configmap.yaml
│   │
│   ├── subscription-service/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   └── configmap.yaml
│   │
│   ├── notification-service/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   └── configmap.yaml
│   │
│   └── signature-service/
│       ├── deployment.yaml
│       ├── service.yaml
│       └── configmap.yaml
│
├── frontend/
│   ├── deployment.yaml
│   ├── service.yaml
│   └── configmap.yaml
│
├── ingress/
│   └── ingress.yaml
│
├── deploy.sh
└── README.md
```

---

## 🧱 Stack technologique

| Couche | Technologies |
|--------|--------------|
| Frontend | React/Angular, Nginx |
| Backend | Java, Spring Boot, Spring Cloud |
| Gateway | Spring Cloud Gateway |
| Discovery | Netflix Eureka |
| Sécurité | Keycloak (OAuth2/OIDC), JWT |
| Base de données | PostgreSQL |
| Cache | Redis |
| Conteneurisation | Docker |
| Orchestration | Kubernetes (Minikube) |

---

## 🔗 Flux de communication

```
┌────────┐     ┌──────────┐     ┌─────────────┐     ┌─────────────────┐
│  User  │────▶│ Frontend │────▶│ API Gateway │────▶│  Microservices  │
└────────┘     └──────────┘     └──────┬──────┘     └────────┬────────┘
                                       │                     │
                                       ▼                     ▼
                                ┌─────────────┐      ┌──────────────┐
                                │   Eureka    │      │  PostgreSQL  │
                                │  (Discovery)│      │  Redis       │
                                └─────────────┘      │  Keycloak    │
                                                     └──────────────┘
```

---

## ✅ Prérequis

- Docker
- Minikube
- kubectl

---

## 🛠️ Installation

1. Démarrer Minikube
   ```bash
   minikube start --memory=8192 --cpus=4
   ```

2. Charger les images dans Minikube
   ```bash
   minikube image load plateforme-eureka:latest
   minikube image load plateforme-gateway:latest
   minikube image load plateforme-frontend:latest
   minikube image load plateforme-invoice:latest
   minikube image load plateforme-notification:latest
   minikube image load plateforme-payment:latest
   minikube image load plateforme-signature:latest
   minikube image load plateforme-subscription:latest
   minikube image load plateforme-userauth:latest
   ```

3. Déployer la plateforme
   ```bash
   chmod +x deploy.sh
   ./deploy.sh
   ```

---

## 🧰 Commandes utiles

Voir les pods
```bash
kubectl get pods -n plateforme
```

Voir les services
```bash
kubectl get svc -n plateforme
```

Voir les logs d'un pod
```bash
kubectl logs -f <nom-du-pod> -n plateforme
```

Accéder à un pod
```bash
kubectl exec -it <nom-du-pod> -n plateforme -- /bin/sh
```

Port-forward pour accès local
```bash
# Frontend
kubectl port-forward svc/frontend 3001:80 -n plateforme

# API Gateway
kubectl port-forward svc/api-gateway 8080:8080 -n plateforme

# Eureka
kubectl port-forward svc/eureka-server 8761:8761 -n plateforme

# Keycloak
kubectl port-forward svc/keycloak 8180:8080 -n plateforme
```

Supprimer tout
```bash
kubectl delete namespace plateforme
```

---

## 📋 Tableau récapitulatif des pods

| Pod | Port | Fonction |
|-----|------|----------|
| frontend | 80 | Interface admin |
| api-gateway | 8080 | Point d'entrée API |
| eureka-server | 8761 | Service discovery |
| user-auth-service | 8081 | Authentification |
| invoice-service | 8082 | Factures |
| payment-service | 8083 | Paiements |
| subscription-service | 8084 | Abonnements |
| notification-service | 8085 | Notifications |
| signature-service | 8086 | Signatures |
| postgresql | 5432 | Base de données |
| redis | 6379 | Cache |
| keycloak | 8080 | IAM/SSO |

---

## 📦 Total des composants

- 1 Frontend
- 1 API Gateway
- 1 Service Discovery
- 6 Microservices métier
- 3 Infrastructure (PostgreSQL, Redis, Keycloak)
- Total : 12 pods

---

## 🚀 Gestion de Minikube

### Arrêter Minikube proprement

```bash
minikube stop
```

Cette commande arrête tous les pods automatiquement, sauvegarde l'état du cluster et libère les ressources (CPU, RAM).

### Démarrer Minikube

```bash
minikube start
```

### Activer le provisionneur de stockage

```bash
minikube addons enable storage-provisioner
```

### Autres commandes Minikube

| Action | Commande |
|--------|----------|
| Arrêter | `minikube stop` |
| Démarrer | `minikube start` |
| Voir le statut | `minikube status` |
| Accéder au dashboard | `minikube dashboard` |
| Supprimer complètement | `minikube delete` |

---

## 📦 Déploiement des pods

### Option 1 : Tout déployer en une seule commande

```bash
kubectl apply -f ~/plateforme_electronique/k8s/ --recursive
```

### Option 2 : Déployer service par service

```bash
# Namespace (si vous en avez un)
kubectl apply -f ~/plateforme_electronique/k8s/namespace.yaml

# Base de données
kubectl apply -f ~/plateforme_electronique/k8s/postgres/
kubectl apply -f ~/plateforme_electronique/k8s/redis/

# Infrastructure
kubectl apply -f ~/plateforme_electronique/k8s/keycloak/
kubectl apply -f ~/plateforme_electronique/k8s/eureka/

# Services métier
kubectl apply -f ~/plateforme_electronique/k8s/api-gateway/
kubectl apply -f ~/plateforme_electronique/k8s/user-auth/
kubectl apply -f ~/plateforme_electronique/k8s/payment/
kubectl apply -f ~/plateforme_electronique/k8s/invoice/
kubectl apply -f ~/plateforme_electronique/k8s/subscription/
kubectl apply -f ~/plateforme_electronique/k8s/notification/
kubectl apply -f ~/plateforme_electronique/k8s/signature/

# Frontend
kubectl apply -f ~/plateforme_electronique/k8s/frontend/
```

---

## ✅ Commandes de vérification

| Action | Commande |
|--------|----------|
| Voir tous les pods | `kubectl get pods` |
| Voir les pods en temps réel | `kubectl get pods -w` |
| Voir tous les pods (tous namespaces) | `kubectl get pods -A` |
| Voir les services et leurs ports | `kubectl get svc` |
| Voir les déploiements | `kubectl get deployments` |
| Voir tout | `kubectl get all` |

---

## 🔄 Gestion des pods

### Redémarrer un déploiement

```bash
kubectl rollout restart deployment <nom-du-deployment>
```

Exemples :

```bash
kubectl rollout restart deployment frontend
kubectl rollout restart deployment api-gateway
kubectl rollout restart deployment payment-service
```

### Supprimer un pod (il sera recréé automatiquement)

```bash
kubectl delete pod <nom-du-pod>
```

### Supprimer tous les pods

```bash
kubectl delete pods --all
```

### Supprimer tous les déploiements

```bash
kubectl delete deployments --all
```

---

## 🌐 Accès aux services

### Obtenir l'URL du frontend

```bash
minikube service frontend --url
```

### Obtenir l'URL d'un service spécifique

```bash
minikube service <nom-du-service> --url
```

### Liste des services exposés

| Service | Port interne | Commande pour obtenir l'URL |
|---------|--------------|----------------------------|
| Frontend | 80 | `minikube service frontend --url` |
| API Gateway | 8080 | `minikube service api-gateway --url` |
| Eureka | 8761 | `minikube service eureka --url` |
| Keycloak | 8080 | `minikube service keycloak --url` |

---

## 🔧 Dépannage

### Voir les logs d'un pod

```bash
kubectl logs <nom-du-pod>
```

### Voir les logs en temps réel

```bash
kubectl logs -f <nom-du-pod>
```

### Voir les logs d'un déploiement

```bash
kubectl logs -l app=frontend
kubectl logs -l app=api-gateway
```

### Accéder au shell d'un pod

```bash
kubectl exec -it <nom-du-pod> -- /bin/sh
```

### Décrire un pod (pour voir les erreurs)

```bash
kubectl describe pod <nom-du-pod>
```

### Vérifier les événements du cluster

```bash
kubectl get events --sort-by='.lastTimestamp'
```

---

## 📊 Architecture des services

```
┌─────────────────────────────────────────────────────────────┐
│                        FRONTEND                              │
│                    (Nginx - port 80)                         │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                      API GATEWAY                             │
│                    (Spring - port 8080)                      │
└─────────────────────────────────────────────────────────────┘
                              │
        ┌─────────────────────┼─────────────────────┐
        ▼                     ▼                     ▼
┌───────────────┐   ┌───────────────┐   ┌───────────────┐
│  User Auth    │   │   Payment     │   │   Invoice     │
│  Service      │   │   Service     │   │   Service     │
└───────────────┘   └───────────────┘   └───────────────┘
        │                     │                     │
        ▼                     ▼                     ▼
┌───────────────┐   ┌───────────────┐   ┌───────────────┐
│ Subscription  │   │ Notification  │   │  Signature    │
│  Service      │   │   Service     │   │   Service     │
└───────────────┘   └───────────────┘   └───────────────┘
                              │
        ┌─────────────────────┼─────────────────────┐
        ▼                     ▼                     ▼
┌───────────────┐   ┌───────────────┐   ┌───────────────┐
│  PostgreSQL   │   │    Redis      │   │   Keycloak    │
│  (port 5432)  │   │  (port 6379)  │   │  (port 8080)  │
└───────────────┘   └───────────────┘   └───────────────┘
```

---

## 🔁 Workflow complet

### Démarrage complet

```bash
# 1. Démarrer Minikube
minikube start

# 2. Configurer Docker pour utiliser Minikube (si rebuild nécessaire)
eval $(minikube docker-env)

# 3. Déployer tous les services
kubectl apply -f ~/plateforme_electronique/k8s/ --recursive

# 4. Vérifier que tout est en cours d'exécution
kubectl get pods -w

# 5. Obtenir l'URL du frontend
minikube service frontend --url
```

### Arrêt complet

```bash
# Arrêter Minikube (arrête tous les pods)
minikube stop
```

---

## 📝 Notes importantes

1. **Persistence des données** : Les données PostgreSQL et Redis sont stockées dans des PersistentVolumes. Elles survivent aux redémarrages de pods mais pas à `minikube delete`.

2. **Images Docker** : Si vous modifiez le code, reconstruisez les images dans le contexte Minikube :
   ```bash
   eval $(minikube docker-env)
   docker build -t <nom-image>:latest <chemin>
   kubectl rollout restart deployment <nom>
   ```

   Pour le frontend (build local sans npm dans Docker) :
   ```bash
   cd frontend
   npm ci
   npm run build
   eval $(minikube docker-env)
   docker build -f Dockerfile.runtime -t plateforme-frontend:latest .
   kubectl rollout restart deployment frontend
   ```

3. **Ressources** : Minikube utilise les ressources de votre machine. Ajustez si nécessaire :
   ```bash
   minikube start --cpus=2 --memory=3072
   ```
### ou bien simplement

   ```bash
   minikube start --driver=docker
   ```

4. **Frontend** : utilisez l'URL Minikube (`minikube service frontend --url`) pour tester l'API.
   `serve -s build` ne proxy pas `/api` et affichera un mode hors-ligne.

---

## 🛠️ Dépannage rapide (frontend)

1. **Pas de données sur le dashboard** :
   - Vérifiez que l'API répond depuis l'URL Minikube :
     ```bash
     curl "$(minikube service frontend --url)/api/payments"
     curl "$(minikube service frontend --url)/api/invoices?ownerUserId=11111111-1111-1111-1111-111111111111&page=0&size=10"
     ```
   - Si `/api/invoices` renvoie `400`, il manque le paramètre `ownerUserId`.

2. **Erreur "Unable to load data from the API Gateway"** :
   - Assurez-vous d'ouvrir `http://192.168.49.2:30111` (pas `localhost:3000`).
   - Faites un hard refresh (Ctrl+Shift+R) pour éviter un bundle en cache.

3. **Reconstruire le frontend pour K8s** :
   ```bash
   ./build-frontend-k8s.sh
   ```
---

*Documentation générée pour la Plateforme de Paiement Électronique*
