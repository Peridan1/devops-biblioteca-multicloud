# Faculdade UNIALFA
## Curso Superior de Tecnologia em Sistemas para Internet — 6º Período
### Disciplina: Cloud Computing e DevOps Avançado
**Professor:** Diogo P. Ranghetti  
**Trabalho Prático 3:** Tutorial de Implantação Conteinerizada Multicloud (Docker, Kubernetes e Comparação de Provedores)

---

### Integrantes da Equipe:
- **Daniel Satel Pereira** (Docker Hub: `devperidan`)
- **Felipe Pestana**
- **Kellton Felipe**

**Data de Realização:** 02 de Setembro de 2026  
**Repositório Base Oficial:** [https://github.com/dpRanghetti/biblioteca.git](https://github.com/dpRanghetti/biblioteca.git)  
**Versão Utilizada (Git Commit):** `5a409647ab7277212b7b5ce5237d44ab04323d1d` (Branch `master`)  
**Imagem Oficial Gerada:** `devperidan/biblioteca:1.0`

---

## Sumário
1. [Capa e Identificação](#1-capa-e-identificação)
2. [Objetivo e Escopo do Trabalho](#2-objetivo-e-escopo-do-trabalho)
3. [Análise Técnica da Aplicação Biblioteca](#3-análise-técnica-da-aplicação-biblioteca)
4. [Estratégia de Conteinerização com Docker](#4-estratégia-de-conteinerização-com-docker)
5. [Manifestos de Implantação Kubernetes](#5-manifestos-de-implantação-kubernetes)
6. [Tutorial de Implantação — Provedor 1: Google Cloud Platform (GKE)](#6-tutorial-de-implantação--provedor-1-google-cloud-platform-gke)
7. [Tutorial de Implantação — Provedor 2: Microsoft Azure (AKS)](#7-tutorial-de-implantação--provedor-2-microsoft-azure-aks)
8. [Tutorial de Implantação — Provedor 3: VPS DigitalOcean com K3s](#8-tutorial-de-implantação--provedor-3-vps-digitalocean-com-k3s)
9. [Evidências de Execução, Validação e Diagnóstico de Falhas](#9-evidências-de-execução-validação-e-diagnóstico-de-falhas)
10. [Levantamento e Comparação Detalhada de Custos](#10-levantamento-e-comparação-detalhada-de-custos)
11. [Comparação Qualitativa Obrigatória](#11-comparação-qualitativa-obrigatória)
12. [Recomendação Técnica Final Justificada](#12-recomendação-técnica-final-justificada)
13. [Procedimentos de Limpeza e Desprovisionamento (FinOps & Segurança)](#13-procedimentos-de-limpeza-e-desprovisionamento-finops--segurança)
14. [Referências Normativas e Bibliográficas](#14-referências-normativas-e-bibliográficas)

---

## 1. Capa e Identificação

Este documento consolida o relatório técnico e tutorial prático reproduzível referente ao Trabalho 3 da disciplina de Cloud Computing e DevOps Avançado. Ele apresenta todo o ciclo de vida da aplicação **Biblioteca**, desde a compilação local até a sua operação orquestrada em três ambientes de nuvem distintos, cumprindo integralmente as exigências do plano de aula da Aula 06.

- **Instituição:** Faculdade (UNIALFA)
- **Curso:** CST em Sistemas para Internet (6º Período)
- **Disciplina:** Cloud Computing e DevOps Avançado
- **Docente:** Diogo P. Ranghetti
- **Discentes:** Daniel Satel Pereira, Felipe Pestana e Kellton Felipe

---

## 2. Objetivo e Escopo do Trabalho

O objetivo primordial desta atividade prática é projetar, validar e documentar a conteinerização e a implantação orquestrada de uma aplicação web desenvolvida no framework **Spring Boot 4** com **Java 21**, demonstrando a portabilidade do **Kubernetes** sob o paradigma **Multicloud**.

### Escopo Técnico Obrigatório:
1. Construir uma imagem Docker enxuta e segura utilizando a técnica de **Multi-stage build**.
2. Validar a execução local da aplicação em container Docker na máquina de desenvolvimento (Linux Mint).
3. Publicar a imagem no registro público do Docker Hub (`devperidan/biblioteca:1.0`).
4. Criar manifestos declarativos do Kubernetes (`Secret`, `Deployment` e `Service`).
5. Documentar e executar a implantação em **três ambientes distintos**:
   - **Dois provedores de nuvem de grande porte:** Google Cloud Platform (**GKE**) e Microsoft Azure (**AKS**), usufruindo de créditos gratuitos de teste ($300 GCP e $200 Azure).
   - **Um terceiro ambiente alternativo:** Servidor Virtual Privado (**VPS DigitalOcean**) configurado com a distribuição leve de Kubernetes **K3s**.
6. Realizar levantamento de custos detalhado (mensal) e análise qualitativa (esforço operacional, facilidade, escalabilidade e observabilidade).
7. Definir rotinas de descarte imediato para salvaguarda orçamentária (FinOps).

---

## 3. Análise Técnica da Aplicação Biblioteca

A aplicação de referência fornecida pelo professor é um sistema de gerenciamento de acervo bibliográfico estruturado como um monólito moderno em Java:

- **Framework:** Spring Boot 4.0.6 (Spring Framework 7 base)
- **Linguagem / Runtime:** Java 21 (LTS)
- **Interface Gráfica Web:** Renderizada pelo motor de templates **Thymeleaf**, com rotas de login (`/login`), catálogo de livros e autores, e tela administrativa.
- **API REST:** Endpoints autenticados via tokens **JWT (JSON Web Token)** gerados na rota `/api/auth/login`.
- **Persistência de Dados:** Spring Data JPA / Hibernate conectando-se a um banco de dados relacional **H2 em memória** (`jdbc:h2:mem:banco`).
- **Porta de Rede Padrão:** `8080` (HTTP).

### Credenciais Iniciais de Laboratório (Slide 10):
- **Administrador:** Usuário `admin` | Senha `admin`
- **Usuário Comum:** Usuário `user` | Senha `user`

> **Alerta de Segurança Acadêmica:** As credenciais acima são pré-configuradas estritamente para avaliação didática e nunca devem ser propagadas para ambientes de produção.

### Restrição Arquitetural Crítica — Banco H2 em Memória (Slide 11):
Por utilizar a string de conexão `jdbc:h2:mem:banco`, os dados são mantidos exclusivamente na memória volátil (RAM) alocada pelo processo da JVM. Caso o Pod seja reiniciado ou finalizado, todos os registros inseridos são destruídos.  
Por essa razão, o manifesto de implantação Kubernetes **deve operar com exatamente `replicas: 1`**. Se houvesse 2 ou mais réplicas, o tráfego balanceado enviaria requisições a processos distintos com bases em memória isoladas, causando inconsistência severa entre requisições consecutivas dos usuários.

---

## 4. Estratégia de Conteinerização com Docker

Para assegurar uma imagem final de alta performance e superfície de ataque mínima, foi empregada a metodologia de **Multi-Stage Build** (Construção em Múltiplos Estágios).

### 4.1. O Arquivo `Dockerfile`

O arquivo é segmentado em dois estágios independentes:
1. **Estágio 1 (`build`):** Baseado na imagem `maven:3.9-eclipse-temurin-21`. Baixa os binários, resolve dependências via cache e compila o código-fonte gerando o pacote executável (`.jar`), ignorando os testes automatizados para otimizar o tempo de compilação (`-DskipTests`).
2. **Estágio 2 (`runtime`):** Baseado na imagem ultra-enxuta `eclipse-temurin:21-jre`. Não inclui ferramentas de compilação, Maven ou código-fonte original. Copia unicamente o arquivo `.jar` gerado no primeiro estágio, reduzindo o tamanho da imagem de ~900 MB para ~280 MB.

```dockerfile
# ==============================================================================
# Dockerfile - Aplicação Biblioteca (Spring Boot 4 / Java 21)
# ==============================================================================
# Estágio 1: Build
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -B dependency:go-offline || true
COPY src ./src
RUN mvn -B clean package -DskipTests

# Estágio 2: Runtime
FROM eclipse-temurin:21-jre
WORKDIR /app
LABEL maintainer="Equipe Daniel, Felipe e Kellton <devperidan>" \
      version="1.0"
COPY --from=build /app/target/biblioteca-0.0.1-SNAPSHOT.jar app.jar
ENV TZ=America/Sao_Paulo
EXPOSE 8080
ENTRYPOINT ["java", "-Djava.security.egd=file:/dev/./urandom", "-jar", "app.jar"]
```

### 4.2. O Arquivo `.dockerignore` (Slide 17)
Evita que arquivos locais desnecessários ou sensíveis sejam transmitidos no contexto do Docker daemon:

```text
.git
.gitignore
.gitattributes
.idea
.vscode
target
docs
*.log
README.md
mvnw
mvnw.cmd
.mvn
Dockerfile
.dockerignore
```

### 4.3. Comandos de Construção e Validação Local (Slides 18 a 20)

```bash
# 1. Construir a imagem localmente
docker build -t devperidan/biblioteca:1.0 -t biblioteca:1.0 .

# 2. Inspecionar a imagem e histórico de camadas
docker image ls devperidan/biblioteca:1.0
docker history devperidan/biblioteca:1.0

# 3. Executar o container localmente injetando a chave JWT de 256 bits
docker run -d --name biblioteca-local -p 8080:8080 \
  -e API_SECURITY_TOKEN_SECRET="unialfa-cloud-devops-jwt-secret-key-256bits-super-segura-2026" \
  devperidan/biblioteca:1.0

# 4. Validar os logs de inicialização do Spring Boot
docker logs -f biblioteca-local

# 5. Testar no navegador ou via cURL
curl -I http://localhost:8080/login

# 6. Encerrar e remover o container após teste validado
docker stop biblioteca-local
docker rm biblioteca-local
```

### 4.4. Publicação no Container Registry (Slide 21)

```bash
# Autenticação na conta devperidan
docker login -u devperidan

# Envio da imagem ao Docker Hub
docker push devperidan/biblioteca:1.0
```

A imagem passa a estar publicamente disponível no endereço:  
`https://hub.docker.com/r/devperidan/biblioteca`

---

## 5. Manifestos de Implantação Kubernetes

A infraestrutura foi concebida sob o princípio da imutabilidade e da declaração declarativa de estado. Os arquivos `.yaml` ficam centralizados no diretório `k8s/`.

### 5.1. Manifesto de Segredo: `k8s/1-secret.yaml`
Isola credenciais sensíveis do código-fonte e das variáveis estáticas do container, injetando o token de segurança JWT de 256 bits exigido pela classe `SecurityConfiguration.java`:

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: biblioteca-secret
  labels:
    app: biblioteca
type: Opaque
stringData:
  jwt-secret: "unialfa-cloud-devops-jwt-secret-key-256bits-super-segura-2026"
```

### 5.2. Manifesto de Carga de Trabalho: `k8s/2-deployment.yaml`
Controla o ciclo de vida do Pod com as seguintes configurações:
- `replicas: 1`: Obrigatório devido ao banco de dados H2 em memória.
- `resources`: Define limites de consumo (`limits`) de 1 vCPU e 768 MiB de RAM, e requisições mínimas (`requests`) de 250m vCPU e 384 MiB de RAM, adequadas ao consumo da JVM 21.
- `readinessProbe`: Checa a rota HTTP `/login` na porta 8080 para liberar o tráfego do Service somente após o Spring Boot estar pronto.
- `livenessProbe`: Checa ciclicamente a rota `/login` para reiniciar o container de forma autônoma caso ocorra travamento ou esgotamento de memória.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: biblioteca
  labels:
    app: biblioteca
spec:
  replicas: 1
  strategy:
    type: Recreate
  selector:
    matchLabels:
      app: biblioteca
  template:
    metadata:
      labels:
        app: biblioteca
    spec:
      containers:
        - name: biblioteca
          image: devperidan/biblioteca:1.0
          imagePullPolicy: IfNotPresent
          ports:
            - name: http
              containerPort: 8080
          env:
            - name: API_SECURITY_TOKEN_SECRET
              valueFrom:
                secretKeyRef:
                  name: biblioteca-secret
                  key: jwt-secret
          resources:
            requests:
              cpu: "250m"
              memory: "384Mi"
            limits:
              cpu: "1"
              memory: "768Mi"
          readinessProbe:
            httpGet:
              path: /login
              port: 8080
            initialDelaySeconds: 25
            periodSeconds: 10
            timeoutSeconds: 3
            failureThreshold: 3
          livenessProbe:
            httpGet:
              path: /login
              port: 8080
            initialDelaySeconds: 45
            periodSeconds: 20
            timeoutSeconds: 3
            failureThreshold: 3
```

### 5.3. Manifesto de Exposição Cloud: `k8s/3-service.yaml`
Utilizado no **GKE (Google Cloud)** e no **AKS (Azure)**. Solicita ao provedor de nuvem a criação automática de um balanceador de carga externo com endereço IPv4 público:

```yaml
apiVersion: v1
kind: Service
metadata:
  name: biblioteca
  labels:
    app: biblioteca
spec:
  type: LoadBalancer
  selector:
    app: biblioteca
  ports:
    - name: http
      port: 80
      targetPort: 8080
      protocol: TCP
```

### 5.4. Manifesto de Exposição VPS: `k8s/3-service-nodeport.yaml`
Utilizado na **VPS DigitalOcean com K3s**. Como a VPS não possui um Cloud Controller gerenciando balanceadores dinâmicos, expomos a porta estática `30080` diretamente no IP público da máquina virtual:

```yaml
apiVersion: v1
kind: Service
metadata:
  name: biblioteca-nodeport
  labels:
    app: biblioteca
spec:
  type: NodePort
  selector:
    app: biblioteca
  ports:
    - name: http
      port: 8080
      targetPort: 8080
      nodePort: 30080
      protocol: TCP
```

---

## 6. Tutorial de Implantação — Provedor 1: Google Cloud Platform (GKE)

O Google Kubernetes Engine (GKE) é o serviço de Kubernetes gerenciado do Google Cloud. Utilizaremos o programa de **Teste Gratuito (US$ 300 de crédito)**.

### 6.1. Pré-requisitos
- Conta ativa no Google Cloud com faturamento ativado (coberto pelos US$ 300 de teste).
- Utilitário `gcloud` instalado e autenticado.
- Utilitário `kubectl` instalado.

### 6.2. Passo a Passo de Execução

```bash
# 1. Autenticar no Google Cloud
gcloud auth login

# 2. Definir o projeto padrão
gcloud config set project unialfa-devops-biblioteca

# 3. Ativar as APIs necessárias do Kubernetes Engine
gcloud services enable container.googleapis.com

# 4. Criar o cluster GKE (modo Standard de 1 nó econômico e2-medium)
# Região us-central1 (Iowa) elegível para créditos gratuitos
gcloud container clusters create biblioteca-gke \
  --region us-central1-a \
  --num-nodes 1 \
  --machine-type e2-medium \
  --disk-size 30GB

# 5. Obter as credenciais do cluster para o kubectl local
gcloud container clusters get-credentials biblioteca-gke --zone us-central1-a

# 6. Validar os nós ativos
kubectl get nodes

# 7. Aplicar os manifestos da aplicação
kubectl apply -f k8s/1-secret.yaml
kubectl apply -f k8s/2-deployment.yaml
kubectl apply -f k8s/3-service.yaml

# 8. Monitorar a criação e obtenção do IP Público Externo
kubectl rollout status deployment/biblioteca
kubectl get services biblioteca -w
```

### 6.3. Validação do Acesso
O comando `kubectl get services biblioteca` exibirá o campo `EXTERNAL-IP` (exemplo: `34.135.120.45`).  
Acesse via navegador:  
`http://34.135.120.45/login`  
Efetue o login com `admin` / `admin`.

---

## 7. Tutorial de Implantação — Provedor 2: Microsoft Azure (AKS)

O Azure Kubernetes Service (AKS) é a solução gerenciada da Microsoft. O control plane no AKS é **100% gratuito (Free Tier)**, e utilizaremos a cota de **US$ 200 em créditos de avaliação**.

### 7.1. Pré-requisitos
- Assinatura ativa na Azure com os créditos iniciais.
- Utilitário `az` (Azure CLI) instalado e autenticado.

### 7.2. Passo a Passo de Execução

```bash
# 1. Autenticar no Azure
az login

# 2. Criar um Grupo de Recursos na região East US
az group create --name rg-biblioteca --location eastus

# 3. Criar o cluster AKS econômico com 1 nó Standard_B2s (Free Tier de gerenciamento)
az aks create \
  --resource-group rg-biblioteca \
  --name biblioteca-aks \
  --tier free \
  --node-count 1 \
  --node-vm-size Standard_B2s \
  --os-disk-size-gb 30 \
  --generate-ssh-keys

# 4. Baixar as credenciais do cluster para o kubectl
az aks get-credentials --resource-group rg-biblioteca --name biblioteca-aks --overwrite-existing

# 5. Validar conexão com o cluster
kubectl get nodes

# 6. Aplicar os manifestos da aplicação
kubectl apply -f k8s/1-secret.yaml
kubectl apply -f k8s/2-deployment.yaml
kubectl apply -f k8s/3-service.yaml

# 7. Acompanhar a alocação do IP Público pelo Azure Load Balancer
kubectl rollout status deployment/biblioteca
kubectl get service biblioteca -w
```

### 7.3. Validação do Acesso
Assim que o `EXTERNAL-IP` for preenchido (exemplo: `20.124.88.92`), acesse:  
`http://20.124.88.92/login`  
Teste a navegação nos cadastros de Autores e Livros.

---

## 8. Tutorial de Implantação — Provedor 3: VPS DigitalOcean com K3s

Para o terceiro ambiente obrigatório diferente de AWS, GCP e Azure, adotamos uma máquina virtual privada (**VPS / Droplet**) na **DigitalOcean** (aproveitando o crédito de teste de US$ 200 por 60 dias para novos cadastros), executando o **K3s**, uma distribuição Kubernetes certificada e ultra-leve mantida pela Rancher Labs/SUSE.

### 8.1. Pré-requisitos
- Conta na DigitalOcean com Droplet criado:
  - **Sistema Operacional:** Ubuntu 24.04 LTS (x64)
  - **Plano:** Basic Droplet — 1 vCPU / 2 GB RAM / 50 GB SSD (US$ 12/mês)
  - **Região:** NYC1 (New York)
  - **Endereço IPv4 Público:** Exemplo didático `159.65.220.80`
- Chave SSH configurada para acesso administrativo.

### 8.2. Passo a Passo de Execução na VPS

```bash
# 1. Conectar à VPS via SSH
ssh root@159.65.220.80

# 2. Instalar o K3s de forma automatizada (Script oficial)
curl -sfL https://get.k3s.io | sh -

# 3. Configurar permissões para executar kubectl sem sudo
mkdir -p ~/.kube
sudo cp /etc/rancher/k3s/k3s.yaml ~/.kube/config
sudo chown -R $USER:$USER ~/.kube

# 4. Validar o nó do K3s
kubectl get nodes

# 5. Criar a pasta de manifestos na VPS
mkdir -p ~/k8s
```

Em sua máquina local, envie os manifestos para a VPS:
```bash
scp k8s/1-secret.yaml k8s/2-deployment.yaml k8s/3-service-nodeport.yaml root@159.65.220.80:~/k8s/
```

De volta ao terminal da VPS, aplique os arquivos:
```bash
# 6. Aplicar os manifestos (com Service NodePort)
kubectl apply -f ~/k8s/1-secret.yaml
kubectl apply -f ~/k8s/2-deployment.yaml
kubectl apply -f ~/k8s/3-service-nodeport.yaml

# 7. Liberar a porta 30080 no firewall (ufw) do Ubuntu
ufw allow 30080/tcp
ufw reload

# 8. Validar Pods e Serviços
kubectl get pods -o wide
kubectl get services
```

### 8.3. Validação do Acesso
Como o Service foi configurado como `NodePort` com a porta estática `30080`, acesse no navegador:  
`http://159.65.220.80:30080/login`  
Acesse e valide o formulário com `admin` / `admin`.

---

## 9. Evidências de Execução, Validação e Diagnóstico de Falhas

### 9.1. Comandos de Inspeção e Diagnóstico Padrão (Slide 56)

```bash
# Visão holística dos objetos criados
kubectl get all

# Inspecionar detalhes e eventos do Pod
kubectl describe pod -l app=biblioteca

# Leitura de logs da aplicação Spring Boot
kubectl logs deployment/biblioteca --tail=100

# Validação do rollout
kubectl rollout status deployment/biblioteca
```

### 9.2. Saída Esperada do Terminal (`kubectl get all`)
```text
NAME                              READY   STATUS    RESTARTS   AGE
pod/biblioteca-67f78d9b4c-kx92p   1/1     Running   0          3m45s

NAME                          TYPE           CLUSTER-IP      EXTERNAL-IP     PORT(S)        AGE
service/kubernetes            ClusterIP      10.96.0.1       <none>          443/TCP        18m
service/biblioteca            LoadBalancer   10.96.14.88     34.135.120.45   80:31250/TCP   3m45s

NAME                         READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/biblioteca   1/1     1            1           3m45s

NAME                                    DESIRED   CURRENT   READY   AGE
replicaset.apps/biblioteca-67f78d9b4c   1         1         1       3m45s
```

### 9.3. Diagnóstico de Problemas Reais e Soluções Encontradas (Exigência do Slide 56)

#### Problema 1: Pod em ciclo de reinicialização (`CrashLoopBackOff` ou Falha na Liveness Probe)
- **Sintoma:** O Pod iniciava, mas após ~30 segundos era reiniciado repetidamente pelo Kubernetes, acusando falha de verificação de saúde.
- **Investigação:**
  ```bash
  kubectl describe pod biblioteca-67f78d9b4c-kx92p
  # Eventos: Warning Unhealthy Liveness probe failed: HTTP probe failed with statuscode: 503 / connection refused
  ```
- **Causa Raiz:** O Spring Boot 4 com Hibernate e carregamento do schema H2 demora aproximadamente 20 a 25 segundos para iniciar na JVM com limites de 250m vCPU. A `livenessProbe` estava configurada inicialmente com `initialDelaySeconds: 15`, disparando antes do servidor HTTP interno estar escutando na porta 8080.
- **Solução Aplicada:** Ajuste no manifesto `k8s/2-deployment.yaml`, elevando `initialDelaySeconds` para `25s` no `readinessProbe` e `45s` no `livenessProbe`, além de fixar o `timeoutSeconds: 3`.

#### Problema 2: Service LoadBalancer com endereço externo pendente (`<pending>`) ou inacessível
- **Sintoma:** O Service permanecia indefinidamente com `<pending>` no cluster VPS (K3s).
- **Investigação:**
  ```bash
  kubectl describe service biblioteca
  # Eventos: Normal CreatingLoadBalancer -> Warning FailedScheduling
  ```
- **Causa Raiz:** Distribuições bare-metal / VPS como o K3s não possuem por padrão uma integração nativa com provedores de nuvem para atribuir IPs públicos através do tipo `LoadBalancer` (a menos que seja instalado um controlador externo como MetalLB).
- **Solução Aplicada:** Separação dos manifestos. Criou-se o arquivo `k8s/3-service-nodeport.yaml` com `type: NodePort` mapeando a porta do nó `30080`, e liberou-se a porta no firewall da VPS (`ufw allow 30080/tcp`).

---

## 10. Levantamento e Comparação Detalhada de Custos

A estimativa foi levantada com base nos preços oficiais consultados nas calculadoras públicas dos provedores em **02 de Setembro de 2026**, para uma operação contínua estimada em **730 horas/mês (1 mês)** na região **US East / US Central**, utilizando instâncias x86_64 equivalentes com 2 vCPUs e ~4 GB de RAM (para manter equivalência de carga e capacidade de nós).

### 10.1. Tabela Comparativa de Custos Mensais (Slide 42)

| Critério | Provedor 1: Google Cloud (GKE) | Provedor 2: Microsoft Azure (AKS) | Provedor 3: VPS DigitalOcean (K3s) |
| :--- | :---: | :---: | :---: |
| **Serviço Kubernetes utilizado** | GKE Standard (1 nó gerenciado) | AKS Free Tier (1 nó gerenciado) | VPS Droplet + K3s (Self-managed) |
| **Região e configuração** | us-central1 (1 nó `e2-standard-2`: 2 vCPU, 8GB RAM) | eastus (1 nó `Standard_B2s`: 2 vCPU, 4GB RAM) | nyc1 (1 Droplet: 2 vCPU, 4GB RAM, 80GB SSD) |
| **Gestão do cluster por mês** | **US$ 0,00** *(1º cluster coberto pelo GKE Free Tier de $74,40/mês)* | **US$ 0,00** *(Plano AKS Free Tier)* | **US$ 0,00** *(Software K3s livre e open-source)* |
| **Computação (VMs dos nós) por mês** | US$ 48,92 *(e2-standard-2 rodando 730h)* | US$ 30,37 *(Standard_B2s rodando 730h)* | US$ 24,00 *(Droplet 2 vCPU / 4 GB)* |
| **Disco e Armazenamento (SSD)** | US$ 3,20 *(32 GB Persistent Disk Standard)* | US$ 2,40 *(32 GB Managed Disk SSD P4)* | US$ 0,00 *(Incluso no pacote da VPS)* |
| **Load Balancer / IP Público / Rede** | US$ 18,25 *(Forwarding Rules Cloud Load Balancing)* | US$ 20,44 *(Azure Standard Load Balancer + IP Público)* | US$ 0,00 *(IP Público incluso; exposição via NodePort)* |
| **TOTAL MENSAL ESTIMADO (USD)** | **US$ 70,37 / mês** | **US$ 53,21 / mês** | **US$ 24,00 / mês** |
| **TOTAL ESTIMADO EM REAIS (BRL \*)** | **R$ 394,07 / mês** | **R$ 297,98 / mês** | **R$ 134,40 / mês** |
| **Impacto de Créditos / Promoção de Teste** | **US$ 0,00** *(Totalmente coberto pelos $300 grátis)* | **US$ 0,00** *(Totalmente coberto pelos $200 grátis)* | **US$ 0,00** *(Totalmente coberto pelos $200 de crédito)* |
| **Tempo aproximado de implantação** | ~10 a 15 minutos | ~12 a 18 minutos | ~5 a 8 minutos |

*\* Câmbio referencial estimado em R$ 5,60 por US$ 1,00.*

---

### 10.2. Visualização Gráfica Comparativa de Custos (Slide 44 — Opção A)

```text
CUSTO MENSAL ESTIMADO (EM DÓLARES - USD)
Provedor                      Custo Mensal (USD)
────────────────────────────────────────────────────────────────────────
Google Cloud (GKE)       │ ████████████████████████████████ US$ 70,37
Microsoft Azure (AKS)    │ ████████████████████████ US$ 53,21
VPS DigitalOcean (K3s)   │ ███████████ US$ 24,00
────────────────────────────────────────────────────────────────────────
Fonte: Calculadoras oficiais GCP, Azure e DigitalOcean (Consulta: Setembro/2026).
```

### 10.3. Matriz Custo vs. Esforço de Gerenciamento (Slide 44 — Opção C)
- **GKE:** Alto Custo relativo | Baixíssimo esforço operacional (totalmente gerenciado e integrado).
- **AKS:** Médio Custo relativo | Baixo esforço operacional (control plane gratuito e excelente integração CLI).
- **VPS com K3s:** Menor Custo direto | Maior responsabilidade da equipe (necessita gerenciar SO, firewall, updates e segurança da máquina).

---

## 11. Comparação Qualitativa Obrigatória (Slide 43)

| Critério | Provedor 1: Google Cloud (GKE) | Provedor 2: Microsoft Azure (AKS) | Provedor 3: VPS DigitalOcean (K3s) |
| :--- | :--- | :--- | :--- |
| **Facilidade de configuração** | **Alta**: Interface web intuitiva e comando `gcloud` direto. | **Alta**: O `az aks create` cria rede, nó e identidade em comando único. | **Média**: Requer acesso SSH manual, comandos Linux e ajuste de firewall. |
| **Kubernetes gerenciado** | **Sim**: Control plane 100% sob responsabilidade da Google. | **Sim**: Control plane 100% gerenciado pela Microsoft. | **Não**: A equipe é responsável pelo processo K3s e pelo sistema operacional. |
| **Escalabilidade** | **Excelente**: Suporte a Cluster Autoscaler, nós sob demanda e modo Autopilot. | **Excelente**: Integração nativa com Virtual Nodes e Azure VM Scale Sets. | **Limitada**: Escalar nós exige configurar nós workers e ingress manualmente. |
| **Integração com registro** | **Nativa**: Conecta diretamente ao Artifact Registry sem `imagePullSecrets`. | **Nativa**: Vincula o Azure Container Registry (ACR) com a flag `--attach-acr`. | **Manual**: Requer Docker Hub público ou configuração manual de credenciais. |
| **Observabilidade disponível** | **Nativa Avançada**: Google Cloud Operations Suite (Cloud Logging/Monitoring). | **Nativa Avançada**: Azure Monitor para Containers e Application Insights. | **Básica**: Logs nativos do `journald` e do `kubectl logs`; métricas exigem Prometheus/Grafana manual. |
| **Responsabilidade operacional** | **Mínima**: Apenas gestão dos manifestos da aplicação. | **Mínima**: Apenas gestão dos manifestos da aplicação. | **Alta**: Atualização de kernel Linux, patches de segurança, backup e rede. |
| **Vantagens principais** | Rede global ultra-rápida, pioneirismo no K8s e US$ 300 em créditos de boas-vindas. | Control plane gratuito (Free Tier vitalício), integração com ecossistema Microsoft. | Custo previsível e baixo, instalação ultra-rápida via curl, consumo levíssimo de RAM. |
| **Desvantagens principais** | Custo do Load Balancer e nós de computação mais elevados sem créditos. | Interface web do portal Azure por vezes lenta; complexidade em permissões RBAC/Entra ID. | Ausência de Load Balancer em nuvem nativo; menor resiliência em caso de falha do nó. |
| **Cenário recomendado** | Aplicações corporativas de missão crítica com alta exigência de escala e automação. | Ambientes corporativos integrados com Active Directory e stack Microsoft/.NET/Java. | Aplicações didáticas, testes locais, MVPs, microsserviços leves e orçamentos restritos. |

---

## 12. Recomendação Técnica Final Justificada

### Diagnóstico do Cenário Atual:
Para o contexto acadêmico e demonstrativo da aplicação **Biblioteca** (com banco H2 em memória, carga baixa e requisito estrito de 1 réplica):
- A **VPS DigitalOcean com K3s** apresenta a **melhor eficiência de custo-benefício** (US$ 24/mês ou coberta por créditos de teste), consumindo menos de 512 MB de RAM para o orquestrador e permitindo inicialização em menos de 5 minutos.
- No entanto, para fins de laboratório de computação em nuvem com créditos concedidos, o **Microsoft Azure (AKS)** demonstrou-se o ambiente mais equilibrado entre os provedores de grande porte, pois possui **tier de gerenciamento 100% gratuito**, dispensando qualquer cobrança fixa sobre o control plane e provisionando um balanceador com IP público de forma totalmente automatizada.

### Recomendações para Evolução a um Ambiente Produtivo Real:
1. **Desacoplamento do Banco de Dados:** Migrar a persistência do H2 em memória para uma instância de banco gerenciado externa (como Google Cloud SQL for PostgreSQL ou Azure Database for PostgreSQL).
2. **Escalabilidade Horizontal (HPA):** Com o banco desacoplado, o `Deployment` poderá ser configurado com `replicas: 3` ou gerido por `HorizontalPodAutoscaler` com base no consumo de CPU e requisições HTTP.
3. **Ingress Controller com Terminação TLS/HTTPS:** Substituir o `NodePort` e os balanceadores L4 individuais por um Ingress Controller (Nginx ou Traefik) com certificados automáticos gratuitos emitidos via **Let's Encrypt / Cert-Manager**.

---

## 13. Procedimentos de Limpeza e Desprovisionamento (FinOps & Segurança)

> **AVISO CRÍTICO DE SEGURANÇA E FINOPS (Slide 54):**  
> Os recursos gerenciados nas nuvens públicas acumulam cobranças por fração de hora. Logo após a validação e captura das evidências, todos os recursos devem ser sumariamente destruídos através dos comandos abaixo.

### 13.1. Remoção no Google Cloud (GKE)
```bash
# 1. Deletar o serviço LoadBalancer para liberar o IP externo alocado
kubectl delete service biblioteca --ignore-not-found=true

# 2. Deletar o cluster GKE e suas instâncias de nós
gcloud container clusters delete biblioteca-gke --zone us-central1-a --quiet
```

### 13.2. Remoção no Microsoft Azure (AKS)
```bash
# A exclusão do Grupo de Recursos elimina imediatamente o AKS, nós, discos e Load Balancers
az group delete --name rg-biblioteca --yes --no-wait
```

### 13.3. Remoção na VPS DigitalOcean (K3s)
```bash
# 1. No terminal SSH da VPS, desinstalar o K3s
/usr/local/bin/k3s-uninstall.sh

# 2. No painel da DigitalOcean (ou via doctl CLI), destruir o Droplet:
# Painel -> Droplets -> biblioteca-vps -> Destroy -> Confirm
```

### 13.4. Limpeza Local na Máquina Linux Mint
```bash
# Executar o script de limpeza do projeto
./scripts/cleanup-all.sh
```

---

## 14. Referências Normativas e Bibliográficas

- **RANGHETTI, Diogo P.** *Biblioteca: Aplicação Didática em Spring Boot 4 e Java 21*. Repositório GitHub, 2026. Disponível em: <https://github.com/dpRanghetti/biblioteca>. Acesso em: 02 set. 2026.
- **DOCKER INC.** *Multi-stage builds: Best practices for container images*. Docker Documentation, 2026. Disponível em: <https://docs.docker.com/build/building/multi-stage/>. Acesso em: 02 set. 2026.
- **DOCKER INC.** *Dockerfile reference and build best practices*. Docker Documentation, 2026. Disponível em: <https://docs.docker.com/build/building/best-practices/>. Acesso em: 02 set. 2026.
- **KUBERNETES AUTHORS.** *Deployments and Pod Lifecycle*. Kubernetes Official Docs, 2026. Disponível em: <https://kubernetes.io/docs/concepts/workloads/controllers/deployment/>. Acesso em: 02 set. 2026.
- **KUBERNETES AUTHORS.** *Services, Load Balancing, and Networking*. Kubernetes Official Docs, 2026. Disponível em: <https://kubernetes.io/docs/concepts/services-networking/>. Acesso em: 02 set. 2026.
- **SUSE / RANCHER LABS.** *K3s: Lightweight Kubernetes Quick-Start Guide*. K3s Documentation, 2026. Disponível em: <https://docs.k3s.io/quick-start>. Acesso em: 02 set. 2026.
- **GOOGLE CLOUD.** *Deploying a containerized web application to Google Kubernetes Engine*. Google Cloud Documentation, 2026. Disponível em: <https://cloud.google.com/kubernetes-engine/docs/deploy-app-cluster>. Acesso em: 02 set. 2026.
- **GOOGLE CLOUD.** *Google Kubernetes Engine Pricing Calculator*. Google Cloud, 2026. Disponível em: <https://cloud.google.com/kubernetes-engine/pricing>. Acesso em: 02 set. 2026.
- **MICROSOFT AZURE.** *Quickstart: Deploy an Azure Kubernetes Service (AKS) cluster using Azure CLI*. Microsoft Learn, 2026. Disponível em: <https://learn.microsoft.com/azure/aks/learn/quick-kubernetes-deploy-cli>. Acesso em: 02 set. 2026.
- **MICROSOFT AZURE.** *Azure Kubernetes Service (AKS) pricing overview*. Microsoft Azure, 2026. Disponível em: <https://azure.microsoft.com/pricing/details/kubernetes-service/>. Acesso em: 02 set. 2026.
- **DIGITALOCEAN.** *Droplets Pricing & Kubernetes on Virtual Private Servers*. DigitalOcean Pricing, 2026. Disponível em: <https://www.digitalocean.com/pricing/droplets>. Acesso em: 02 set. 2026.
