# 📚 DOCUMENTAÇÃO - UAILOOP SYSTEM DESIGN

> Documentação completa da arquitetura e design do sistema UaiLoop
> Plataforma SaaS Multi-Tenant de Assinaturas para Vendedores Locais
> Data: Outubro 2025

---

## 📑 DOCUMENTOS

Este diretório contém toda a documentação técnica do projeto UaiLoop:

### 1. **GUIA MESTRE UAILOOP.md**
Documento base do projeto com:
- Visão geral do negócio
- Proposta de valor
- Análise de mercado
- Modelo de negócio
- Roadmap de desenvolvimento
- Stack tecnológico inicial

### 2. **SYSTEM_DESIGN.md** ⭐ Principal
Documento de System Design completo com:
- Arquitetura de alto nível
- Componentes do sistema
- Banco de dados (PostgreSQL + PostGIS)
- Sistema de geolocalização
- Localização brasileira (CPF, CNPJ, CEP, etc.)
- Cache & Performance (Redis)
- Segurança & Multi-tenancy
- Monitoramento (Prometheus + Grafana)
- **Stack recomendado por fase (MVP → Crescimento → Escala)**
- Docker + docker-compose completo
- Variáveis de ambiente seguras

### 3. **TECH_ANALYSIS.md**
Análise técnica detalhada de todas as tecnologias:
- **RabbitMQ vs Celery + Redis** (recomendação: híbrida)
- **Kong API Gateway** (recomendação: NÃO no MVP, SIM no Crescimento)
- **GCP vs AWS** (recomendação: Render/Railway para MVP, AWS para Crescimento)
- **Prometheus + Grafana** (recomendação: SIM desde MVP)
- **Kubernetes** (recomendação: NÃO no MVP, considerar no Crescimento)
- **Pagar.me** (recomendação: SIM, perfeito para marketplace brasileiro)
- Comparações de custo detalhadas
- Decisões por fase do projeto

### 4. **SECURITY_GUIDE.md** 🔐 Segurança
Guia completo de segurança com:
- Boas práticas de variáveis de ambiente
- Geração de senhas seguras (script Python)
- Proteção no Git (.gitignore, pre-commit hooks)
- Docker & containers seguros
- Secrets management (AWS, GCP, Vault)
- Checklist de deploy seguro
- Procedimentos em caso de vazamento

### 5. **BR_CNPJ_2026.md** 🇧🇷 CNPJ Alfanumérico
Preparação para mudança do CNPJ em 2026:
- Explicação da mudança (numérico → alfanumérico)
- Validadores atualizados (suporte a ambos os formatos)
- Alterações no schema do banco de dados
- Estratégia de migração e coexistência
- Testes e casos de uso
- **IMPORTANTE**: Implementar ANTES de 2026

### 6. **SEQUENCE_DIAGRAMS.md** 📊 Diagramas de Sequência
Fluxos detalhados de interação usuário-sistema:
- **Cadastro de Vendedor** - Registro, validação CNPJ, geolocalização
- **Assinatura de Cliente** - Login, validação geo, pagamento Pagar.me
- **Pagamento Recorrente** - Cobrança mensal automatizada via Celery
- **Busca Geolocalizada** - PostGIS + cache Redis
- **Cancelamento de Assinatura** - Processo completo com reembolso
- **Webhook Pagar.me** - Processamento de notificações de pagamento
- **Login JWT** - Autenticação com access + refresh tokens
- **Atualização de Geolocalização** - Mudança de endereço do vendedor
- Diagramas em formato Mermaid (renderizados no GitHub)

### 7. **FRONTEND_STACK.md** 🎨 Stack Frontend
Documentação completa do Frontend (projeto separado):
- **Stack Web**: React + Vite + TypeScript + TailwindCSS
- **Stack Mobile**: React Native + Expo (futuro)
- **State Management**: Zustand + React Query
- **Forms**: React Hook Form + Zod
- **API Integration**: Axios + JWT interceptors
- **Deploy**: Vercel, Netlify (CDN global)
- **Estrutura**: Organização por features
- **Localização**: Formatadores brasileiros (CPF, CNPJ, CEP, moeda)
- **⚠️ IMPORTANTE**: Frontend e Backend são repositórios separados

