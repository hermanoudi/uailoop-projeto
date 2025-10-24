# 🔐 GUIA DE SEGURANÇA - UAILOOP

> Guia completo de boas práticas de segurança para o projeto UaiLoop
> Foco: Proteção de credenciais, variáveis de ambiente, secrets management
> Data: Outubro 2025

---

## 📑 ÍNDICE

1. [Variáveis de Ambiente](#variaveis-ambiente)
2. [Geração de Senhas Seguras](#senhas-seguras)
3. [Git & Controle de Versão](#git-seguranca)
4. [Docker & Containers](#docker-seguranca)
5. [Secrets Management](#secrets-management)
6. [Produção & Deploy](#producao-deploy)
7. [Checklist de Segurança](#checklist)

---

## 🔒 VARIÁVEIS DE AMBIENTE {#variaveis-ambiente}

### ❌ NUNCA FAZER

```python
# ❌ ERRADO - Credenciais hardcoded no código
DATABASE_URL = "postgresql://admin:senha123@localhost/db"
SECRET_KEY = "my-secret-key-123"
PAGARME_API_KEY = "pk_test_abc123xyz"

# ❌ ERRADO - Credenciais em arquivo commitado
# config.py (commitado no Git)
REDIS_PASSWORD = "redis123"
```

### ✅ SEMPRE FAZER

```python
# ✅ CORRETO - Usar variáveis de ambiente
import os
from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    DATABASE_URL: str
    SECRET_KEY: str
    PAGARME_API_KEY: str

    class Config:
        env_file = ".env"  # Arquivo .env NÃO commitado

settings = Settings()
```

### Estrutura de Arquivos

```
projeto/
├── .env                    # ❌ NÃO COMMITAR (em .gitignore)
├── .env.example            # ✅ COMMITAR (template sem valores reais)
├── .env.development        # ❌ NÃO COMMITAR
├── .env.staging            # ❌ NÃO COMMITAR
├── .env.production         # ❌ NÃO COMMITAR
└── .gitignore              # ✅ Configurado corretamente
```

### .gitignore Completo

```bash
# .gitignore
# ============================================================================
# Environment Variables - CRÍTICO!
# ============================================================================
.env
.env.local
.env.*.local
.env.development
.env.staging
.env.production

# ============================================================================
# Secrets & Keys
# ============================================================================
*.key
*.pem
*.p12
*.pfx
secrets/
credentials/
service-account.json
.secrets/

# ============================================================================
# Database
# ============================================================================
*.db
*.sqlite
*.sqlite3
dump.sql
backup/

# ============================================================================
# Python
# ============================================================================
__pycache__/
*.py[cod]
*$py.class
.Python
venv/
env/
ENV/
.venv

# ============================================================================
# IDE
# ============================================================================
.vscode/
.idea/
*.swp
*.swo
*~

# ============================================================================
# OS
# ============================================================================
.DS_Store
Thumbs.db

# ============================================================================
# Logs
# ============================================================================
*.log
logs/

# ============================================================================
# Docker
# ============================================================================
docker-compose.override.yml
```

---

## 🔑 GERAÇÃO DE SENHAS SEGURAS {#senhas-seguras}

### Script de Geração (Completo)

```python
# scripts/generate_secrets.py
import secrets
import string
import sys

def generate_password(length=32, include_special=True):
    """
    Gera senha segura aleatória.

    Args:
        length: Comprimento da senha (padrão 32)
        include_special: Incluir caracteres especiais

    Returns:
        Senha segura
    """
    alphabet = string.ascii_letters + string.digits
    if include_special:
        # Caracteres especiais seguros (evita alguns que causam problemas em URLs)
        alphabet += "!@#$%^&*()-_=+[]{}|;:,.<>?"

    # Garante que tem pelo menos 1 de cada tipo
    if include_special:
        password = [
            secrets.choice(string.ascii_lowercase),
            secrets.choice(string.ascii_uppercase),
            secrets.choice(string.digits),
            secrets.choice("!@#$%^&*()-_=+")
        ]
        # Preenche o resto
        password += [secrets.choice(alphabet) for _ in range(length - 4)]
    else:
        password = [secrets.choice(alphabet) for _ in range(length)]

    # Embaralha
    secrets.SystemRandom().shuffle(password)
    return ''.join(password)

def generate_token(length=32):
    """
    Gera token URL-safe (base64).
    Ideal para SECRET_KEY, JWT_SECRET_KEY, etc.
    """
    return secrets.token_urlsafe(length)

def generate_uuid():
    """Gera UUID v4"""
    import uuid
    return str(uuid.uuid4())

def main():
    print("=" * 70)
    print("UAILOOP - Gerador de Senhas Seguras")
    print("=" * 70)
    print()

    print("⚠️  IMPORTANTE:")
    print("1. Gere senhas DIFERENTES para cada ambiente (dev, staging, prod)")
    print("2. NUNCA compartilhe ou commite essas senhas")
    print("3. Armazene em local seguro (1Password, LastPass, etc)")
    print("4. Copie para seu arquivo .env")
    print()
    print("=" * 70)
    print()

    # Security - Tokens URL-safe
    print("# ============================================================================")
    print("# SECURITY - [COPIAR PARA .env]")
    print("# ============================================================================")
    print(f"SECRET_KEY={generate_token(32)}")
    print(f"JWT_SECRET_KEY={generate_token(32)}")
    print()

    # Database
    print("# ============================================================================")
    print("# DATABASE")
    print("# ============================================================================")
    print(f"POSTGRES_PASSWORD={generate_password(32, include_special=False)}")
    print()

    # Redis
    print("# ============================================================================")
    print("# REDIS")
    print("# ============================================================================")
    print(f"REDIS_PASSWORD={generate_password(32, include_special=False)}")
    print()

    # RabbitMQ
    print("# ============================================================================")
    print("# RABBITMQ")
    print("# ============================================================================")
    print(f"RABBITMQ_PASSWORD={generate_password(32, include_special=False)}")
    print()

    # Webhooks
    print("# ============================================================================")
    print("# WEBHOOKS")
    print("# ============================================================================")
    print(f"PAGARME_WEBHOOK_SECRET={generate_token(32)}")
    print()

    print("=" * 70)
    print("✅ Senhas geradas com sucesso!")
    print("=" * 70)

if __name__ == "__main__":
    main()
```

### Como Usar

```bash
# Método 1: Executar script
python scripts/generate_secrets.py

# Método 2: Comando rápido (Linux/Mac)
python -c "import secrets; print(secrets.token_urlsafe(32))"

# Método 3: OpenSSL (se disponível)
openssl rand -base64 32

# Método 4: UV (se instalado)
uv run scripts/generate_secrets.py
```

### Requisitos de Senhas

| Tipo | Comprimento Mín | Complexidade |
|------|-----------------|--------------|
| SECRET_KEY | 32 caracteres | URL-safe (base64) |
| JWT_SECRET_KEY | 32 caracteres | URL-safe, DIFERENTE de SECRET_KEY |
| Database passwords | 16 caracteres | Letras + números |
| API keys | Fornecido pelo provedor | N/A |
| Webhook secrets | 24 caracteres | URL-safe |

---

## 🔐 GIT & CONTROLE DE VERSÃO {#git-seguranca}

### Verificar Antes de Commitar

```bash
# Pre-commit hook para detectar secrets
# .git/hooks/pre-commit

#!/bin/bash

# Lista de padrões que NÃO devem estar no código
patterns=(
    "password\s*=\s*['\"][^'\"]+['\"]"
    "api_key\s*=\s*['\"][^'\"]+['\"]"
    "secret\s*=\s*['\"][^'\"]+['\"]"
    "token\s*=\s*['\"][^'\"]+['\"]"
    "DATABASE_URL.*://.*:.*@"
)

for pattern in "${patterns[@]}"; do
    if git diff --cached | grep -iE "$pattern"; then
        echo "❌ ERRO: Possível credencial encontrada!"
        echo "Padrão detectado: $pattern"
        echo ""
        echo "Remova a credencial e use variáveis de ambiente."
        exit 1
    fi
done

echo "✅ Verificação de segurança OK"
```

### Instalar Pre-commit Hooks

```bash
# Instalar pre-commit
pip install pre-commit

# Criar .pre-commit-config.yaml
cat > .pre-commit-config.yaml << 'EOF'
repos:
  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v4.5.0
    hooks:
      - id: check-added-large-files
      - id: check-yaml
      - id: end-of-file-fixer
      - id: trailing-whitespace
      - id: detect-private-key

  - repo: https://github.com/Yelp/detect-secrets
    rev: v1.4.0
    hooks:
      - id: detect-secrets
        args: ['--baseline', '.secrets.baseline']
        exclude: package.lock.json
EOF

# Instalar hooks
pre-commit install

# Criar baseline (primeira vez)
detect-secrets scan > .secrets.baseline

# Testar
pre-commit run --all-files
```

### Se Você Commitou uma Senha por Acidente

```bash
# ⚠️ ATENÇÃO: Se você commitou uma senha, ela está no histórico do Git!

# Opção 1: Remover arquivo do histórico (perigoso!)
git filter-branch --force --index-filter \
  "git rm --cached --ignore-unmatch .env" \
  --prune-empty --tag-name-filter cat -- --all

# Opção 2: BFG Repo-Cleaner (mais seguro)
# Download: https://rtyley.github.io/bfg-repo-cleaner/
java -jar bfg.jar --delete-files .env
git reflog expire --expire=now --all
git gc --prune=now --aggressive

# IMPORTANTE: Depois de limpar o histórico
# 1. Force push (se já publicou)
git push origin --force --all

# 2. TROQUE TODAS AS SENHAS que foram expostas!
# 3. Revogue todas as API keys que foram expostas!

# 4. Notifique o time
echo "⚠️  Credenciais foram expostas e trocadas"
```

---

## 🐳 DOCKER & CONTAINERS {#docker-seguranca}

### Docker Compose Seguro

```yaml
# docker-compose.yml
version: '3.8'

services:
  app:
    build: .
    env_file:
      - .env  # Arquivo NÃO commitado
    environment:
      # Usar variáveis, NUNCA valores hardcoded
      - DATABASE_URL=postgresql://${POSTGRES_USER}:${POSTGRES_PASSWORD}@db:5432/${POSTGRES_DB}
    secrets:
      - db_password
      - jwt_secret
    # Não expor portas desnecessariamente
    # ports:
    #   - "5432:5432"  # ❌ Expõe database para internet

  db:
    image: postgis/postgis:16-3.4
    env_file:
      - .env
    environment:
      - POSTGRES_PASSWORD_FILE=/run/secrets/db_password
    secrets:
      - db_password
    volumes:
      - postgres_data:/var/lib/postgresql/data
    # Apenas app deve acessar o DB
    networks:
      - internal

secrets:
  db_password:
    file: ./secrets/db_password.txt
  jwt_secret:
    file: ./secrets/jwt_secret.txt

networks:
  internal:
    driver: bridge
    internal: true  # Não tem acesso à internet
```

### Docker Secrets (Produção)

```bash
# Criar secrets (Docker Swarm ou Kubernetes)
echo "senha-super-segura" | docker secret create db_password -
echo "jwt-token-secreto" | docker secret create jwt_secret -

# Usar no container
docker service create \
  --name uailoop-api \
  --secret db_password \
  --secret jwt_secret \
  uailoop/api:latest
```

### Dockerfile Seguro

```dockerfile
# Dockerfile
FROM python:3.12-slim

# Não incluir secrets na imagem
# ❌ ERRADO:
# COPY .env /app/.env

# ✅ CORRETO: Secrets via environment ou Docker secrets
# Copiar apenas código
COPY app/ /app/app/
COPY pyproject.toml /app/

# Não rodar como root
RUN useradd -m -u 1000 appuser
USER appuser

# Variáveis de ambiente sem valores sensíveis
ENV PYTHONUNBUFFERED=1
ENV APP_ENV=production

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
```

---

## 🔐 SECRETS MANAGEMENT {#secrets-management}

### Opções de Secrets Management

#### 1. Desenvolvimento Local - .env

```bash
# .env (local apenas)
SECRET_KEY=dev-secret-key
DATABASE_URL=postgresql://localhost/uailoop_dev
```

#### 2. Staging/Produção - Cloud Provider

**AWS Secrets Manager:**
```python
# app/core/secrets.py
import boto3
import json

def get_secret(secret_name):
    """Busca secret do AWS Secrets Manager"""
    client = boto3.client('secretsmanager', region_name='sa-east-1')

    response = client.get_secret_value(SecretId=secret_name)
    return json.loads(response['SecretString'])

# Uso
secrets = get_secret('uailoop/production')
DATABASE_URL = secrets['DATABASE_URL']
SECRET_KEY = secrets['SECRET_KEY']
```

**GCP Secret Manager:**
```python
from google.cloud import secretmanager

def get_secret(project_id, secret_id, version_id="latest"):
    """Busca secret do GCP Secret Manager"""
    client = secretmanager.SecretManagerServiceClient()

    name = f"projects/{project_id}/secrets/{secret_id}/versions/{version_id}"
    response = client.access_secret_version(request={"name": name})

    return response.payload.data.decode('UTF-8')

# Uso
DATABASE_URL = get_secret('uailoop-prod', 'database-url')
```

**HashiCorp Vault:**
```python
import hvac

def get_secret(path):
    """Busca secret do Vault"""
    client = hvac.Client(url='https://vault.uailoop.com')
    client.token = os.getenv('VAULT_TOKEN')

    secret = client.secrets.kv.v2.read_secret_version(path=path)
    return secret['data']['data']

# Uso
secrets = get_secret('uailoop/production')
DATABASE_URL = secrets['database_url']
```

#### 3. Kubernetes - Secrets

```yaml
# k8s/secrets.yaml
apiVersion: v1
kind: Secret
metadata:
  name: uailoop-secrets
type: Opaque
stringData:
  database-url: "postgresql://..."
  secret-key: "..."
  jwt-secret: "..."
---
# k8s/deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: uailoop-api
spec:
  template:
    spec:
      containers:
      - name: api
        envFrom:
        - secretRef:
            name: uailoop-secrets
```

### Rotação de Secrets

```python
# scripts/rotate_secrets.py
"""
Script para rotacionar secrets periodicamente.
Executar via cron ou CI/CD.
"""
import secrets
from datetime import datetime

def rotate_jwt_secret():
    """Rotaciona JWT secret (manter 2 versões para transição)"""
    new_secret = secrets.token_urlsafe(32)

    # 1. Adicionar novo secret
    # 2. Aguardar todos os tokens antigos expirarem
    # 3. Remover secret antigo

    print(f"Novo JWT_SECRET: {new_secret}")
    print(f"Rotacionado em: {datetime.now()}")

    return new_secret

def rotate_database_password():
    """Rotaciona senha do database"""
    # 1. Criar novo usuário com nova senha
    # 2. Migrar conexões para novo usuário
    # 3. Remover usuário antigo
    pass

if __name__ == "__main__":
    rotate_jwt_secret()
```

---

## 🚀 PRODUÇÃO & DEPLOY {#producao-deploy}

### Checklist de Deploy Seguro

```bash
# 1. Verificar que .env não está no Git
git ls-files | grep .env
# Resultado esperado: vazio

# 2. Verificar secrets no código
grep -r "password.*=.*['\"]" app/
# Resultado esperado: nenhum hardcoded

# 3. Verificar permissões de arquivos
chmod 600 .env  # Apenas owner pode ler/escrever

# 4. Configurar variáveis de ambiente no servidor
# Render/Railway: Painel de controle
# AWS: Secrets Manager
# GCP: Secret Manager
# Kubernetes: kubectl create secret

# 5. Validar configurações
python -c "from app.core.config import validate_settings; validate_settings()"

# 6. Testar conexões
python -c "
from app.core.config import settings
from sqlalchemy import create_engine
engine = create_engine(settings.DATABASE_URL)
conn = engine.connect()
print('✅ Database OK')
conn.close()
"
```

### Environment-specific Settings

```python
# app/core/config.py
from pydantic_settings import BaseSettings
from typing import Literal

class Settings(BaseSettings):
    ENVIRONMENT: Literal["development", "staging", "production"]

    @property
    def is_production(self) -> bool:
        return self.ENVIRONMENT == "production"

    @property
    def is_development(self) -> bool:
        return self.ENVIRONMENT == "development"

    def get_log_level(self) -> str:
        return "INFO" if self.is_production else "DEBUG"

    def get_cors_origins(self) -> list[str]:
        if self.is_production:
            return [
                "https://uailoop.com.br",
                "https://www.uailoop.com.br"
            ]
        return ["http://localhost:3000", "http://localhost:8000"]

settings = Settings()

# Uso
if settings.is_production:
    # Configurações de produção
    SENTRY_ENABLED = True
    DEBUG = False
else:
    # Desenvolvimento
    SENTRY_ENABLED = False
    DEBUG = True
```

---

## ✅ CHECKLIST DE SEGURANÇA {#checklist}

### Setup Inicial

- [ ] `.env` está no `.gitignore`
- [ ] `.env.example` foi criado (sem valores reais)
- [ ] Todas as senhas foram geradas com `generate_secrets.py`
- [ ] SECRET_KEY tem mínimo 32 caracteres
- [ ] JWT_SECRET_KEY é DIFERENTE de SECRET_KEY
- [ ] Senhas de database têm mínimo 16 caracteres
- [ ] Pre-commit hooks instalados (`pre-commit install`)

### Desenvolvimento

- [ ] Nunca commitar arquivo `.env`
- [ ] Usar `.env.development` para dev local
- [ ] Não compartilhar senhas via Slack/Email
- [ ] Usar gerenciador de senhas (1Password, LastPass)
- [ ] Revisar PRs procurando por credentials

### Deploy

- [ ] Secrets configurados no provedor de cloud
- [ ] Variáveis de ambiente separadas por ambiente (dev/staging/prod)
- [ ] Senhas de produção são DIFERENTES de dev
- [ ] HTTPS habilitado (certificado SSL)
- [ ] Firewall configurado (apenas portas necessárias)
- [ ] Database não exposto publicamente
- [ ] Logs não mostram senhas/tokens

### Manutenção

- [ ] Rotacionar secrets a cada 90 dias
- [ ] Monitorar logs de acesso não autorizado
- [ ] Manter dependências atualizadas (`uv update`)
- [ ] Fazer backup de secrets (encrypted)
- [ ] Documentar quem tem acesso a quais secrets

### Em Caso de Vazamento

- [ ] Revogar IMEDIATAMENTE todas as credenciais expostas
- [ ] Gerar novas credenciais
- [ ] Investigar quem teve acesso
- [ ] Notificar stakeholders
- [ ] Limpar histórico do Git (se commitou)
- [ ] Atualizar todos os ambientes
- [ ] Documentar o incidente

---

## 🆘 AJUDA & RECURSOS

### Ferramentas Úteis

- **detect-secrets**: Detecta secrets em código
  - https://github.com/Yelp/detect-secrets

- **git-secrets**: Previne commits com secrets
  - https://github.com/awslabs/git-secrets

- **truffleHog**: Busca secrets no histórico do Git
  - https://github.com/trufflesecurity/trufflehog

- **gitleaks**: Detecta secrets commitados
  - https://github.com/gitleaks/gitleaks

### Gerenciadores de Senhas

- **1Password**: https://1password.com/
- **LastPass**: https://www.lastpass.com/
- **Bitwarden**: https://bitwarden.com/ (open source)

### Secrets Management (Cloud)

- **AWS Secrets Manager**: https://aws.amazon.com/secrets-manager/
- **GCP Secret Manager**: https://cloud.google.com/secret-manager
- **Azure Key Vault**: https://azure.microsoft.com/en-us/products/key-vault
- **HashiCorp Vault**: https://www.vaultproject.io/

---

## 📝 RESUMO

### ⚠️ Regra de Ouro

**NUNCA commite credenciais no Git. SEMPRE use variáveis de ambiente.**

### 🔑 3 Camadas de Proteção

1. **Código**: Usar variáveis de ambiente, nunca hardcode
2. **Git**: .gitignore + pre-commit hooks
3. **Cloud**: Secrets management (AWS/GCP/Vault)

### 🚨 Em Caso de Emergência

1. Revogar credenciais expostas
2. Gerar novas credenciais
3. Atualizar todos os ambientes
4. Investigar e documentar

---

**Este guia é um documento vivo. Atualizar conforme novas ameaças e melhores práticas surgirem.**

*Última atualização: Outubro 2025*
*Versão: 1.0.0*
