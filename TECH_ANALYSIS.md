# 🔍 ANÁLISE TÉCNICA - STACK UAILOOP

> Análise comparativa de tecnologias para o projeto UaiLoop
> Foco: Custo-Benefício, Complexidade, MVP vs Escala
> Data: Outubro 2025

---

## 📑 ÍNDICE

1. [RabbitMQ vs Celery + Redis](#rabbitmq)
2. [Kong API Gateway](#kong)
3. [GCP vs AWS](#cloud)
4. [Prometheus + Grafana](#monitoring)
5. [Kubernetes - Vale a pena no MVP?](#kubernetes)
6. [Pagar.me para Pagamentos](#pagarme)
7. [Recomendações Finais](#recomendacoes)

---

## 🐰 RABBITMQ vs CELERY + REDIS {#rabbitmq}

### Comparação

| Aspecto | RabbitMQ | Celery + Redis |
|---------|----------|----------------|
| **Protocolo** | AMQP (Advanced Message Queue Protocol) | Redis Protocol (mais simples) |
| **Garantias** | Persistência, confirmação de entrega (ACK) | Menos garantias, mais rápido |
| **Complexidade** | Maior (configuração, conceitos) | Menor (setup simples) |
| **Performance** | ~10k msgs/sec (com persistência) | ~100k msgs/sec (sem persistência) |
| **Recursos** | Exchanges, routing, dead letter queues | Pub/Sub básico, listas |
| **Uso de Memória** | ~450MB (base) | ~30MB (base) |
| **Monitoramento** | UI nativa, métricas AMQP | Requer ferramentas externas |
| **Casos de Uso** | Mensageria crítica, workflows complexos | Cache, rate limiting, sessões |

### Análise para UaiLoop

#### ✅ Quando usar RabbitMQ:
- **Tarefas críticas**: Processamento de pagamentos, confirmações de pedidos
- **Workflows complexos**: Orquestração de múltiplos serviços
- **Garantias de entrega**: Não pode perder mensagens
- **Routing avançado**: Roteamento condicional de mensagens

#### ✅ Quando usar Celery + Redis:
- **Tarefas assíncronas simples**: Envio de emails, notificações
- **Cache**: Dados de sessão, cache de queries
- **Rate limiting**: Controle de requisições
- **Pub/Sub simples**: Notificações em tempo real

### 💡 RECOMENDAÇÃO: **HÍBRIDA**

```
┌─────────────────────────────────────────────────────────────┐
│                    ARQUITETURA HÍBRIDA                       │
└─────────────────────────────────────────────────────────────┘

Redis:
├── Cache (sellers próximos, produtos, CEP)
├── Session storage
├── Rate limiting
└── Pub/Sub (notificações real-time não-críticas)

RabbitMQ:
├── Processamento de pagamentos (crítico)
├── Confirmação de assinaturas (crítico)
├── Geração de notas fiscais (crítico)
├── Webhooks de pagamento (retry + DLQ)
└── Workflows de entrega (estado consistente)

Celery Workers:
├── Broker: RabbitMQ (tarefas críticas)
├── Backend: Redis (resultados)
└── Tarefas não-críticas podem usar Redis como broker
```

### Configuração Recomendada

```python
# app/core/queue_config.py
from celery import Celery
from kombu import Exchange, Queue

# Celery com RabbitMQ para tarefas críticas
celery_app = Celery(
    "uailoop",
    broker="amqp://user:pass@rabbitmq:5672//",
    backend="redis://redis:6379/1"
)

# Configuração de Queues
celery_app.conf.task_queues = (
    # Fila de alta prioridade (pagamentos, assinaturas)
    Queue(
        "critical",
        Exchange("critical", type="direct"),
        routing_key="critical",
        queue_arguments={"x-max-priority": 10}
    ),
    # Fila normal (notificações, emails)
    Queue(
        "default",
        Exchange("default", type="direct"),
        routing_key="default"
    ),
    # Fila de baixa prioridade (analytics, relatórios)
    Queue(
        "low",
        Exchange("low", type="direct"),
        routing_key="low"
    ),
)

# Dead Letter Queue para retry
celery_app.conf.task_queues += (
    Queue(
        "failed",
        Exchange("failed", type="fanout"),
        routing_key="failed"
    ),
)

celery_app.conf.update(
    task_serializer="json",
    accept_content=["json"],
    result_serializer="json",
    timezone="America/Sao_Paulo",
    enable_utc=False,
    task_track_started=True,
    task_time_limit=30 * 60,  # 30 minutos
    task_soft_time_limit=25 * 60,
    task_acks_late=True,  # ACK após completar
    worker_prefetch_multiplier=1,  # Pega 1 tarefa por vez
)
```

### Custo Mensal Estimado

**MVP (até 1.000 sellers, 10k assinaturas):**
- RabbitMQ (CloudAMQP - Little Lemur): **US$ 0** (free tier, 1M msgs/mês)
- Redis (Upstash): **US$ 0** (free tier, 10k requests/day)
- **Total: US$ 0/mês**

**Crescimento (10k sellers, 100k assinaturas):**
- RabbitMQ (CloudAMQP - Tough Tiger): **US$ 99/mês** (20M msgs/mês)
- Redis (Upstash Pro): **US$ 10/mês** (500k requests/day)
- **Total: US$ 109/mês**

**Escala (100k sellers, 1M assinaturas):**
- RabbitMQ (CloudAMQP - Roaring Rabbit): **US$ 399/mês**
- Redis Cluster: **US$ 100/mês**
- **Total: US$ 499/mês**

---

## 🦍 KONG API GATEWAY {#kong}

### O que é Kong?

API Gateway open-source que fica entre o cliente e os serviços backend, oferecendo:
- Autenticação/Autorização
- Rate limiting
- Load balancing
- Caching
- Logging
- Analytics
- Transformação de requests/responses
- Circuit breaker

### Kong vs Alternatives

| Feature | Kong | Nginx + Lua | AWS API Gateway | Traefik |
|---------|------|-------------|-----------------|---------|
| **Custo** | Free (OSS) ou $$$$ (Enterprise) | Free | Pay-per-request | Free |
| **Plugins** | 50+ (extensível) | Manual | Limitado | Middlewares |
| **Admin UI** | Kong Manager (pago) | Terceiros | Console AWS | Dashboard nativo |
| **Cloud Native** | ✅ Kubernetes ready | ⚠️ Config manual | ✅ Managed | ✅ Kubernetes native |
| **Learning Curve** | Média | Alta | Baixa | Baixa |
| **Performance** | ~25k req/s | ~30k req/s | ~10k req/s | ~20k req/s |

### Kong - Casos de Uso para UaiLoop

```
┌─────────────────────────────────────────────────────────────┐
│                    KONG API GATEWAY                          │
└─────────────────────────────────────────────────────────────┘

Internet
   │
   ▼
┌──────────────────────────────────────┐
│         KONG GATEWAY                 │
│                                      │
│  Plugins:                            │
│  ├─ JWT Authentication               │
│  ├─ Rate Limiting (por IP/user)      │
│  ├─ CORS                             │
│  ├─ Request/Response Transform       │
│  ├─ Caching (Redis)                  │
│  ├─ Logging (JSON structured)        │
│  ├─ Prometheus metrics               │
│  └─ IP Restriction (admin)           │
│                                      │
└──────────┬───────────────────────────┘
           │
   ┌───────┼───────┐
   │       │       │
   ▼       ▼       ▼
┌─────┐ ┌─────┐ ┌─────┐
│App 1│ │App 2│ │App 3│  FastAPI instances
└─────┘ └─────┘ └─────┘
```

### Configuração Kong + FastAPI

```yaml
# kong.yml
_format_version: "3.0"

services:
  - name: uailoop-api
    url: http://fastapi:8000
    routes:
      - name: public-api
        paths:
          - /api/v1
        strip_path: false
        methods:
          - GET
          - POST
          - PUT
          - DELETE
          - PATCH

    plugins:
      # Rate limiting por IP
      - name: rate-limiting
        config:
          minute: 100
          policy: redis
          redis_host: redis
          redis_port: 6379

      # CORS
      - name: cors
        config:
          origins:
            - https://uailoop.com.br
          methods:
            - GET
            - POST
            - PUT
            - DELETE
          headers:
            - Authorization
            - Content-Type
          exposed_headers:
            - X-Auth-Token
          max_age: 3600

      # JWT
      - name: jwt
        config:
          header_names:
            - Authorization
          claims_to_verify:
            - exp

      # Prometheus metrics
      - name: prometheus

      # Request logging
      - name: file-log
        config:
          path: /var/log/kong/requests.log

      # Caching (para endpoints públicos)
      - name: proxy-cache
        config:
          strategy: redis
          redis:
            host: redis
            port: 6379
          content_type:
            - application/json
          cache_ttl: 300  # 5 minutos
```

### 💡 RECOMENDAÇÃO: **Depende da Fase**

#### MVP (0-6 meses): **NÃO usar Kong**
**Motivo:**
- Complexidade adicional desnecessária
- FastAPI já tem middleware nativo para tudo
- Time pequeno, foco no produto

**Alternativa MVP:**
```python
# FastAPI com middlewares nativos
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from slowapi import Limiter, _rate_limit_exceeded_handler
from slowapi.util import get_remote_address

app = FastAPI()

# CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["https://uailoop.com.br"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Rate limiting
limiter = Limiter(key_func=get_remote_address)
app.state.limiter = limiter
app.add_exception_handler(429, _rate_limit_exceeded_handler)

@app.get("/api/v1/sellers")
@limiter.limit("100/minute")
async def get_sellers(request: Request):
    # ...
```

**Custo MVP: US$ 0**

#### Crescimento (6-18 meses): **Considerar Kong**
**Quando migrar:**
- Múltiplos serviços (microservices)
- Necessidade de analytics centralizado
- Rate limiting complexo (por plano, por seller)
- Transformação de requests (versioning de API)

**Custo Crescimento:**
- Kong OSS (self-hosted): **US$ 50/mês** (VPS)
- Kong Konnect (managed): **US$ 250/mês** (plano starter)

#### Escala (18+ meses): **Definitivamente Kong**
- Gateway centralizado para N serviços
- Analytics avançado
- Circuit breaker
- Canary deployments

**Custo Escala:**
- Kong Enterprise (self-hosted): **US$ 500-1000/mês**
- Kong Konnect (managed): **US$ 750-2000/mês**

---

## ☁️ GCP vs AWS {#cloud}

### Comparação de Custos (Brasil - São Paulo)

#### Cenário MVP (1.000 sellers, 10k assinaturas)

**Recursos Necessários:**
- 2x App servers (2 vCPU, 4GB RAM)
- 1x PostgreSQL (2 vCPU, 8GB RAM, 100GB SSD)
- 1x Redis (1GB RAM)
- 100GB storage (imagens)
- 500GB transferência/mês

| Serviço | GCP (São Paulo) | AWS (São Paulo) | Diferença |
|---------|-----------------|-----------------|-----------|
| **Compute** | | | |
| 2x e2-medium (2vCPU, 4GB) | US$ 49/mês | - | - |
| 2x t3.medium (2vCPU, 4GB) | - | US$ 60/mês | AWS +22% |
| **Database** | | | |
| Cloud SQL PostgreSQL (db-n1-standard-1) | US$ 79/mês | - | - |
| RDS PostgreSQL (db.t3.medium) | - | US$ 85/mês | AWS +7% |
| **Cache** | | | |
| Memorystore Redis (1GB) | US$ 48/mês | - | - |
| ElastiCache Redis (cache.t3.micro) | - | US$ 17/mês | GCP +182% ⚠️ |
| **Storage** | | | |
| Cloud Storage (100GB) | US$ 2.6/mês | - | - |
| S3 (100GB) | - | US$ 2.3/mês | Empate |
| **Network** | | | |
| Egress (500GB) | US$ 60/mês | US$ 45/mês | GCP +33% ⚠️ |
| **TOTAL** | **US$ 238/mês** | **US$ 209/mês** | **AWS 12% mais barato** |

#### Cenário Crescimento (10k sellers, 100k assinaturas)

| Serviço | GCP | AWS | Diferença |
|---------|-----|-----|-----------|
| **Compute** (4x larger instances) | US$ 196/mês | US$ 240/mês | GCP -18% ✅ |
| **Database** (larger instance + replicas) | US$ 320/mês | US$ 350/mês | GCP -8% ✅ |
| **Cache** (4GB cluster) | US$ 192/mês | US$ 68/mês | AWS -64% ⚠️ |
| **Storage** (500GB) | US$ 13/mês | US$ 11.5/mês | Empate |
| **Network** (2TB) | US$ 240/mês | US$ 180/mês | GCP +33% ⚠️ |
| **Load Balancer** | US$ 18/mês | US$ 22/mês | GCP -18% ✅ |
| **TOTAL** | **US$ 979/mês** | **US$ 871/mês** | **AWS 11% mais barato** |

#### Cenário Escala (100k sellers, 1M assinaturas)

| Serviço | GCP | AWS | Diferença |
|---------|-----|-----|-----------|
| Compute + Database + Cache | US$ 2.100/mês | US$ 1.850/mês | AWS -11% |
| **TOTAL ESTIMADO** | **US$ 3.500/mês** | **US$ 3.100/mês** | **AWS 11% mais barato** |

### Fatores Além do Custo

| Aspecto | GCP | AWS |
|---------|-----|-----|
| **Região Brasil** | ✅ São Paulo | ✅ São Paulo |
| **Latência** | ~5-10ms | ~5-10ms |
| **Suporte PT-BR** | ✅ Bom | ✅ Excelente |
| **Documentação** | ✅ Clara | ✅ Vasta (mas complexa) |
| **Marketplace Local** | ⚠️ Menor | ✅ Maior |
| **PIX Integration** | ⚠️ Terceiros | ⚠️ Terceiros |
| **Free Tier** | 90 dias (US$ 300) | 12 meses (limitado) |
| **Kubernetes (GKE vs EKS)** | ✅ Melhor UX | ⚠️ Mais complexo |
| **Billing** | Simples | Complexo |
| **Vendor Lock-in** | Médio | Alto |

### 💡 RECOMENDAÇÃO: **AWS para MVP, GCP para Escala**

#### MVP (0-6 meses): **AWS**
**Motivo:**
- Free Tier de 12 meses (economiza ~US$ 100/mês)
- Maior ecossistema de ferramentas brasileiras
- RDS + ElastiCache mais baratos
- Documentação mais abundante

**Stack MVP AWS:**
```
- EC2 t3.medium (2x) - Free tier elegível
- RDS PostgreSQL db.t3.micro - Free tier (1 ano)
- ElastiCache t3.micro - Custo baixo
- S3 - Free tier (5GB)
- CloudFront - Free tier (1TB/ano)
Total: ~US$ 50/mês (após free tier)
```

#### Alternativa Ainda Mais Barata - **RENDER/RAILWAY**

| Serviço | Render | Railway | Fly.io |
|---------|--------|---------|--------|
| Web Service (FastAPI) | US$ 7/mês | US$ 5/mês | US$ 0-10/mês |
| PostgreSQL (1GB) | US$ 7/mês | US$ 5/mês | US$ 0-5/mês |
| Redis (256MB) | US$ 7/mês | US$ 5/mês | US$ 0-5/mês |
| **TOTAL** | **US$ 21/mês** | **US$ 15/mês** | **US$ 0-20/mês** |

**✅ RECOMENDAÇÃO FINAL MVP: RENDER ou RAILWAY**

**Por quê:**
- **90% mais barato** que AWS/GCP
- Zero configuração de infra
- Auto-scaling
- Deploy automático via Git
- Suporte a PostgreSQL + PostGIS
- Perfect para validação de produto

**Quando migrar para AWS/GCP:**
- Faturamento > R$ 50k/mês
- 5.000+ assinaturas ativas
- Necessidade de compliance específico
- Múltiplos ambientes (staging, prod)

#### Crescimento/Escala: **GCP**
**Motivo:**
- GKE (Kubernetes) superior ao EKS
- Billing mais previsível
- Compute Engine mais barato em escala
- BigQuery para analytics (excelente)

---

## 📊 PROMETHEUS + GRAFANA {#monitoring}

### Stack de Monitoramento

```
┌─────────────────────────────────────────────────────────────┐
│                 OBSERVABILITY STACK                          │
└─────────────────────────────────────────────────────────────┘

Application (FastAPI)
   │
   ├─ Métricas (Prometheus client)
   │  └─ /metrics endpoint
   │
   ├─ Logs (Structured JSON)
   │  └─ stdout/stderr
   │
   └─ Traces (OpenTelemetry)
      └─ Distributed tracing

         ↓          ↓          ↓

┌──────────┐  ┌──────────┐  ┌──────────┐
│Prometheus│  │  Loki    │  │  Tempo   │
│ (Metrics)│  │  (Logs)  │  │ (Traces) │
└────┬─────┘  └────┬─────┘  └────┬─────┘
     │             │             │
     └─────────────┼─────────────┘
                   │
            ┌──────▼──────┐
            │   Grafana   │
            │ (Dashboards)│
            └─────────────┘
```

### Configuração Prometheus + FastAPI

```python
# app/core/metrics.py
from prometheus_client import Counter, Histogram, Gauge, generate_latest
from fastapi import Request
import time

# Métricas customizadas
http_requests_total = Counter(
    "http_requests_total",
    "Total de requisições HTTP",
    ["method", "endpoint", "status"]
)

http_request_duration_seconds = Histogram(
    "http_request_duration_seconds",
    "Duração das requisições HTTP",
    ["method", "endpoint"]
)

geo_queries_total = Counter(
    "geo_queries_total",
    "Total de queries geográficas",
    ["query_type"]  # nearby_sellers, delivery_fee, etc
)

geo_cache_hit_rate = Gauge(
    "geo_cache_hit_rate",
    "Taxa de cache hit para queries geográficas"
)

active_subscriptions = Gauge(
    "active_subscriptions",
    "Número de assinaturas ativas"
)

active_sellers = Gauge(
    "active_sellers",
    "Número de sellers ativos"
)

rabbitmq_queue_depth = Gauge(
    "rabbitmq_queue_depth",
    "Profundidade da fila RabbitMQ",
    ["queue_name"]
)

# Middleware para coletar métricas
async def prometheus_middleware(request: Request, call_next):
    start_time = time.time()

    # Processar request
    response = await call_next(request)

    # Coletar métricas
    duration = time.time() - start_time
    http_requests_total.labels(
        method=request.method,
        endpoint=request.url.path,
        status=response.status_code
    ).inc()

    http_request_duration_seconds.labels(
        method=request.method,
        endpoint=request.url.path
    ).observe(duration)

    return response

# Endpoint de métricas
@app.get("/metrics")
async def metrics():
    return Response(
        content=generate_latest(),
        media_type="text/plain"
    )
```

```yaml
# prometheus.yml
global:
  scrape_interval: 15s
  evaluation_interval: 15s

scrape_configs:
  # FastAPI
  - job_name: 'uailoop-api'
    static_configs:
      - targets: ['fastapi:8000']

  # PostgreSQL
  - job_name: 'postgres'
    static_configs:
      - targets: ['postgres-exporter:9187']

  # Redis
  - job_name: 'redis'
    static_configs:
      - targets: ['redis-exporter:9121']

  # RabbitMQ
  - job_name: 'rabbitmq'
    static_configs:
      - targets: ['rabbitmq:15692']

  # Node (servidor)
  - job_name: 'node'
    static_configs:
      - targets: ['node-exporter:9100']
```

### Dashboards Grafana Essenciais

**1. Application Performance Dashboard**
- Request rate (req/s)
- Response time (p50, p95, p99)
- Error rate (%)
- Endpoints mais lentos

**2. Business Metrics Dashboard**
- Assinaturas ativas (gauge)
- Novas assinaturas (24h)
- GMV (Gross Merchandise Value)
- Sellers ativos
- Taxa de churn

**3. Geo Performance Dashboard**
- Geo queries/segundo
- Cache hit rate (%)
- Latência média de queries PostGIS
- Distribuição geográfica de queries

**4. Infrastructure Dashboard**
- CPU, RAM, Disk usage
- Database connections
- RabbitMQ queue depth
- Redis memory usage

### Custo Mensal

**Self-Hosted (VPS):**
- Prometheus: Incluído no servidor app
- Grafana: Incluído no servidor app
- Exporters: Grátis
- **Total: US$ 0** (roda no mesmo servidor)

**Managed:**
- Grafana Cloud (Free tier): 10k séries, 50GB logs - **US$ 0**
- Grafana Cloud (Pro): 100k séries - **US$ 29/mês**
- Datadog: **US$ 15/host/mês** = ~US$ 60/mês
- New Relic: **US$ 99/mês**

### 💡 RECOMENDAÇÃO: **Prometheus + Grafana (Self-Hosted)**

**MVP:**
- Grafana Cloud (Free tier) - **US$ 0**
- Simples, sem manutenção
- 10k métricas suficiente

**Crescimento:**
- Self-hosted Prometheus + Grafana - **US$ 0-20/mês**
- Mais controle, métricas ilimitadas

**Escala:**
- Grafana Cloud Pro ou Datadog - **US$ 100-300/mês**
- Alerting avançado, on-call management

---

## ☸️ KUBERNETES - VALE A PENA NO MVP? {#kubernetes}

### Kubernetes vs Alternativas

| Aspecto | Kubernetes | Docker Compose | Serverless (Cloud Run/Lambda) | PaaS (Render/Railway) |
|---------|-----------|----------------|-------------------------------|---------------------|
| **Complexidade** | ⚠️ Alta | ✅ Baixa | ✅ Muito baixa | ✅ Muito baixa |
| **Auto-scaling** | ✅ Avançado | ❌ Manual | ✅ Automático | ✅ Automático |
| **Custo inicial** | ⚠️ Alto (cluster) | ✅ Baixo | ✅ Baixo | ✅ Baixo |
| **Vendor lock-in** | ✅ Portável | ✅ Portável | ⚠️ Alto | ⚠️ Médio |
| **Time necessário** | DevOps + Dev | 1 Dev | 1 Dev | 1 Dev |
| **Manutenção** | ⚠️ Alta | ✅ Baixa | ✅ Zero | ✅ Zero |

### Custo Kubernetes

**GKE (Google Kubernetes Engine):**
- Control plane: US$ 74/mês
- 3x nodes (e2-medium): US$ 73/mês
- Load Balancer: US$ 18/mês
- **Total: US$ 165/mês**

**EKS (AWS Elastic Kubernetes Service):**
- Control plane: US$ 73/mês
- 3x nodes (t3.medium): US$ 90/mês
- Load Balancer: US$ 22/mês
- **Total: US$ 185/mês**

**DigitalOcean Kubernetes:**
- Control plane: **Grátis**
- 3x nodes (2GB): US$ 36/mês
- Load Balancer: US$ 12/mês
- **Total: US$ 48/mês** ✅ Mais barato!

**Self-managed (3 VMs):**
- 3x VMs (kubeadm): US$ 30-60/mês
- **Total: US$ 30-60/mês** (mas complexo)

### Quando NÃO usar Kubernetes

❌ **MVP (0-6 meses)**
- Time pequeno (1-2 devs)
- Foco no produto, não em infra
- Tráfego previsível baixo (<1000 req/min)
- Orçamento limitado

**Alternativa MVP:**
```yaml
# docker-compose.yml (Simples, eficiente)
version: '3.8'
services:
  app:
    image: uailoop/api
    deploy:
      replicas: 2
    ports:
      - "8000:8000"

  postgres:
    image: postgis/postgis:16-3.4
    volumes:
      - pg_data:/var/lib/postgresql/data

  redis:
    image: redis:7-alpine
```

Deploy: **Render, Railway, Fly.io** (US$ 15-30/mês)

### Quando USAR Kubernetes

✅ **Crescimento/Escala (6+ meses)**
- Múltiplos serviços (microservices)
- Auto-scaling necessário
- Traffic spikes (Black Friday, promoções)
- Time com conhecimento DevOps
- Orçamento para infra

### 💡 RECOMENDAÇÃO: **Evolução Gradual**

#### Fase 1 - MVP (0-6 meses): **PaaS (Render/Railway)**
```
Custo: US$ 15-30/mês
Complexidade: Baixa
Time: 1 dev
Auto-scaling: Sim
```

#### Fase 2 - Crescimento (6-12 meses): **Docker Compose + VPS**
```
Custo: US$ 50-100/mês
Complexidade: Média
Time: 1 dev
Auto-scaling: Manual
```

#### Fase 3 - Escala (12+ meses): **Kubernetes (GKE/EKS/DOKS)**
```
Custo: US$ 165-500/mês
Complexidade: Alta
Time: 1 dev + 1 devops
Auto-scaling: Avançado
```

**Gatilho para migrar:**
- 10.000+ assinaturas ativas
- Faturamento > R$ 100k/mês
- Necessidade de 99.9% uptime
- Múltiplos ambientes (dev, staging, prod)

---

## 💳 PAGAR.ME PARA PAGAMENTOS {#pagarme}

### Pagar.me vs Alternativas Brasileiras

| Feature | Pagar.me | Stripe | Asaas | Mercado Pago |
|---------|----------|--------|-------|--------------|
| **Taxa Cartão** | 4,99% | 4,99% + US$ 0,39 | 3,49% | 4,99% |
| **Taxa PIX** | 0,99% | ❌ N/A | 0,99% | 0,99% |
| **Taxa Boleto** | R$ 3,49 | ❌ N/A | R$ 2,49 | R$ 3,99 |
| **Split Payment** | ✅ Nativo | ⚠️ Connect | ✅ Nativo | ✅ Nativo |
| **Recorrência** | ✅ Excelente | ✅ Excelente | ✅ Bom | ⚠️ Básico |
| **Anti-fraude** | ✅ Incluído | ⚠️ Pago extra | ⚠️ Básico | ✅ Incluído |
| **API Quality** | ✅ Muito boa | ✅ Excelente | ✅ Boa | ⚠️ Média |
| **Docs PT-BR** | ✅ | ❌ | ✅ | ✅ |
| **Suporte PT-BR** | ✅ Excelente | ⚠️ Email only | ✅ Bom | ✅ Bom |
| **Dashboard** | ✅ Moderno | ✅ Excelente | ✅ Bom | ⚠️ Complexo |
| **Prazo Repasse** | D+30 | D+2 (Stripe BR) | D+1 | D+14 |

### Por que Pagar.me é Ideal para UaiLoop

✅ **Split Payment Nativo**
- Essencial para marketplace (plataforma + sellers)
- Divide pagamento automaticamente
- Plataforma fica com comissão, seller recebe o resto

✅ **Recorrência Robusta**
- Retry inteligente (cartão recusado)
- Gestão de ciclos
- Webhooks completos

✅ **PIX Nativo**
- 60% dos brasileiros preferem PIX
- Taxa menor (0,99% vs 4,99% cartão)
- Confirmação instantânea

✅ **Anti-fraude Incluído**
- Importante para proteger sellers
- Score de risco automático

✅ **API Brasileira**
- Suporte em PT-BR
- Documentação em português
- Cases de marketplace brasileiro

### Arquitetura de Pagamentos com Pagar.me

```python
# app/services/payment_service.py
import pagarme
from decimal import Decimal

class PaymentService:
    def __init__(self):
        self.pagarme = pagarme.Client(api_key=settings.PAGARME_API_KEY)

    async def create_subscription(
        self,
        customer_id: str,
        plan_id: str,
        seller_id: str,
        payment_method: str
    ):
        """
        Cria assinatura recorrente com split payment.
        """
        # Buscar dados
        customer = await self.get_customer(customer_id)
        plan = await self.get_plan(plan_id)
        seller = await self.get_seller(seller_id)

        # Calcular split
        total_cents = plan.price_cents
        commission_rate = seller.commission_rate / 100
        platform_fee_cents = int(total_cents * commission_rate)
        seller_amount_cents = total_cents - platform_fee_cents

        # Criar assinatura com split
        subscription = await self.pagarme.subscriptions.create({
            "plan_id": plan.pagarme_plan_id,
            "customer": {
                "external_id": customer.id,
                "name": customer.name,
                "email": customer.user.email,
                "phone": customer.phone,
                "document_number": customer.cpf
            },
            "payment_method": payment_method,  # credit_card, pix, boleto
            "split_rules": [
                {
                    "recipient_id": settings.PAGARME_PLATFORM_RECIPIENT_ID,
                    "amount": platform_fee_cents,
                    "charge_processing_fee": False
                },
                {
                    "recipient_id": seller.pagarme_recipient_id,
                    "amount": seller_amount_cents,
                    "charge_processing_fee": True
                }
            ]
        })

        return subscription

    async def handle_webhook(self, event_type: str, data: dict):
        """
        Processa webhooks do Pagar.me.
        """
        if event_type == "subscription.paid":
            # Pagamento confirmado
            await self.mark_payment_as_paid(data["id"])
            await self.schedule_delivery(data["subscription_id"])

        elif event_type == "subscription.payment_failed":
            # Pagamento falhou
            await self.mark_payment_as_failed(data["id"])
            await self.notify_customer_payment_failed(data["subscription_id"])

        elif event_type == "subscription.canceled":
            # Assinatura cancelada
            await self.cancel_subscription(data["id"])

# Webhook endpoint
@router.post("/webhooks/pagarme")
async def pagarme_webhook(
    request: Request,
    db: AsyncSession = Depends(get_db)
):
    """
    Recebe webhooks do Pagar.me.
    """
    # Validar assinatura
    signature = request.headers.get("X-Hub-Signature")
    payload = await request.body()

    if not validate_pagarme_signature(signature, payload):
        raise HTTPException(status_code=401, detail="Invalid signature")

    data = await request.json()

    # Processar em background (RabbitMQ)
    await queue.send_task(
        "process_pagarme_webhook",
        args=[data["event"], data["data"]],
        queue="critical"
    )

    return {"status": "received"}
```

### Configuração de Recebedores (Recipients)

```python
# Script de setup - criar recipient para seller
async def create_seller_recipient(seller: Seller):
    """
    Cria recipient no Pagar.me quando seller é aprovado.
    """
    recipient = pagarme.recipients.create({
        "transfer_enabled": True,
        "transfer_interval": "monthly",  # Repasse mensal
        "transfer_day": 5,  # Todo dia 5
        "automatic_anticipation_enabled": False,
        "bank_account": {
            "bank_code": seller.bank_code,
            "agencia": seller.bank_branch,
            "agencia_dv": seller.bank_branch_digit,
            "conta": seller.bank_account,
            "conta_dv": seller.bank_account_digit,
            "type": "conta_corrente",  # ou conta_poupanca
            "document_number": seller.business_document,
            "legal_name": seller.business_name
        }
    })

    # Salvar ID do recipient
    seller.pagarme_recipient_id = recipient["id"]
    await db.commit()

    return recipient
```

### Fluxo Completo de Assinatura

```
1. Customer escolhe plano
   ↓
2. Frontend coleta dados de pagamento
   ↓
3. Backend cria assinatura no Pagar.me (com split)
   ↓
4. Pagar.me processa pagamento
   ↓
5. Webhook confirma pagamento
   ↓
6. Sistema agenda entrega
   ↓
7. No dia do repasse, Pagar.me transfere:
   - Comissão → Conta da plataforma
   - Restante → Conta do seller
```

### Custo Mensal Estimado

**MVP (100 assinaturas/mês, ticket médio R$ 50):**
- Volume: R$ 5.000/mês
- Taxa média (mix cartão + PIX): ~3,5%
- **Custo: R$ 175/mês**

**Crescimento (10.000 assinaturas/mês, ticket médio R$ 50):**
- Volume: R$ 500.000/mês
- Taxa média: ~3,5%
- **Custo: R$ 17.500/mês**

**Escala (100.000 assinaturas/mês):**
- Volume: R$ 5.000.000/mês
- Taxa negociada: ~3% (volume alto)
- **Custo: R$ 150.000/mês**

### 💡 RECOMENDAÇÃO: **Pagar.me + PIX como principal**

**Estratégia:**
1. **Incentivar PIX** (taxa menor)
   - Desconto de 5% para pagamento via PIX
   - R$ 50 no cartão → R$ 47,50 no PIX
   - Economia para customer + plataforma

2. **Aceitar cartão** (conveniência)
   - Recorrência automática
   - Melhor para assinaturas longas

3. **Boleto** (fallback)
   - Para quem não tem cartão
   - Gera fricção (precisa pagar todo mês)

**Economia com PIX:**
- Cartão: R$ 50 × 4,99% = R$ 2,49 de taxa
- PIX: R$ 47,50 × 0,99% = R$ 0,47 de taxa
- **Economia: R$ 2,02 por transação (81%)** 🎉

---

## 🎯 RECOMENDAÇÕES FINAIS {#recomendacoes}

### Stack Recomendado por Fase

#### 🥇 FASE 1: MVP (0-6 meses) - Validação de Produto

**Objetivo:** Validar modelo de negócio com custo mínimo

```yaml
Stack:
  Application:
    - FastAPI (async)
    - Pydantic 2 (validação)
    - Middleware nativo (CORS, rate limit)

  Database:
    - PostgreSQL 16 + PostGIS (Render/Supabase)
    - Migrations: Alembic

  Cache:
    - Redis (Upstash free tier)

  Queue:
    - Celery + Redis (tarefas simples)
    - RabbitMQ (CloudAMQP free) apenas para pagamentos

  Storage:
    - Cloudinary (free tier - 25GB/mês)

  Payment:
    - Pagar.me (split payment)

  Deploy:
    - Render ou Railway
    - PostgreSQL + PostGIS incluído
    - Auto-deploy via Git

  Monitoring:
    - Grafana Cloud (free tier)
    - Sentry (error tracking)

Custo Total: US$ 20-30/mês (R$ 100-150/mês)
```

**Complexidade:** ⭐⭐ (baixa)
**Time:** 1-2 devs
**Setup time:** 2-3 dias

---

#### 🥈 FASE 2: Crescimento (6-18 meses) - Escala Inicial

**Objetivo:** Otimizar performance, começar a escalar

```yaml
Stack:
  Application:
    - FastAPI (async)
    - 3-4 instâncias (load balanced)

  Database:
    - PostgreSQL 16 + PostGIS (AWS RDS ou GCP Cloud SQL)
    - 1 read replica

  Cache:
    - Redis (AWS ElastiCache ou GCP Memorystore)
    - Cache estratégico (geo, produtos)

  Queue:
    - RabbitMQ (CloudAMQP ou self-hosted)
    - Celery workers (3-4 workers)

  Storage:
    - S3/Cloud Storage + CloudFront/CDN

  Payment:
    - Pagar.me (negociar taxas por volume)

  API Gateway:
    - Kong OSS (self-hosted) ou Traefik

  Deploy:
    - AWS ou GCP
    - Docker Compose ou Kubernetes (DO)

  Monitoring:
    - Prometheus + Grafana (self-hosted)
    - Alertmanager
    - Sentry

Custo Total: US$ 300-500/mês (R$ 1.500-2.500/mês)
```

**Complexidade:** ⭐⭐⭐ (média)
**Time:** 2-3 devs + 0.5 devops
**Migration time:** 2-3 semanas

---

#### 🥉 FASE 3: Escala (18+ meses) - Operação Robusta

**Objetivo:** Alta disponibilidade, performance, observabilidade

```yaml
Stack:
  Application:
    - FastAPI (microservices)
    - Auto-scaling (5-20 pods)

  Database:
    - PostgreSQL 16 + PostGIS (managed)
    - 2-3 read replicas
    - Connection pooling (PgBouncer)

  Cache:
    - Redis Cluster (HA)
    - Multi-level caching

  Queue:
    - RabbitMQ Cluster (HA)
    - Multiple queues (priority)

  Storage:
    - S3/Cloud Storage (multi-region)
    - CDN global

  Payment:
    - Pagar.me (taxa negociada)
    - Backup: Stripe

  API Gateway:
    - Kong Enterprise (managed)
    - Rate limiting avançado
    - Analytics

  Orchestration:
    - Kubernetes (GKE ou EKS)
    - Helm charts
    - GitOps (ArgoCD)

  Monitoring:
    - Prometheus + Grafana
    - Datadog (APM)
    - PagerDuty (alertas)

  Security:
    - Vault (secrets)
    - WAF (Cloudflare)

Custo Total: US$ 2.000-4.000/mês (R$ 10k-20k/mês)
```

**Complexidade:** ⭐⭐⭐⭐⭐ (alta)
**Time:** 4-6 devs + 1-2 devops
**Migration time:** 2-3 meses

---

### 🎯 Decisão Final: Stack MVP Recomendado

```
┌─────────────────────────────────────────────────────────────┐
│                  STACK MVP UAILOOP                           │
│                  (0-6 meses)                                 │
└─────────────────────────────────────────────────────────────┘

✅ Application: FastAPI (async) + Pydantic 2
✅ Database: PostgreSQL 16 + PostGIS (Render/Supabase)
✅ Cache: Redis (Upstash free tier)
✅ Queue: RabbitMQ (CloudAMQP free) + Celery
✅ Storage: Cloudinary (free tier)
✅ Payment: Pagar.me (split payment)
✅ Deploy: Render (US$ 21/mês)
✅ Monitoring: Grafana Cloud (free tier) + Sentry
❌ API Gateway: NÃO (usar middleware FastAPI)
❌ Kubernetes: NÃO (usar Render auto-scaling)
❌ AWS/GCP: NÃO (usar PaaS)

💰 Custo Total: ~R$ 100/mês (US$ 20/mês)
🚀 Time to Market: 4-6 semanas
👥 Time: 1-2 devs
```

### Quando Migrar?

| Métrica | Valor | Ação |
|---------|-------|------|
| Assinaturas ativas | 5.000+ | Migrar para AWS/GCP |
| Faturamento mensal | R$ 50k+ | Adicionar Kong Gateway |
| Traffic | 1M+ req/mês | Considerar Kubernetes |
| Sellers | 1.000+ | Adicionar read replicas |
| Downtime | > 2h/mês | Investir em HA (Kubernetes) |

---

**Documento vivo - Atualizar conforme decisões de arquitetura**

*Última atualização: Outubro 2025*
*Versão: 1.0.0*