---

## 🎯 DECISÃO FINAL - STACK MVP

```yaml
✅ Core:
  - FastAPI (async) + Pydantic 2 + UV
  - PostgreSQL 16 + PostGIS (Render/Supabase)
  - Redis (Upstash free tier)
  - RabbitMQ (CloudAMQP free) - pagamentos críticos apenas
  - Celery - workers assíncronos

✅ Storage & Payment:
  - Cloudinary (free tier) - imagens + CDN
  - Pagar.me (split payment + PIX incentivado)

✅ Deploy & Monitoring:
  - Render ou Railway (PaaS - R$ 100/mês)
  - Prometheus + Grafana Cloud (free)
  - Sentry (error tracking)

❌ NÃO usar (ainda):
  - Kong API Gateway (usar middleware FastAPI)
  - Kubernetes (usar PaaS auto-scaling)
  - AWS/GCP (usar PaaS até 5k assinaturas)

💰 Custo Total: R$ 100/mês
🚀 Setup: 2-3 dias
👥 Time: 1-2 devs
⏱️ Time to Market: 4-6 semanas
```

---

## 🚀 QUICK START

### 1. Setup Inicial

```bash
# Clonar repositório
git clone <repo-url>
cd uailoop

# Copiar .env.example
cp .env.example .env

# Gerar senhas seguras
python scripts/generate_secrets.py

# Copiar senhas geradas para .env
# Editar .env com suas credenciais
nano .env
```

### 2. Desenvolvimento Local

```bash
# Instalar UV (package manager)
curl -LsSf https://astral.sh/uv/install.sh | sh

# Instalar dependências
uv sync

# Subir containers
docker-compose up -d

# Rodar migrations
uv run alembic upgrade head

# Iniciar servidor
uv run uvicorn app.main:app --reload
```

### 3. Acessar

- **API**: http://localhost:8000
- **Docs**: http://localhost:8000/docs
- **RabbitMQ Management**: http://localhost:15672

---

## 📊 ESTRUTURA DO PROJETO

### ⚠️ IMPORTANTE: Dois Repositórios Separados

O projeto UaiLoop é composto por **DOIS repositórios/projetos independentes**:

