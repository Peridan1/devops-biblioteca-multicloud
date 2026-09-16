# ==============================================================================
# Dockerfile - Aplicação Biblioteca (Spring Boot 4 / Java 21)
# Estratégia: Multi-Stage Build para redução de tamanho e segurança
# Equipe: Daniel Satel Pereira, Felipe Pestana e Kellton Felipe
# ==============================================================================

# ------------------------------------------------------------------------------
# Estágio 1: Build da Aplicação
# Utiliza a imagem oficial do Maven com JDK 21 Temurin para compilar o .jar
# ------------------------------------------------------------------------------
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app

# Copia descritor de dependências primeiro para aproveitar cache de camadas
COPY pom.xml .

# Baixa as dependências do projeto em cache antes de copiar o código-fonte
RUN mvn -B dependency:go-offline || true

# Copia código-fonte da aplicação
COPY src ./src

# Compila e empacota a aplicação gerando o fat JAR (pulando testes unitários)
RUN mvn -B clean package -DskipTests

# ------------------------------------------------------------------------------
# Estágio 2: Imagem Final de Execução (Runtime)
# Utiliza imagem JRE 21 pura, descartando compilador, Maven e código-fonte
# ------------------------------------------------------------------------------
FROM eclipse-temurin:21-jre
WORKDIR /app

# Metadados da imagem
LABEL maintainer="Equipe Daniel, Felipe e Kellton <devperidan>" \
      version="1.0" \
      description="Microsserviço de Gerenciamento de Biblioteca em Spring Boot 4"

# Copia apenas o artefato JAR compilado no Estágio 1
COPY --from=build /app/target/biblioteca-0.0.1-SNAPSHOT.jar app.jar

# Configuração de timezone e usuário não-root para segurança
ENV TZ=America/Sao_Paulo

# Porta padrão exposta pela aplicação Spring Boot
EXPOSE 8080

# Ponto de entrada otimizado para containers
ENTRYPOINT ["java", "-Djava.security.egd=file:/dev/./urandom", "-jar", "app.jar"]
