# Trabalho Prático 3 — Docker, Kubernetes e Comparação Multicloud

**Curso:** CST em Sistemas para Internet — 6º Período | UNIALFA  
**Disciplina:** Cloud Computing e DevOps Avançado  
**Professor:** Diogo P. Ranghetti  

### Integrantes da Equipe:
- **Daniel Satel Pereira** (Docker Hub: [devperidan](https://hub.docker.com/u/devperidan))
- **Felipe Pestana**
- **Kellton Felipe**

---

## 📁 Estrutura do Repositório

```text
.
├── biblioteca/                         # Aplicação Spring Boot 4 / Java 21 oficial
│   ├── Dockerfile                      # Multi-stage build (Maven 3.9 + Temurin 21-JRE)
│   ├── .dockerignore                   # Regras de exclusão para o build Docker
│   ├── pom.xml                         # Dependências da aplicação
│   └── src/                            # Código-fonte Java e templates Thymeleaf
├── k8s/                                # Manifestos declarativos do Kubernetes
│   ├── 1-secret.yaml                   # Secret para token JWT de 256 bits
│   ├── 2-deployment.yaml               # Deployment com 1 réplica, probes e limits
│   ├── 3-service.yaml                  # Service LoadBalancer (GCP GKE e Azure AKS)
│   └── 3-service-nodeport.yaml         # Service NodePort porta 30080 (VPS K3s)
├── scripts/                            # Scripts facilitadores de automação
│   ├── build-local.sh                  # Build da imagem Docker
│   ├── run-local.sh                    # Teste local automatizado com polling
│   ├── push-dockerhub.sh               # Publicação no Docker Hub (devperidan/biblioteca:1.0)
│   ├── deploy-k8s.sh                   # Aplicação no cluster (./scripts/deploy-k8s.sh [cloud|vps])
│   └── cleanup-all.sh                  # Encerramento e limpeza FinOps
├── docs/                               # Documentação técnica e geração do PDF
│   ├── tutorial-trabalho3.md           # Relatório completo em 14 seções
│   ├── style.css                       # Folha de estilo A4 para o PDF
│   ├── gerar-pdf.py                    # Compilador HTML e renderizador Chrome Headless
│   └── gerar-pdf.sh                    # Wrapper bash para compilar o PDF
└── Trabalho3_DevOps_Biblioteca_Equipe.pdf  # PDF OFICIAL DO RELATÓRIO TÉCNICO
```

---

## 🚀 Guia Completo para Reproduzir do Zero

Este projeto foi projetado para ser **100% reproduzível** por qualquer outra equipe ou avaliador. Abaixo estão os passos para rodar a aplicação localmente ou em qualquer cluster Kubernetes.

### 📋 Pré-requisitos
- **Git** instalado
- **Docker** instalado e em execução (não precisa ter Java ou Maven instalados na máquina, pois o Dockerfile já resolve a compilação)
- **kubectl** instalado (apenas se for rodar no Kubernetes)

---

### Opção 1: Executar Localmente via Docker (Mais Rápido)

#### 1. Clonar o repositório:
```bash
git clone <URL_DO_SEU_REPOSITORIO>
cd <PASTA_DO_REPOSITORIO>
```

#### 2. Construir e subir a aplicação:
Você pode usar o script automatizado:
```bash
./scripts/build-local.sh
./scripts/run-local.sh
```

Ou executar diretamente via comandos Docker:
```bash
# Build da imagem via multi-stage:
docker build -t devperidan/biblioteca:1.0 ./biblioteca

# Executar o container:
docker run -d \
  --name biblioteca-local \
  -p 8080:8080 \
  -e API_SECURITY_TOKEN_SECRET="unialfa-cloud-devops-jwt-secret-key-256bits-super-segura-2026" \
  devperidan/biblioteca:1.0
```

#### 3. Validar a aplicação no navegador:
- **Interface Web:** Acesse [http://localhost:8080/login](http://localhost:8080/login)
  - **Login Admin:** `admin` / `admin`
  - **Login Usuário Comum:** `user` / `user`
- **Console do Banco H2:** [http://localhost:8080/h2-console](http://localhost:8080/h2-console) (redireciona para login)

#### 4. Testar a API REST com Token JWT via terminal:
```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin"}'
```
*Saída esperada:* Um token JWT assinado no formato `{"token":"eyJhbGciOi..."}`.

#### 5. Parar o container local:
```bash
docker stop biblioteca-local && docker rm biblioteca-local
```

---

### Opção 2: Executar no Kubernetes (GKE, AKS, K3s ou Minikube)

A imagem já está disponível publicamente no Docker Hub em `devperidan/biblioteca:1.0`, portanto qualquer cluster Kubernetes pode baixá-la diretamente.

#### 1. Conectar ao seu cluster Kubernetes:
Certifique-se de que seu `kubectl` está apontando para o cluster desejado:
```bash
kubectl get nodes
```

#### 2. Aplicar os manifestos:

- **Se estiver no Google Cloud (GKE) ou Azure (AKS):**
```bash
./scripts/deploy-k8s.sh cloud
```
*(Ou aplique manualmente: `kubectl apply -f k8s/1-secret.yaml && kubectl apply -f k8s/2-deployment.yaml && kubectl apply -f k8s/3-service.yaml`)*

- **Se estiver em uma VPS com K3s (ou Minikube com NodePort):**
```bash
./scripts/deploy-k8s.sh vps
```
*(Ou aplique manualmente: `kubectl apply -f k8s/1-secret.yaml && kubectl apply -f k8s/2-deployment.yaml && kubectl apply -f k8s/3-service-nodeport.yaml`)*

#### 3. Obter o endereço de acesso:
```bash
kubectl get services
```
- **No GKE/AKS (LoadBalancer):** Acesse `http://<EXTERNAL-IP>/login`
- **Na VPS com K3s (NodePort):** Acesse `http://<IP_DA_VPS>:30080/login`

#### 4. Acompanhar os logs e saúde dos Pods:
```bash
kubectl get pods
kubectl logs deployment/biblioteca -f
```

#### 5. Limpeza total dos recursos (FinOps):
```bash
./scripts/cleanup-all.sh
```

---

## 📑 Relatório Técnico e Comparativo de Custos

O relatório técnico completo exigido pelo professor está compilado no arquivo:
- **PDF:** [Trabalho3_DevOps_Biblioteca_Equipe.pdf](Trabalho3_DevOps_Biblioteca_Equipe.pdf)
- **Código-fonte do relatório (Markdown):** [docs/tutorial-trabalho3.md](docs/tutorial-trabalho3.md)

Para recompilar o PDF a qualquer momento:
```bash
./docs/gerar-pdf.sh
```