```
┌─────────────────────────────────────────────────────────────┐
│                  📦 REPOSITÓRIO 1: FRONTEND                  │
│                  git@github.com:uailoop/frontend.git         │
└─────────────────────────────────────────────────────────────┘

uailoop-frontend/                  # Frontend Web (SPA)
├── src/
│   ├── app/                       # Pages/Routes
│   │   ├── (auth)/                # Login, Register
│   │   ├── (customer)/            # Área do cliente
│   │   ├── (seller)/              # Área do vendedor
│   │   └── (public)/              # Homepage, Explore
│   │
│   ├── components/                # Componentes reutilizáveis
│   │   ├── ui/                    # Button, Input, Modal
│   │   ├── forms/                 # LoginForm, RegisterForm
│   │   ├── maps/                  # SellerMap, LocationPicker
│   │   └── layout/                # Header, Footer
│   │
│   ├── features/                  # Organização por feature
│   │   ├── auth/
│   │   ├── sellers/
│   │   └── subscriptions/
│   │
│   ├── services/                  # API integration
│   │   ├── api.ts                 # Axios + interceptors
│   │   ├── auth.service.ts
│   │   ├── sellers.service.ts
│   │   └── subscriptions.service.ts
│   │
│   ├── stores/                    # Zustand global state
│   ├── hooks/                     # Custom React hooks
│   ├── lib/                       # Utils, formatters
│   └── types/                     # TypeScript types
│
├── public/                        # Assets estáticos
├── .env.example                   # Template (VITE_API_URL)
├── .env.local                     # Local env (gitignored)
├── package.json                   # Dependencies
├── vite.config.ts                 # Vite config
├── tailwind.config.js             # TailwindCSS
└── tsconfig.json                  # TypeScript config

Stack: React 18 + Vite + TypeScript + TailwindCSS
Deploy: Vercel, Netlify (CDN global)
API Calls: https://api.uailoop.com.br/api/v1/*


┌─────────────────────────────────────────────────────────────┐
│                  📦 REPOSITÓRIO 2: BACKEND                   │
│                  git@github.com:uailoop/backend.git          │
└─────────────────────────────────────────────────────────────┘

uailoop-backend/                   # Backend API (FastAPI)
├── system-design/                 # 📚 Esta documentação
│   ├── GUIA MESTRE UAILOOP.md
│   ├── SYSTEM_DESIGN.md           # ⭐ Principal
│   ├── TECH_ANALYSIS.md
│   ├── SECURITY_GUIDE.md
│   ├── BR_CNPJ_2026.md
│   ├── SEQUENCE_DIAGRAMS.md
│   ├── FRONTEND_STACK.md          # 🎨 Stack do frontend
│   └── README.md
│
├── app/                           # Código da aplicação
│   ├── main.py                    # FastAPI app
│   │
│   ├── core/                      # Core config
│   │   ├── config.py              # Settings (Pydantic)
│   │   ├── security.py            # JWT, passwords
│   │   └── celery_app.py          # Celery
│   │
│   ├── api/                       # API endpoints
│   │   └── v1/
│   │       ├── endpoints/
│   │       │   ├── auth.py        # POST /api/v1/auth/login
│   │       │   ├── sellers.py     # GET /api/v1/sellers/nearby
│   │       │   ├── customers.py
│   │       │   ├── products.py
│   │       │   └── subscriptions.py
│   │       └── router.py
│   │
│   ├── models/                    # SQLAlchemy models
│   │   ├── user.py
│   │   ├── seller.py
│   │   ├── customer.py
│   │   ├── product.py
│   │   └── subscription.py
│   │
│   ├── schemas/                   # Pydantic schemas
│   │   ├── auth.py
│   │   ├── seller.py
│   │   └── subscription.py
│   │
│   ├── services/                  # Business logic
│   │   ├── auth_service.py
│   │   ├── geo_service.py         # PostGIS queries
│   │   ├── payment_service.py     # Pagar.me
│   │   └── notification_service.py
│   │
│   ├── repositories/              # Data access layer
│   │   ├── seller_repository.py
│   │   └── subscription_repository.py
│   │
│   └── utils/                     # Utils
│       ├── validators.py          # CPF, CNPJ, CEP
│       └── formatters.py
│
├── scripts/                       # Scripts úteis
│   ├── generate_secrets.py        # Gera senhas seguras
│   ├── setup.sh                   # Setup inicial
│   └── init-db.sql
│
├── alembic/                       # Database migrations
│   ├── versions/
│   └── env.py
│
├── tests/                         # Testes
│   ├── unit/
│   └── integration/
│
├── .env.example                   # ✅ Template
├── .env                           # ❌ NÃO COMMITAR
├── .gitignore
├── docker-compose.yml             # PostgreSQL, Redis, RabbitMQ
├── Dockerfile
├── Makefile                       # Comandos úteis
├── pyproject.toml                 # UV dependencies
└── uv.lock

Stack: FastAPI + PostgreSQL + PostGIS + Redis + RabbitMQ
Deploy: Render, Railway, AWS, GCP
Endpoints: /api/v1/*
```

### Comunicação Entre Projetos

```typescript
// FRONTEND (TypeScript)
const API_URL = 'https://api.uailoop.com.br'

fetch(`${API_URL}/api/v1/sellers/nearby?lat=-19.9&lng=-43.9`, {
  headers: {
    'Authorization': `Bearer ${access_token}`
  }
})
```

```python
# BACKEND (Python)
from fastapi import FastAPI, Depends
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI()

# CORS - Permitir frontend
app.add_middleware(
    CORSMiddleware,
    allow_origins=["https://uailoop.com.br", "http://localhost:5173"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/api/v1/sellers/nearby")
async def get_nearby_sellers(lat: float, lng: float):
    # Retorna JSON (frontend renderiza)
    return {"sellers": [...]}
```

---

## 🔐 SEGURANÇA - QUICK TIPS

### ⚠️ NUNCA FAZER

```python
# ❌ Credenciais hardcoded
PASSWORD = "senha123"
API_KEY = "pk_test_abc123"
```

### ✅ SEMPRE FAZER

```python
# ✅ Usar variáveis de ambiente
from app.core.config import settings

password = settings.DATABASE_PASSWORD
api_key = settings.PAGARME_API_KEY
```

### 🔑 Gerar Senhas Seguras

```bash
# Método 1: Script
python scripts/generate_secrets.py

# Método 2: One-liner
python -c "import secrets; print(secrets.token_urlsafe(32))"
```

### 📝 Checklist Antes de Commitar

- [ ] `.env` está no `.gitignore`?
- [ ] Não há senhas hardcoded no código?
- [ ] Pre-commit hooks instalados?

**Ver SECURITY_GUIDE.md para mais detalhes**

---

## 💰 CUSTOS ESTIMADOS

### MVP (0-6 meses)

| Serviço | Provedor | Custo/mês |
|---------|----------|-----------|
| Application + Database | Render/Railway | R$ 100 |
| Redis | Upstash (free) | R$ 0 |
| RabbitMQ | CloudAMQP (free) | R$ 0 |
| Storage | Cloudinary (free) | R$ 0 |
| Monitoring | Grafana Cloud (free) | R$ 0 |
| **TOTAL** | | **R$ 100** |

### Crescimento (6-18 meses)

| Serviço | Provedor | Custo/mês |
|---------|----------|-----------|
| Application | AWS/GCP | R$ 750 |
| Database + Replicas | RDS/Cloud SQL | R$ 500 |
| Cache | ElastiCache | R$ 150 |
| Queue | RabbitMQ Cloud | R$ 250 |
| Storage | S3 + CDN | R$ 100 |
| Monitoring | Prometheus + Grafana | R$ 150 |
| API Gateway | Kong OSS | R$ 250 |
| Misc | | R$ 200 |
| **TOTAL** | | **R$ 2.500** |

### Escala (18+ meses)

| Componente | Custo/mês |
|------------|-----------|
| Kubernetes + Services | R$ 4.000 |
| Database Cluster | R$ 2.500 |
| Cache Cluster | R$ 1.000 |
| Queue Cluster | R$ 1.000 |
| Storage + CDN | R$ 500 |
| Monitoring (Datadog) | R$ 1.500 |
| API Gateway (Kong Enterprise) | R$ 1.250 |
| Security & Misc | R$ 1.000 |
| **TOTAL** | **R$ 13.500** |

---

## 📈 ROADMAP

### Fase 1: MVP (0-6 meses)
- [ ] Setup projeto (UV, FastAPI, PostgreSQL+PostGIS)
- [ ] Autenticação (JWT)
- [ ] Geolocalização (ViaCEP + PostGIS)
- [ ] CRUD Sellers, Products, Subscriptions
- [ ] Integração Pagar.me (split payment + PIX)
- [ ] Suporte a CNPJ alfanumérico 2026 (ver BR_CNPJ_2026.md)
- [ ] Dashboard básico (seller + customer)
- [ ] Deploy Render/Railway
- [ ] Beta testing (10 sellers, 100 customers)

### Fase 2: Crescimento (6-18 meses)
- [ ] Migrar para AWS/GCP
- [ ] Adicionar Kong API Gateway
- [ ] Implementar read replicas
- [ ] Prometheus + Grafana (self-hosted)
- [ ] Analytics avançado
- [ ] Mobile app (React Native)

### Fase 3: Escala (18+ meses)
- [ ] Kubernetes (GKE/EKS)
- [ ] Microservices
- [ ] Multi-region
- [ ] 99.9% uptime SLA

---

## 🆘 SUPORTE & RECURSOS

### Documentação Oficial

- **FastAPI**: https://fastapi.tiangolo.com/
- **PostgreSQL**: https://www.postgresql.org/docs/
- **PostGIS**: https://postgis.net/documentation/
- **Redis**: https://redis.io/documentation
- **RabbitMQ**: https://www.rabbitmq.com/documentation.html
- **Pydantic**: https://docs.pydantic.dev/
- **UV**: https://github.com/astral-sh/uv

### Ferramentas de Desenvolvimento

- **Pre-commit**: https://pre-commit.com/
- **Detect-secrets**: https://github.com/Yelp/detect-secrets
- **Docker**: https://docs.docker.com/
- **Alembic**: https://alembic.sqlalchemy.org/

### Cloud Providers

- **Render**: https://render.com/docs
- **Railway**: https://docs.railway.app/
- **AWS**: https://docs.aws.amazon.com/
- **GCP**: https://cloud.google.com/docs

---

## 📝 CHANGELOG

### v1.3.0 (Outubro 2025)
- ✅ **Esclarecimento CRÍTICO**: Frontend e Backend são projetos SEPARADOS
- ✅ Documentação completa do Frontend (FRONTEND_STACK.md)
- ✅ Stack recomendada: React + Vite + TypeScript + TailwindCSS
- ✅ Estrutura de pastas Frontend + Backend (dois repos)
- ✅ Exemplos de comunicação Frontend ↔️ Backend (REST API)
- ✅ Diagrama de arquitetura atualizado mostrando separação
- ✅ Vantagens e trade-offs da arquitetura separada
- ✅ Guia de deploy independente (Vercel para frontend, Render para backend)

### v1.2.0 (Outubro 2025)
- ✅ Diagramas de Sequência completos (SEQUENCE_DIAGRAMS.md)
- ✅ 8 fluxos principais documentados com Mermaid
- ✅ Detalhamento de interações usuário-sistema
- ✅ Especificações técnicas de cada fluxo
- ✅ Tabela resumo de durações típicas

### v1.1.0 (Outubro 2025)
- ✅ Documentação CNPJ Alfanumérico 2026 (BR_CNPJ_2026.md)
- ✅ Atualização de validadores para suportar formato alfanumérico
- ✅ Alterações no schema do banco para VARCHAR(20)
- ✅ Estratégia de migração e coexistência de formatos
- ✅ Referências atualizadas em SYSTEM_DESIGN.md

### v1.0.0 (Outubro 2025)
- ✅ System Design completo
- ✅ Análise técnica de todas tecnologias
- ✅ Guia de segurança
- ✅ Stack recomendado por fase
- ✅ Docker-compose com variáveis de ambiente
- ✅ Scripts de geração de senhas
- ✅ Validação de configurações com Pydantic
- ✅ Comparação de custos detalhada

---

## 🎯 PRÓXIMOS PASSOS

1. **Revisar documentação** (todos os arquivos .md)
2. **Setup ambiente local** (Docker + .env)
3. **Gerar senhas seguras** (`python scripts/generate_secrets.py`)
4. **Iniciar desenvolvimento** (seguir SYSTEM_DESIGN.md)
5. **Consultar TECH_ANALYSIS.md** quando tiver dúvidas de stack
6. **Seguir SECURITY_GUIDE.md** para boas práticas

---

**Dúvidas? Consulte os documentos específicos ou abra uma issue!**

*Última atualização: Outubro 2025*
*Versão: 1.3.0*
