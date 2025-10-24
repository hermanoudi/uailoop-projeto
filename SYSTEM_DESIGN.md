# 🏗️ SYSTEM DESIGN - UAILOOP

> **Plataforma SaaS Multi-Tenant de Assinaturas para Vendedores Locais**
> Stack: Python (FastAPI Async) + PostgreSQL + PostGIS + Redis
> Foco: Geolocalização, Localização Brasileira, Alta Performance
> Data: Outubro 2025

---

## 📑 ÍNDICE

1. [Visão Geral da Arquitetura](#visão-geral)
2. [Componentes do Sistema](#componentes)
3. [Banco de Dados & Geolocalização](#banco-dados)
4. [Sistema de Geolocalização](#geolocalização)
5. [Localização Brasileira](#localização-br)
6. [Cache & Performance (Redis)](#cache-redis)
7. [APIs & Serviços](#apis-servicos)
8. [Segurança & Multi-Tenancy](#segurança)
9. [Escalabilidade](#escalabilidade)
10. [Monitoramento & Observabilidade](#monitoramento)
11. [Deploy & Infraestrutura](#deploy)
12. [Stack Recomendado por Fase](#stack-recomendado)
13. [Análise Técnica Detalhada](#analise-tecnica)

---

## 🎯 VISÃO GERAL DA ARQUITETURA {#visão-geral}

### ⚠️ IMPORTANTE: Arquitetura Frontend/Backend Separados

**NÃO é um monolito!** O projeto é dividido em **DOIS repositórios/projetos independentes**:

```
┌─────────────────────────────────────────────────────────────────┐
│                    📦 PROJETO 1: FRONTEND                        │
│                    (Repositório Separado)                        │
├─────────────────────────────────────────────────────────────────┤
│  Tecnologias: React/Vue/Svelte + TypeScript                     │
│  Deploy: Vercel, Netlify, CloudFlare Pages (CDN Global)         │
│  Repositório: uailoop-frontend/                                 │
└─────────────────────────────────────────────────────────────────┘
                                 │
                                 │ HTTP REST API
                                 │ (JSON only)
                                 ▼
┌─────────────────────────────────────────────────────────────────┐
│                    📦 PROJETO 2: BACKEND                         │
│                    (Repositório Separado)                        │
├─────────────────────────────────────────────────────────────────┤
│  Tecnologias: FastAPI + PostgreSQL + Redis                      │
│  Deploy: Render, Railway, AWS, GCP                              │
│  Repositório: uailoop-backend/                                  │
└─────────────────────────────────────────────────────────────────┘
```

### Diagrama de Arquitetura de Alto Nível

```
┌─────────────────────────────────────────────────────────────────────────┐
│                          FRONTEND LAYER                                  │
│                     (Projeto/Repositório Separado)                       │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                           │
│  ┌─────────────────────────────┐    ┌────────────────────────────────┐ │
│  │   WEB APP (SPA)             │    │   MOBILE APP (Futuro)          │ │
│  │  ┌───────────────────────┐  │    │  ┌──────────────────────────┐ │ │
│  │  │  React/Vue/Svelte     │  │    │  │  React Native / Flutter  │ │ │
│  │  │  TypeScript           │  │    │  │  TypeScript/Dart         │ │ │
│  │  │  TailwindCSS          │  │    │  │                          │ │ │
│  │  │  React Query/SWR      │  │    │  │  Expo / Native           │ │ │
│  │  │  Zustand/Redux        │  │    │  │                          │ │ │
│  │  └───────────────────────┘  │    │  └──────────────────────────┘ │ │
│  │                             │    │                                │ │
│  │  Deploy: Vercel/Netlify    │    │  Deploy: App Store/Play Store │ │
│  │  CDN: Global (edge cache)  │    │                                │ │
│  └─────────────────────────────┘    └────────────────────────────────┘ │
│                                                                           │
│  Features:                                                                │
│  - Geolocalização (navigator.geolocation)                                │
│  - Interface PT-BR                                                        │
│  - PWA (offline first)                                                    │
│  - Responsivo (mobile-first)                                              │
│                                                                           │
└─────────────────────────┬───────────────────────────────────────────────┘
                          │
                          │ HTTPS REST API
                          │ JSON Request/Response
                          │ Authorization: Bearer <JWT>
                          │
                          ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                      CDN / WAF Layer (Opcional)                          │
├─────────────────────────────────────────────────────────────────────────┤
│  Cloudflare / AWS CloudFront                                             │
│  - DDoS Protection                                                       │
│  - Rate Limiting                                                         │
│  - SSL/TLS Termination                                                   │
└─────────────────────────┬───────────────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                        BACKEND API LAYER                                 │
│                    (Projeto/Repositório Separado)                        │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                           │
│  FastAPI (Async) - Python 3.12+ - API REST Pura (JSON Only)             │
│                                                                           │
│  Endpoints: /api/v1/*                                                    │
│  ┌──────────────────┬─────────────────────┬─────────────────────────┐   │
│  │  Auth Service    │  Seller Service     │  Customer Service       │   │
│  │  - POST /login   │  - GET /sellers     │  - GET /customers/me    │   │
│  │  - POST /refresh │  - POST /sellers    │  - PATCH /customers/me  │   │
│  ├──────────────────┼─────────────────────┼─────────────────────────┤   │
│  │  Product Svc     │  Subscription Svc   │  Payment Service        │   │
│  │  - GET /products │  - POST /subscribe  │  - POST /payments       │   │
│  │  - POST /product │  - DELETE /cancel   │  - GET /invoices        │   │
│  ├──────────────────┼─────────────────────┼─────────────────────────┤   │
│  │  Geo Service     │  Notification Svc   │  Analytics Service      │   │
│  │  - GET /nearby   │  - POST /notify     │  - GET /metrics         │   │
│  │  - GET /distance │  - GET /history     │  - POST /events         │   │
│  └──────────────────┴─────────────────────┴─────────────────────────┘   │
│                                                                           │
│  Middlewares: CORS | Rate Limit | Auth (JWT) | Security Headers          │
│                                                                           │
│  Deploy: Render, Railway, AWS EC2, GCP Cloud Run                         │
│                                                                           │
└────┬──────────────┬───────────────┬──────────────┬───────────────────────┘
     │              │               │              │
     ▼              ▼               ▼              ▼
┌──────────┐  ┌──────────┐  ┌────────────┐  ┌──────────────┐
│  Redis   │  │PostgreSQL│  │  RabbitMQ  │  │ External APIs│
│ (Upstash)│  │ + PostGIS│  │(CloudAMQP) │  ├──────────────┤
│          │  │          │  │            │  │ ViaCEP       │
│ Cache    │  │   ACID   │  │ Critical   │  │ Pagar.me     │
│ Session  │  │   Geo    │  │  Queues    │  │ Cloudinary   │
│ Rate Lmt │  │ (Render) │  │            │  │ Email/SMS    │
└────┬─────┘  └──────────┘  └─────┬──────┘  └──────────────┘
     │                             │
     └─────────────┬───────────────┘
                   │
                   ▼
            ┌──────────────┐
            │    Celery    │
            │   Workers    │
            │              │
            │ Broker: Mix  │
            │ - RabbitMQ   │
            │   (crítico)  │
            │ - Redis      │
            │   (simples)  │
            └──────────────┘
```

### Por Que Frontend e Backend Separados?

#### ✅ Vantagens

1. **Escalabilidade Independente**
   - Frontend: CDN global (edge caching)
   - Backend: Múltiplos servidores (load balancer)
   - Escale cada camada conforme necessidade

2. **Times Separados**
   - Frontend dev trabalha em paralelo com Backend dev
   - Releases independentes
   - Menor risco de conflitos

3. **Multi-Plataforma**
   - Mesma API para Web + Mobile + Desktop
   - Uma única fonte de verdade (backend)
   - Consistência entre plataformas

4. **Deploy Independente**
   - Atualizar frontend sem tocar backend
   - Rollback independente
   - CI/CD separado

5. **Performance**
   - Frontend servido via CDN (latência ~10ms)
   - Backend otimizado para processamento
   - Cache em múltiplos níveis

6. **Tecnologias Apropriadas**
   - Frontend: JavaScript/TypeScript (ecosystem rico)
   - Backend: Python (ML, geolocalização, processamento)

#### ⚠️ Trade-offs

1. **Complexidade Inicial**
   - Dois repositórios para gerenciar
   - Dois deploys separados
   - CORS configuration necessária

2. **Latência Extra**
   - Network call entre frontend e backend
   - Mitigado com cache e CDN

3. **Sincronização**
   - Contratos de API (OpenAPI/Swagger)
   - Versionamento de API (/api/v1, /api/v2)

### Comunicação Frontend ↔️ Backend

```typescript
// FRONTEND (React/Vue/Svelte)
// src/services/api.ts

const API_BASE_URL = process.env.VITE_API_URL || 'https://api.uailoop.com.br'

// Exemplo: Login
async function login(email: string, password: string) {
  const response = await fetch(`${API_BASE_URL}/api/v1/auth/login`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ email, password })
  })

  if (!response.ok) throw new Error('Login failed')

  return response.json() // { access_token, refresh_token, user }
}

// Exemplo: Buscar vendedores próximos
async function getNearbyLellers(lat: number, lng: number, radius: number = 10) {
  const token = localStorage.getItem('access_token')

  const response = await fetch(
    `${API_BASE_URL}/api/v1/sellers/nearby?lat=${lat}&lng=${lng}&radius=${radius}`,
    {
      headers: {
        'Authorization': `Bearer ${token}`
      }
    }
  )

  return response.json() // Seller[]
}
```

```python
# BACKEND (FastAPI)
# app/api/v1/endpoints/sellers.py

from fastapi import APIRouter, Depends
from app.core.auth import get_current_user

router = APIRouter()

@router.get("/sellers/nearby")
async def get_nearby_sellers(
    lat: float,
    lng: float,
    radius: float = 10.0,
    current_user = Depends(get_current_user)  # JWT validation
):
    """
    Retorna vendedores próximos (JSON only).
    Frontend renderiza a UI.
    """
    sellers = await geo_service.find_nearby_sellers(lat, lng, radius)

    return {
        "sellers": sellers,
        "total": len(sellers),
        "radius_km": radius
    }
```

### Princípios de Design

1. **API-First**: Backend expõe apenas JSON, nunca HTML
2. **Stateless**: Backend não mantém sessão (JWT em cada request)
3. **RESTful**: Endpoints seguem convenções REST
4. **Versioning**: `/api/v1/`, `/api/v2/` para backward compatibility
5. **CORS Configurado**: Frontend permitido via whitelist
6. **Async First**: Backend com I/O assíncrono (FastAPI async)
7. **Geo-Aware**: Geolocalização é parte central do sistema
8. **Brazil-Native**: Formatos, validações e integrações brasileiras
9. **Multi-Tenant**: Isolamento rigoroso de dados por seller
10. **Cache-Heavy**: Redis para performance e redução de carga no DB

---

## 🔧 COMPONENTES DO SISTEMA {#componentes}

### 1. Application Layer (FastAPI)

```python
# Stack Tecnológico
├── Python 3.12+
├── FastAPI 0.115+ (Async framework)
├── Uvicorn (ASGI server)
├── Pydantic 2.9+ (Validação & Serialização)
├── Python-Jose (JWT)
├── Passlib (Password hashing - bcrypt)
└── httpx (Async HTTP client)
```

**Responsabilidades:**
- API REST endpoints
- Validação de entrada
- Autenticação/Autorização
- Business logic
- Orquestração de serviços
- Rate limiting (in-memory/Redis)

### 2. Data Layer (PostgreSQL + PostGIS)

```python
├── PostgreSQL 16+
├── PostGIS 3.4+ (Extensão geoespacial)
├── SQLAlchemy 2.0+ (Async ORM)
├── Alembic (Migrations)
└── asyncpg (Driver async)
```

**Responsabilidades:**
- Armazenamento persistente
- ACID transactions
- Geolocalização (PostGIS)
- Full-text search (Brazilian Portuguese)
- Índices espaciais (GIST)

### 3. Cache Layer (Redis)

```python
├── Redis 7+
├── redis-py (Async driver)
└── redis-om (Object mapping)
```

**Responsabilidades:**
- Cache de queries frequentes
- Session storage
- Geo cache (sellers próximos)
- Rate limiting
- Pub/Sub (notificações real-time)
- Lock distribuído

### 4. Background Tasks (Celery/ARQ)

```python
├── Celery 5+ (Task queue)
├── Redis (Broker)
└── Flower (Monitoring)
```

**Responsabilidades:**
- Processamento assíncrono
- Notificações (email/SMS/push)
- Webhooks de pagamento
- Geração de relatórios
- Limpeza de dados
- Cálculo de comissões

### 5. Storage (S3/Cloudinary)

**Responsabilidades:**
- Imagens de produtos
- Logos de sellers
- Documentos (contratos, notas fiscais)
- Backups

### 6. External Services

- **ViaCEP**: Lookup de CEP → Endereço + Coordenadas
- **Stripe/Asaas**: Pagamentos recorrentes
- **Cloudinary**: CDN de imagens
- **SendGrid/AWS SES**: Email transacional
- **Twilio**: SMS/WhatsApp
- **Google Maps API**: Geocoding (fallback)

---

## 🗄️ BANCO DE DADOS & GEOLOCALIZAÇÃO {#banco-dados}

### PostgreSQL com PostGIS

**Por que PostGIS?**
- Tipos de dados geoespaciais nativos (POINT, POLYGON)
- Índices espaciais (GIST) para queries rápidas
- Funções de distância (ST_Distance, ST_DWithin)
- Cálculo de raio de entrega
- Suporte a coordenadas geográficas (lat/lng)

### Extensões PostgreSQL

```sql
-- Habilitar extensões
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";      -- UUID generation
CREATE EXTENSION IF NOT EXISTS "postgis";         -- Geospatial data
CREATE EXTENSION IF NOT EXISTS "pg_trgm";         -- Trigram search (fuzzy)
CREATE EXTENSION IF NOT EXISTS "unaccent";        -- Remove acentos para busca
CREATE EXTENSION IF NOT EXISTS "btree_gist";      -- Índices compostos com geo
```

### Schema do Banco - Versão com Geolocalização

#### 1. Tabela `users` - Autenticação

```sql
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL CHECK (role IN ('customer', 'seller', 'admin')),
    is_active BOOLEAN DEFAULT TRUE,
    email_verified BOOLEAN DEFAULT FALSE,

    -- Metadata
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
```

#### 2. Tabela `sellers` - Com Geolocalização

```sql
CREATE TABLE sellers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,

    -- Identificação Brasileira
    business_document VARCHAR(20) UNIQUE NOT NULL, -- CPF (11 dígitos) ou CNPJ (14 caracteres, alfanumérico a partir de 2026)
    business_name VARCHAR(255) NOT NULL,
    slug VARCHAR(100) UNIQUE NOT NULL,

    -- Detalhes
    description TEXT,
    category VARCHAR(50),
    logo_url TEXT,
    banner_url TEXT,

    -- Contato Brasileiro
    phone VARCHAR(20),              -- (XX) XXXXX-XXXX
    whatsapp VARCHAR(20),            -- Mesmo formato

    -- Endereço Estruturado (JSONB)
    address JSONB NOT NULL,
    /* Estrutura do address:
    {
        "cep": "30110-000",
        "logradouro": "Rua da Bahia",
        "numero": "1234",
        "complemento": "Sala 501",
        "bairro": "Centro",
        "cidade": "Belo Horizonte",
        "estado": "MG",
        "pais": "BR"
    }
    */

    -- GEOLOCALIZAÇÃO (PostGIS)
    location GEOGRAPHY(POINT, 4326),  -- SRID 4326 = WGS84 (GPS)
    delivery_radius_km DECIMAL(5,2) DEFAULT 10.00,  -- Raio de entrega

    -- Business Logic
    plan_type VARCHAR(20) DEFAULT 'free',
    commission_rate DECIMAL(5,2) DEFAULT 8.00,
    status VARCHAR(20) DEFAULT 'pending',

    -- Timezone Brasileiro
    timezone VARCHAR(50) DEFAULT 'America/Sao_Paulo',

    -- Metadata
    approved_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Índices normais
CREATE INDEX idx_sellers_document ON sellers(business_document);
CREATE INDEX idx_sellers_slug ON sellers(slug);
CREATE INDEX idx_sellers_status ON sellers(status);
CREATE INDEX idx_sellers_category ON sellers(category);

-- ÍNDICE ESPACIAL (GIST) - CRÍTICO PARA PERFORMANCE!
CREATE INDEX idx_sellers_location ON sellers USING GIST(location);

-- Índice composto para busca geo + categoria
CREATE INDEX idx_sellers_location_category ON sellers USING GIST(location, category);

-- Índice para busca no endereço (JSONB)
CREATE INDEX idx_sellers_address_cep ON sellers USING GIN ((address->'cep'));
CREATE INDEX idx_sellers_address_cidade ON sellers USING GIN ((address->'cidade'));
```

#### 3. Tabela `customers` - Com Geolocalização

```sql
CREATE TABLE customers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,

    -- Identificação Brasileira
    name VARCHAR(255) NOT NULL,
    cpf VARCHAR(11),  -- Apenas números

    -- Contato Brasileiro
    phone VARCHAR(20) NOT NULL,
    whatsapp VARCHAR(20),

    -- Endereço de Entrega (JSONB - pode ter múltiplos)
    addresses JSONB NOT NULL DEFAULT '[]'::jsonb,
    /* Estrutura:
    [
        {
            "id": "addr-1",
            "label": "Casa",
            "cep": "30110-000",
            "logradouro": "Rua da Bahia",
            "numero": "1234",
            "complemento": "Apto 301",
            "bairro": "Centro",
            "cidade": "Belo Horizonte",
            "estado": "MG",
            "location": {"lat": -19.9167, "lng": -43.9345},
            "is_default": true
        }
    ]
    */

    -- GEOLOCALIZAÇÃO principal (endereço padrão)
    primary_location GEOGRAPHY(POINT, 4326),

    -- Preferências
    preferred_categories JSONB DEFAULT '[]'::jsonb,  -- ['alimentos', 'pet']

    -- Metadata
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_customers_user_id ON customers(user_id);
CREATE INDEX idx_customers_cpf ON customers(cpf);
CREATE INDEX idx_customers_phone ON customers(phone);

-- ÍNDICE ESPACIAL
CREATE INDEX idx_customers_primary_location ON customers USING GIST(primary_location);

-- Índice para busca de CEP nos endereços
CREATE INDEX idx_customers_addresses ON customers USING GIN (addresses);
```

#### 4. Tabela `products` - Com SKU

```sql
CREATE TABLE products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    seller_id UUID REFERENCES sellers(id) ON DELETE CASCADE NOT NULL,

    -- Identificação
    sku VARCHAR(50) UNIQUE NOT NULL,  -- Auto-gerado: SELLER123-PROD-001
    name VARCHAR(255) NOT NULL,
    slug VARCHAR(255),

    -- Detalhes
    description TEXT,
    category VARCHAR(50),

    -- Pricing (em centavos para evitar problemas de float)
    base_price_cents INTEGER NOT NULL,  -- R$ 45,90 = 4590 centavos
    compare_at_price_cents INTEGER,     -- Preço "de"

    -- Media
    image_url TEXT,
    images JSONB DEFAULT '[]'::jsonb,  -- Array de URLs

    -- Inventory
    track_inventory BOOLEAN DEFAULT FALSE,
    stock_quantity INTEGER,

    -- Metadata
    unit VARCHAR(20),  -- 'kg', 'un', 'l', etc.
    weight_grams INTEGER,  -- Para cálculo de frete

    -- Status
    is_active BOOLEAN DEFAULT TRUE,

    -- Metadata extra
    metadata JSONB DEFAULT '{}'::jsonb,

    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_products_seller_id ON products(seller_id);
CREATE INDEX idx_products_sku ON products(sku);
CREATE INDEX idx_products_category ON products(category);
CREATE INDEX idx_products_is_active ON products(is_active);
CREATE INDEX idx_products_name_trgm ON products USING GIN (name gin_trgm_ops);
```

#### 5. Tabela `subscription_plans`

```sql
CREATE TABLE subscription_plans (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    product_id UUID REFERENCES products(id) ON DELETE CASCADE NOT NULL,

    -- Identificação
    name VARCHAR(100) NOT NULL,
    description TEXT,

    -- Recorrência
    frequency VARCHAR(20) NOT NULL CHECK (frequency IN ('daily', 'weekly', 'biweekly', 'monthly', 'quarterly', 'yearly')),
    interval_days INTEGER NOT NULL,

    -- Pricing (centavos)
    price_cents INTEGER NOT NULL,
    discount_percentage DECIMAL(5,2) DEFAULT 0,

    -- Features
    features JSONB DEFAULT '[]'::jsonb,

    -- Status
    is_active BOOLEAN DEFAULT TRUE,

    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_subscription_plans_product_id ON subscription_plans(product_id);
CREATE INDEX idx_subscription_plans_frequency ON subscription_plans(frequency);
```

#### 6. Tabela `subscriptions`

```sql
CREATE TABLE subscriptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID REFERENCES customers(id) ON DELETE CASCADE NOT NULL,
    plan_id UUID REFERENCES subscription_plans(id) NOT NULL,

    -- Endereço de entrega (do customer.addresses)
    delivery_address_id VARCHAR(50) NOT NULL,  -- Reference to address in JSONB
    delivery_location GEOGRAPHY(POINT, 4326),  -- Cache para queries rápidas

    -- Status
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'paused', 'cancelled', 'expired')),

    -- Datas (em timezone do seller)
    start_date DATE NOT NULL,
    next_billing_date DATE NOT NULL,
    next_delivery_date DATE,

    -- Preferências de entrega
    delivery_time_preference VARCHAR(50),  -- 'morning', 'afternoon', 'evening'
    delivery_notes TEXT,

    -- Cancelamento
    paused_at TIMESTAMPTZ,
    cancelled_at TIMESTAMPTZ,
    cancellation_reason TEXT,

    -- Metadata
    metadata JSONB DEFAULT '{}'::jsonb,

    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_subscriptions_customer_id ON subscriptions(customer_id);
CREATE INDEX idx_subscriptions_plan_id ON subscriptions(plan_id);
CREATE INDEX idx_subscriptions_status ON subscriptions(status);
CREATE INDEX idx_subscriptions_next_billing_date ON subscriptions(next_billing_date);
CREATE INDEX idx_subscriptions_next_delivery_date ON subscriptions(next_delivery_date);

-- ÍNDICE ESPACIAL para delivery location
CREATE INDEX idx_subscriptions_delivery_location ON subscriptions USING GIST(delivery_location);
```

#### 7. Tabela `payments`

```sql
CREATE TABLE payments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    subscription_id UUID REFERENCES subscriptions(id) ON DELETE CASCADE NOT NULL,

    -- Valores (em centavos)
    amount_cents INTEGER NOT NULL,
    platform_fee_cents INTEGER NOT NULL,
    seller_amount_cents INTEGER NOT NULL,

    -- Status
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'paid', 'failed', 'refunded', 'disputed')),

    -- Método de Pagamento Brasileiro
    payment_method VARCHAR(20) CHECK (payment_method IN ('credit_card', 'debit_card', 'pix', 'boleto')),

    -- Gateway
    gateway VARCHAR(50),  -- 'stripe', 'asaas', 'mercadopago'
    gateway_payment_id VARCHAR(255),
    gateway_customer_id VARCHAR(255),

    -- Dados do PIX (se aplicável)
    pix_qr_code TEXT,
    pix_qr_code_url TEXT,
    pix_expiration TIMESTAMPTZ,

    -- Boleto (se aplicável)
    boleto_url TEXT,
    boleto_barcode VARCHAR(47),
    boleto_expiration_date DATE,

    -- Datas
    paid_at TIMESTAMPTZ,
    refunded_at TIMESTAMPTZ,

    -- Metadata
    metadata JSONB DEFAULT '{}'::jsonb,

    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_payments_subscription_id ON payments(subscription_id);
CREATE INDEX idx_payments_status ON payments(status);
CREATE INDEX idx_payments_gateway_payment_id ON payments(gateway_payment_id);
CREATE INDEX idx_payments_paid_at ON payments(paid_at);
CREATE INDEX idx_payments_payment_method ON payments(payment_method);
```

#### 8. Tabela `deliveries`

```sql
CREATE TABLE deliveries (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    subscription_id UUID REFERENCES subscriptions(id) ON DELETE CASCADE NOT NULL,

    -- Datas
    scheduled_date DATE NOT NULL,
    scheduled_time VARCHAR(20),  -- 'morning', 'afternoon', 'evening'
    delivered_at TIMESTAMPTZ,

    -- Status
    status VARCHAR(20) DEFAULT 'scheduled' CHECK (status IN (
        'scheduled', 'preparing', 'ready', 'in_transit', 'delivered', 'failed', 'cancelled'
    )),

    -- Tracking
    tracking_code VARCHAR(100),
    delivery_method VARCHAR(50),  -- 'own_delivery', 'motoboy', 'correios', 'pickup'

    -- Driver info (se own_delivery)
    driver_name VARCHAR(255),
    driver_phone VARCHAR(20),

    -- Geolocalização em tempo real
    current_location GEOGRAPHY(POINT, 4326),  -- Atualizado em tempo real

    -- Notas
    notes TEXT,
    customer_notes TEXT,

    -- Proof of Delivery
    signature_url TEXT,
    photo_url TEXT,
    recipient_name VARCHAR(255),

    -- Ratings
    customer_rating INTEGER CHECK (customer_rating BETWEEN 1 AND 5),
    customer_feedback TEXT,

    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_deliveries_subscription_id ON deliveries(subscription_id);
CREATE INDEX idx_deliveries_scheduled_date ON deliveries(scheduled_date);
CREATE INDEX idx_deliveries_status ON deliveries(status);

-- ÍNDICE ESPACIAL para tracking
CREATE INDEX idx_deliveries_current_location ON deliveries USING GIST(current_location);
```

#### 9. Tabela `cep_cache` - Cache de CEPs consultados

```sql
CREATE TABLE cep_cache (
    cep VARCHAR(8) PRIMARY KEY,  -- Apenas números

    -- Dados do ViaCEP
    logradouro VARCHAR(255),
    complemento VARCHAR(255),
    bairro VARCHAR(100),
    cidade VARCHAR(100),
    estado VARCHAR(2),

    -- Coordenadas (obtidas via geocoding)
    location GEOGRAPHY(POINT, 4326),

    -- Metadata
    source VARCHAR(50) DEFAULT 'viacep',  -- 'viacep', 'google', 'manual'
    is_valid BOOLEAN DEFAULT TRUE,

    -- Cache control
    cached_at TIMESTAMPTZ DEFAULT NOW(),
    expires_at TIMESTAMPTZ DEFAULT (NOW() + INTERVAL '90 days')
);

CREATE INDEX idx_cep_cache_location ON cep_cache USING GIST(location);
CREATE INDEX idx_cep_cache_expires_at ON cep_cache(expires_at);
```

### Funções PostgreSQL para Geolocalização

```sql
-- Função para criar POINT a partir de lat/lng
CREATE OR REPLACE FUNCTION make_point(lat DOUBLE PRECISION, lng DOUBLE PRECISION)
RETURNS GEOGRAPHY AS $$
BEGIN
    RETURN ST_SetSRID(ST_MakePoint(lng, lat), 4326)::geography;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- Função para calcular distância em km
CREATE OR REPLACE FUNCTION distance_km(
    point1 GEOGRAPHY,
    point2 GEOGRAPHY
) RETURNS NUMERIC AS $$
BEGIN
    RETURN ROUND((ST_Distance(point1, point2) / 1000)::NUMERIC, 2);
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- Função para buscar sellers próximos
CREATE OR REPLACE FUNCTION find_nearby_sellers(
    customer_lat DOUBLE PRECISION,
    customer_lng DOUBLE PRECISION,
    radius_km DOUBLE PRECISION DEFAULT 10.0,
    category_filter VARCHAR DEFAULT NULL
)
RETURNS TABLE (
    seller_id UUID,
    business_name VARCHAR,
    category VARCHAR,
    distance_km NUMERIC,
    within_delivery_radius BOOLEAN
) AS $$
DECLARE
    customer_location GEOGRAPHY;
BEGIN
    customer_location := make_point(customer_lat, customer_lng);

    RETURN QUERY
    SELECT
        s.id,
        s.business_name,
        s.category,
        distance_km(s.location, customer_location) AS distance_km,
        (distance_km(s.location, customer_location) <= s.delivery_radius_km) AS within_delivery_radius
    FROM sellers s
    WHERE
        s.status = 'active'
        AND s.location IS NOT NULL
        AND ST_DWithin(s.location, customer_location, radius_km * 1000)  -- metros
        AND (category_filter IS NULL OR s.category = category_filter)
    ORDER BY s.location <-> customer_location;  -- Ordem por distância
END;
$$ LANGUAGE plpgsql;

-- Função para auto-gerar SKU
CREATE OR REPLACE FUNCTION generate_sku(seller_slug TEXT, product_name TEXT)
RETURNS TEXT AS $$
DECLARE
    base_sku TEXT;
    counter INTEGER := 1;
    final_sku TEXT;
BEGIN
    base_sku := UPPER(
        REGEXP_REPLACE(seller_slug, '[^a-zA-Z0-9]', '', 'g')
    ) || '-' ||
    UPPER(
        REGEXP_REPLACE(LEFT(product_name, 10), '[^a-zA-Z0-9]', '', 'g')
    );

    LOOP
        final_sku := base_sku || '-' || LPAD(counter::TEXT, 3, '0');
        EXIT WHEN NOT EXISTS (SELECT 1 FROM products WHERE sku = final_sku);
        counter := counter + 1;
    END LOOP;

    RETURN final_sku;
END;
$$ LANGUAGE plpgsql;

-- Trigger para auto-gerar SKU
CREATE OR REPLACE FUNCTION set_product_sku()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.sku IS NULL OR NEW.sku = '' THEN
        NEW.sku := generate_sku(
            (SELECT slug FROM sellers WHERE id = NEW.seller_id),
            NEW.name
        );
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_set_product_sku
    BEFORE INSERT ON products
    FOR EACH ROW
    EXECUTE FUNCTION set_product_sku();
```

---

## 🌍 SISTEMA DE GEOLOCALIZAÇÃO {#geolocalização}

### Fluxo de Geolocalização

```
┌─────────────────────────────────────────────────────────────────┐
│                    CUSTOMER SEARCH FLOW                          │
└─────────────────────────────────────────────────────────────────┘

1. Customer acessa homepage
   ↓
2. Sistema detecta localização (browser geolocation API)
   ↓
3. Customer pode também inserir CEP manualmente
   ↓
4. Backend recebe: CEP ou (lat, lng)
   ↓
5. Se CEP:
   a) Busca em cep_cache
   b) Se não existe: chama ViaCEP API
   c) Geocode para obter coordenadas
   d) Salva em cep_cache
   ↓
6. Com coordenadas, executa query PostGIS:
   - find_nearby_sellers(lat, lng, radius, category)
   - Retorna sellers ordenados por distância
   ↓
7. Cache resultado no Redis (5 min)
   - Key: geo:sellers:{lat}:{lng}:{radius}:{category}
   ↓
8. Retorna JSON com sellers próximos
```

### Service Layer - Geolocalização

```python
# app/services/geo_service.py
from typing import Optional, List, Tuple
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import text
import httpx
from redis.asyncio import Redis
import json

from app.core.config import settings
from app.schemas.geo import NearbySellerResponse, CEPResponse

class GeoService:
    def __init__(self, db: AsyncSession, redis: Redis):
        self.db = db
        self.redis = redis
        self.viacep_base_url = "https://viacep.com.br/ws"

    async def lookup_cep(self, cep: str) -> Optional[CEPResponse]:
        """
        Busca informações de um CEP.
        1. Tenta cache local (PostgreSQL)
        2. Se não existe, consulta ViaCEP
        3. Faz geocoding para obter coordenadas
        4. Salva no cache
        """
        # Remove formatação
        clean_cep = cep.replace("-", "").replace(".", "")

        # Tenta cache PostgreSQL
        cache_query = text("""
            SELECT cep, logradouro, complemento, bairro, cidade, estado,
                   ST_Y(location::geometry) as lat,
                   ST_X(location::geometry) as lng
            FROM cep_cache
            WHERE cep = :cep AND expires_at > NOW()
        """)
        result = await self.db.execute(cache_query, {"cep": clean_cep})
        row = result.fetchone()

        if row:
            return CEPResponse(
                cep=row.cep,
                logradouro=row.logradouro,
                complemento=row.complemento,
                bairro=row.bairro,
                cidade=row.cidade,
                estado=row.estado,
                lat=row.lat,
                lng=row.lng
            )

        # Consulta ViaCEP
        async with httpx.AsyncClient() as client:
            response = await client.get(f"{self.viacep_base_url}/{clean_cep}/json/")
            if response.status_code != 200:
                return None

            data = response.json()
            if data.get("erro"):
                return None

        # Geocode para obter coordenadas
        lat, lng = await self._geocode_address(
            f"{data.get('logradouro', '')}, {data.get('bairro', '')}, "
            f"{data.get('localidade', '')}, {data.get('uf', '')}"
        )

        if lat and lng:
            # Salva no cache
            insert_query = text("""
                INSERT INTO cep_cache (cep, logradouro, complemento, bairro, cidade, estado, location)
                VALUES (:cep, :logradouro, :complemento, :bairro, :cidade, :estado,
                        ST_SetSRID(ST_MakePoint(:lng, :lat), 4326)::geography)
                ON CONFLICT (cep) DO UPDATE SET
                    cached_at = NOW(),
                    expires_at = NOW() + INTERVAL '90 days'
            """)
            await self.db.execute(insert_query, {
                "cep": clean_cep,
                "logradouro": data.get("logradouro", ""),
                "complemento": data.get("complemento", ""),
                "bairro": data.get("bairro", ""),
                "cidade": data.get("localidade", ""),
                "estado": data.get("uf", ""),
                "lat": lat,
                "lng": lng
            })
            await self.db.commit()

        return CEPResponse(
            cep=clean_cep,
            logradouro=data.get("logradouro", ""),
            complemento=data.get("complemento", ""),
            bairro=data.get("bairro", ""),
            cidade=data.get("localidade", ""),
            estado=data.get("uf", ""),
            lat=lat,
            lng=lng
        )

    async def _geocode_address(self, address: str) -> Tuple[Optional[float], Optional[float]]:
        """
        Geocode um endereço para obter coordenadas.
        Pode usar Google Maps Geocoding API, Nominatim, ou outro serviço.
        """
        # Implementação simplificada - usar API real em produção
        # Exemplo com Nominatim (OpenStreetMap)
        async with httpx.AsyncClient() as client:
            response = await client.get(
                "https://nominatim.openstreetmap.org/search",
                params={
                    "q": address,
                    "format": "json",
                    "limit": 1,
                    "countrycodes": "br"
                },
                headers={"User-Agent": "UaiLoop/1.0"}
            )

            if response.status_code == 200:
                data = response.json()
                if data:
                    return float(data[0]["lat"]), float(data[0]["lon"])

        return None, None

    async def find_nearby_sellers(
        self,
        lat: float,
        lng: float,
        radius_km: float = 10.0,
        category: Optional[str] = None,
        use_cache: bool = True
    ) -> List[NearbySellerResponse]:
        """
        Busca sellers próximos usando PostGIS.
        """
        # Tenta cache Redis
        cache_key = f"geo:sellers:{lat}:{lng}:{radius_km}:{category or 'all'}"

        if use_cache:
            cached = await self.redis.get(cache_key)
            if cached:
                return [NearbySellerResponse(**s) for s in json.loads(cached)]

        # Query PostGIS
        query = text("""
            SELECT * FROM find_nearby_sellers(:lat, :lng, :radius, :category)
        """)

        result = await self.db.execute(query, {
            "lat": lat,
            "lng": lng,
            "radius": radius_km,
            "category": category
        })

        rows = result.fetchall()
        sellers = [
            NearbySellerResponse(
                seller_id=str(row.seller_id),
                business_name=row.business_name,
                category=row.category,
                distance_km=float(row.distance_km),
                within_delivery_radius=row.within_delivery_radius
            )
            for row in rows
        ]

        # Salva no cache (5 minutos)
        await self.redis.setex(
            cache_key,
            300,  # 5 minutos
            json.dumps([s.dict() for s in sellers])
        )

        return sellers

    async def calculate_delivery_fee(
        self,
        seller_id: str,
        customer_lat: float,
        customer_lng: float
    ) -> float:
        """
        Calcula taxa de entrega baseada na distância.
        """
        query = text("""
            SELECT
                distance_km(
                    location,
                    ST_SetSRID(ST_MakePoint(:lng, :lat), 4326)::geography
                ) as distance
            FROM sellers
            WHERE id = :seller_id
        """)

        result = await self.db.execute(query, {
            "seller_id": seller_id,
            "lat": customer_lat,
            "lng": customer_lng
        })
        row = result.fetchone()

        if not row:
            return 0.0

        distance = float(row.distance)

        # Lógica de precificação
        if distance <= 3:
            return 0.0  # Frete grátis até 3km
        elif distance <= 5:
            return 5.00  # R$ 5,00 até 5km
        elif distance <= 10:
            return 8.00  # R$ 8,00 até 10km
        else:
            return 12.00  # R$ 12,00 acima de 10km
```

### API Endpoints - Geolocalização

```python
# app/api/v1/endpoints/geo.py
from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.ext.asyncio import AsyncSession
from redis.asyncio import Redis
from typing import Optional, List

from app.api.deps import get_db, get_redis
from app.services.geo_service import GeoService
from app.schemas.geo import (
    NearbySellerResponse,
    CEPResponse,
    GeoSearchRequest,
    DeliveryFeeResponse
)

router = APIRouter()

@router.get("/cep/{cep}", response_model=CEPResponse)
async def lookup_cep(
    cep: str,
    db: AsyncSession = Depends(get_db),
    redis: Redis = Depends(get_redis)
):
    """
    Busca informações de um CEP brasileiro.
    Retorna endereço + coordenadas.
    """
    service = GeoService(db, redis)
    result = await service.lookup_cep(cep)

    if not result:
        raise HTTPException(status_code=404, detail="CEP não encontrado")

    return result

@router.get("/sellers/nearby", response_model=List[NearbySellerResponse])
async def find_nearby_sellers(
    lat: float = Query(..., description="Latitude"),
    lng: float = Query(..., description="Longitude"),
    radius_km: float = Query(10.0, description="Raio de busca em km"),
    category: Optional[str] = Query(None, description="Categoria de sellers"),
    db: AsyncSession = Depends(get_db),
    redis: Redis = Depends(get_redis)
):
    """
    Busca sellers próximos à localização informada.
    Ordena por distância.
    """
    service = GeoService(db, redis)
    return await service.find_nearby_sellers(lat, lng, radius_km, category)

@router.get("/delivery-fee", response_model=DeliveryFeeResponse)
async def calculate_delivery_fee(
    seller_id: str = Query(...),
    lat: float = Query(...),
    lng: float = Query(...),
    db: AsyncSession = Depends(get_db),
    redis: Redis = Depends(get_redis)
):
    """
    Calcula taxa de entrega baseada na distância.
    """
    service = GeoService(db, redis)
    fee = await service.calculate_delivery_fee(seller_id, lat, lng)

    return DeliveryFeeResponse(
        seller_id=seller_id,
        delivery_fee_cents=int(fee * 100),
        currency="BRL"
    )
```

---

## 🇧🇷 LOCALIZAÇÃO BRASILEIRA {#localização-br}

### Configurações Brasileiras

```python
# app/core/config.py
from pydantic_settings import BaseSettings
from typing import Literal

class Settings(BaseSettings):
    # App
    APP_NAME: str = "UaiLoop"
    APP_VERSION: str = "1.0.0"

    # Localização
    DEFAULT_TIMEZONE: str = "America/Sao_Paulo"
    DEFAULT_LOCALE: str = "pt_BR"
    DEFAULT_CURRENCY: str = "BRL"
    CURRENCY_SYMBOL: str = "R$"

    # Formatos Brasileiros
    DATE_FORMAT: str = "%d/%m/%Y"
    DATETIME_FORMAT: str = "%d/%m/%Y %H:%M:%S"
    DECIMAL_SEPARATOR: str = ","
    THOUSANDS_SEPARATOR: str = "."

    # Validações
    CPF_LENGTH: int = 11
    CNPJ_LENGTH: int = 14
    CEP_LENGTH: int = 8
    PHONE_REGEX: str = r"^\(\d{2}\)\s?\d{4,5}-\d{4}$"

    # Database
    DATABASE_URL: str

    # Redis
    REDIS_URL: str = "redis://localhost:6379/0"

    # APIs Brasileiras
    VIACEP_API_URL: str = "https://viacep.com.br/ws"

    class Config:
        env_file = ".env"

settings = Settings()
```

### Validadores Brasileiros

```python
# app/utils/validators.py
import re
from typing import Optional

def validate_cpf(cpf: str) -> bool:
    """
    Valida CPF brasileiro.
    """
    cpf = re.sub(r'[^0-9]', '', cpf)

    if len(cpf) != 11:
        return False

    if cpf == cpf[0] * 11:  # 111.111.111-11 é inválido
        return False

    # Calcula primeiro dígito verificador
    sum_digits = sum(int(cpf[i]) * (10 - i) for i in range(9))
    digit1 = 11 - (sum_digits % 11)
    if digit1 >= 10:
        digit1 = 0

    if int(cpf[9]) != digit1:
        return False

    # Calcula segundo dígito verificador
    sum_digits = sum(int(cpf[i]) * (11 - i) for i in range(10))
    digit2 = 11 - (sum_digits % 11)
    if digit2 >= 10:
        digit2 = 0

    return int(cpf[10]) == digit2

def validate_cnpj(cnpj: str) -> bool:
    """
    Valida CNPJ brasileiro (formato numérico legado).

    ⚠️ IMPORTANTE: A partir de 2026, CNPJs serão alfanuméricos.
    Para implementação completa com suporte a ambos os formatos,
    consulte: BR_CNPJ_2026.md

    Esta função valida apenas CNPJs numéricos (formato legado).
    """
    cnpj = re.sub(r'[^0-9]', '', cnpj)

    if len(cnpj) != 14:
        return False

    if cnpj == cnpj[0] * 14:
        return False

    # Calcula primeiro dígito verificador
    weights = [5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2]
    sum_digits = sum(int(cnpj[i]) * weights[i] for i in range(12))
    digit1 = 11 - (sum_digits % 11)
    if digit1 >= 10:
        digit1 = 0

    if int(cnpj[12]) != digit1:
        return False

    # Calcula segundo dígito verificador
    weights = [6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2]
    sum_digits = sum(int(cnpj[i]) * weights[i] for i in range(13))
    digit2 = 11 - (sum_digits % 11)
    if digit2 >= 10:
        digit2 = 0

    return int(cnpj[13]) == digit2

def validate_cep(cep: str) -> bool:
    """
    Valida formato de CEP brasileiro.
    """
    cep = re.sub(r'[^0-9]', '', cep)
    return len(cep) == 8 and cep.isdigit()

def validate_phone(phone: str) -> bool:
    """
    Valida telefone brasileiro: (XX) XXXXX-XXXX ou (XX) XXXX-XXXX
    """
    pattern = r'^\(\d{2}\)\s?\d{4,5}-\d{4}$'
    return bool(re.match(pattern, phone))

def format_cpf(cpf: str) -> str:
    """
    Formata CPF: 12345678901 -> 123.456.789-01
    """
    cpf = re.sub(r'[^0-9]', '', cpf)
    return f"{cpf[:3]}.{cpf[3:6]}.{cpf[6:9]}-{cpf[9:]}"

def format_cnpj(cnpj: str) -> str:
    """
    Formata CNPJ: 12345678000190 -> 12.345.678/0001-90

    ⚠️ IMPORTANTE: A partir de 2026, CNPJs serão alfanuméricos.
    Esta função aceita apenas formato numérico.
    Consulte: BR_CNPJ_2026.md para implementação completa.
    """
    cnpj = re.sub(r'[^0-9]', '', cnpj)
    return f"{cnpj[:2]}.{cnpj[2:5]}.{cnpj[5:8]}/{cnpj[8:12]}-{cnpj[12:]}"

def format_cep(cep: str) -> str:
    """
    Formata CEP: 30110000 -> 30110-000
    """
    cep = re.sub(r'[^0-9]', '', cep)
    return f"{cep[:5]}-{cep[5:]}"

def format_phone(phone: str) -> str:
    """
    Formata telefone: 31987654321 -> (31) 98765-4321
    """
    phone = re.sub(r'[^0-9]', '', phone)
    if len(phone) == 11:
        return f"({phone[:2]}) {phone[2:7]}-{phone[7:]}"
    elif len(phone) == 10:
        return f"({phone[:2]}) {phone[2:6]}-{phone[6:]}"
    return phone

def format_currency(value_cents: int) -> str:
    """
    Formata valor em centavos para formato brasileiro.
    4590 centavos -> R$ 45,90
    """
    value = value_cents / 100
    return f"R$ {value:,.2f}".replace(",", "X").replace(".", ",").replace("X", ".")
```

### Schemas com Validação Brasileira

```python
# app/schemas/br_types.py
from pydantic import BaseModel, Field, field_validator
from typing import Literal
from app.utils.validators import (
    validate_cpf, validate_cnpj, validate_cep, validate_phone,
    format_cpf, format_cnpj, format_cep, format_phone
)

class BrazilianDocument(BaseModel):
    """CPF ou CNPJ"""
    document: str = Field(..., min_length=11, max_length=14)
    document_type: Literal["CPF", "CNPJ"]

    @field_validator("document")
    @classmethod
    def validate_document(cls, v: str, info) -> str:
        # Remove formatação
        clean = ''.join(filter(str.isdigit, v))

        document_type = info.data.get("document_type")

        if document_type == "CPF":
            if not validate_cpf(clean):
                raise ValueError("CPF inválido")
        elif document_type == "CNPJ":
            if not validate_cnpj(clean):
                raise ValueError("CNPJ inválido")

        return clean

    def formatted(self) -> str:
        """Retorna documento formatado"""
        if self.document_type == "CPF":
            return format_cpf(self.document)
        return format_cnpj(self.document)

class BrazilianPhone(BaseModel):
    """Telefone brasileiro"""
    phone: str = Field(..., min_length=10, max_length=11)

    @field_validator("phone")
    @classmethod
    def validate_phone_number(cls, v: str) -> str:
        clean = ''.join(filter(str.isdigit, v))
        if len(clean) not in (10, 11):
            raise ValueError("Telefone inválido")
        return clean

    def formatted(self) -> str:
        return format_phone(self.phone)

class BrazilianCEP(BaseModel):
    """CEP brasileiro"""
    cep: str = Field(..., min_length=8, max_length=8)

    @field_validator("cep")
    @classmethod
    def validate_cep_format(cls, v: str) -> str:
        clean = ''.join(filter(str.isdigit, v))
        if not validate_cep(clean):
            raise ValueError("CEP inválido")
        return clean

    def formatted(self) -> str:
        return format_cep(self.cep)

class BrazilianAddress(BaseModel):
    """Endereço brasileiro completo"""
    cep: str = Field(..., min_length=8, max_length=8)
    logradouro: str = Field(..., min_length=3, max_length=255)
    numero: str = Field(..., min_length=1, max_length=10)
    complemento: str | None = None
    bairro: str = Field(..., min_length=2, max_length=100)
    cidade: str = Field(..., min_length=2, max_length=100)
    estado: str = Field(..., min_length=2, max_length=2)
    pais: str = Field(default="BR", min_length=2, max_length=2)

    @field_validator("cep")
    @classmethod
    def validate_cep_format(cls, v: str) -> str:
        clean = ''.join(filter(str.isdigit, v))
        if not validate_cep(clean):
            raise ValueError("CEP inválido")
        return clean

    @field_validator("estado")
    @classmethod
    def validate_estado(cls, v: str) -> str:
        estados_validos = [
            "AC", "AL", "AP", "AM", "BA", "CE", "DF", "ES", "GO", "MA",
            "MT", "MS", "MG", "PA", "PB", "PR", "PE", "PI", "RJ", "RN",
            "RS", "RO", "RR", "SC", "SP", "SE", "TO"
        ]
        v_upper = v.upper()
        if v_upper not in estados_validos:
            raise ValueError(f"Estado inválido: {v}")
        return v_upper

class Money(BaseModel):
    """Valor monetário em centavos (evita problemas de float)"""
    amount_cents: int = Field(..., ge=0)
    currency: Literal["BRL"] = "BRL"

    @property
    def amount_reais(self) -> float:
        """Retorna valor em reais"""
        return self.amount_cents / 100

    def formatted(self) -> str:
        """Retorna valor formatado: R$ 45,90"""
        value = self.amount_cents / 100
        return f"R$ {value:,.2f}".replace(",", "X").replace(".", ",").replace("X", ".")
```

### Helpers para Timezone

```python
# app/utils/datetime_helpers.py
from datetime import datetime, timezone
from zoneinfo import ZoneInfo
from app.core.config import settings

def get_brazil_timezone() -> ZoneInfo:
    """Retorna timezone do Brasil (SP)"""
    return ZoneInfo(settings.DEFAULT_TIMEZONE)

def now_brazil() -> datetime:
    """Retorna datetime atual em timezone do Brasil"""
    return datetime.now(get_brazil_timezone())

def utc_to_brazil(dt: datetime) -> datetime:
    """Converte UTC para timezone do Brasil"""
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=timezone.utc)
    return dt.astimezone(get_brazil_timezone())

def brazil_to_utc(dt: datetime) -> datetime:
    """Converte timezone do Brasil para UTC"""
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=get_brazil_timezone())
    return dt.astimezone(timezone.utc)

def format_datetime_br(dt: datetime) -> str:
    """Formata datetime para formato brasileiro: 24/10/2025 14:30:00"""
    dt_br = utc_to_brazil(dt) if dt.tzinfo else dt
    return dt_br.strftime(settings.DATETIME_FORMAT)

def format_date_br(date) -> str:
    """Formata date para formato brasileiro: 24/10/2025"""
    return date.strftime(settings.DATE_FORMAT)
```

---

## 🚀 CACHE & PERFORMANCE (REDIS) {#cache-redis}

### Estratégias de Cache

```python
# app/services/cache_service.py
from redis.asyncio import Redis
from typing import Optional, Any, List
import json
from datetime import timedelta

class CacheService:
    def __init__(self, redis: Redis):
        self.redis = redis

    # === CACHE DE GEOLOCALIZAÇÃO ===

    async def cache_nearby_sellers(
        self,
        lat: float,
        lng: float,
        radius_km: float,
        category: Optional[str],
        sellers: List[dict],
        ttl: int = 300  # 5 minutos
    ):
        """Cache de sellers próximos"""
        key = self._geo_cache_key(lat, lng, radius_km, category)
        await self.redis.setex(key, ttl, json.dumps(sellers))

    async def get_cached_nearby_sellers(
        self,
        lat: float,
        lng: float,
        radius_km: float,
        category: Optional[str]
    ) -> Optional[List[dict]]:
        """Busca sellers próximos no cache"""
        key = self._geo_cache_key(lat, lng, radius_km, category)
        cached = await self.redis.get(key)
        return json.loads(cached) if cached else None

    def _geo_cache_key(self, lat: float, lng: float, radius: float, category: Optional[str]) -> str:
        return f"geo:sellers:{lat:.4f}:{lng:.4f}:{radius}:{category or 'all'}"

    # === CACHE DE PRODUTOS ===

    async def cache_seller_products(self, seller_id: str, products: List[dict], ttl: int = 600):
        """Cache de produtos de um seller (10 min)"""
        key = f"seller:{seller_id}:products"
        await self.redis.setex(key, ttl, json.dumps(products))

    async def get_cached_seller_products(self, seller_id: str) -> Optional[List[dict]]:
        key = f"seller:{seller_id}:products"
        cached = await self.redis.get(key)
        return json.loads(cached) if cached else None

    async def invalidate_seller_products(self, seller_id: str):
        """Invalida cache de produtos quando há mudança"""
        key = f"seller:{seller_id}:products"
        await self.redis.delete(key)

    # === CACHE DE SELLER ===

    async def cache_seller(self, seller_id: str, seller_data: dict, ttl: int = 1800):
        """Cache de dados do seller (30 min)"""
        key = f"seller:{seller_id}"
        await self.redis.setex(key, ttl, json.dumps(seller_data))

    async def get_cached_seller(self, seller_id: str) -> Optional[dict]:
        key = f"seller:{seller_id}"
        cached = await self.redis.get(key)
        return json.loads(cached) if cached else None

    # === SESSION STORAGE ===

    async def store_session(self, session_id: str, data: dict, ttl: int = 86400):
        """Armazena sessão do usuário (24h)"""
        key = f"session:{session_id}"
        await self.redis.setex(key, ttl, json.dumps(data))

    async def get_session(self, session_id: str) -> Optional[dict]:
        key = f"session:{session_id}"
        cached = await self.redis.get(key)
        return json.loads(cached) if cached else None

    async def delete_session(self, session_id: str):
        key = f"session:{session_id}"
        await self.redis.delete(key)

    # === RATE LIMITING ===

    async def check_rate_limit(
        self,
        identifier: str,  # IP, user_id, etc
        limit: int = 100,
        window: int = 60  # segundos
    ) -> bool:
        """
        Verifica rate limit.
        Retorna True se está dentro do limite, False se excedeu.
        """
        key = f"rate_limit:{identifier}"
        current = await self.redis.get(key)

        if current is None:
            await self.redis.setex(key, window, "1")
            return True

        count = int(current)
        if count >= limit:
            return False

        await self.redis.incr(key)
        return True

    # === CACHE DE CEP ===

    async def cache_cep(self, cep: str, data: dict, ttl: int = 7776000):
        """Cache de CEP (90 dias)"""
        key = f"cep:{cep}"
        await self.redis.setex(key, ttl, json.dumps(data))

    async def get_cached_cep(self, cep: str) -> Optional[dict]:
        key = f"cep:{cep}"
        cached = await self.redis.get(key)
        return json.loads(cached) if cached else None

    # === CACHE DE ANALYTICS ===

    async def increment_view(self, seller_id: str, date: str):
        """Incrementa contador de visualizações"""
        key = f"analytics:views:{seller_id}:{date}"
        await self.redis.incr(key)
        await self.redis.expire(key, 2592000)  # 30 dias

    async def get_views(self, seller_id: str, date: str) -> int:
        key = f"analytics:views:{seller_id}:{date}"
        count = await self.redis.get(key)
        return int(count) if count else 0

    # === LOCK DISTRIBUÍDO ===

    async def acquire_lock(self, lock_name: str, ttl: int = 30) -> bool:
        """
        Tenta adquirir lock distribuído.
        Útil para operações críticas (processamento de pagamento, etc)
        """
        key = f"lock:{lock_name}"
        result = await self.redis.set(key, "1", nx=True, ex=ttl)
        return result is not None

    async def release_lock(self, lock_name: str):
        key = f"lock:{lock_name}"
        await self.redis.delete(key)
```

### Redis Pub/Sub para Notificações Real-Time

```python
# app/services/pubsub_service.py
from redis.asyncio import Redis
import json
import asyncio
from typing import Callable

class PubSubService:
    def __init__(self, redis: Redis):
        self.redis = redis
        self.pubsub = redis.pubsub()

    async def publish_event(self, channel: str, data: dict):
        """Publica evento em um canal"""
        await self.redis.publish(channel, json.dumps(data))

    async def subscribe(self, channel: str, callback: Callable):
        """Subscreve a um canal e processa mensagens"""
        await self.pubsub.subscribe(channel)

        async for message in self.pubsub.listen():
            if message["type"] == "message":
                data = json.loads(message["data"])
                await callback(data)

    # === EVENTOS ESPECÍFICOS ===

    async def notify_new_subscription(self, seller_id: str, subscription_data: dict):
        """Notifica seller sobre nova assinatura"""
        await self.publish_event(
            f"seller:{seller_id}:subscriptions",
            {
                "type": "new_subscription",
                "data": subscription_data
            }
        )

    async def notify_payment_received(self, seller_id: str, payment_data: dict):
        """Notifica seller sobre pagamento recebido"""
        await self.publish_event(
            f"seller:{seller_id}:payments",
            {
                "type": "payment_received",
                "data": payment_data
            }
        )

    async def notify_delivery_update(self, customer_id: str, delivery_data: dict):
        """Notifica customer sobre atualização de entrega"""
        await self.publish_event(
            f"customer:{customer_id}:deliveries",
            {
                "type": "delivery_update",
                "data": delivery_data
            }
        )
```

### Dependency Injection para Redis

```python
# app/api/deps.py
from redis.asyncio import Redis
from fastapi import Depends
from app.core.config import settings

async def get_redis() -> Redis:
    """Dependency para obter conexão Redis"""
    redis = Redis.from_url(
        settings.REDIS_URL,
        encoding="utf-8",
        decode_responses=True
    )
    try:
        yield redis
    finally:
        await redis.close()
```

---

## 🔐 SEGURANÇA & MULTI-TENANCY {#segurança}

### Princípios de Segurança

1. **Isolamento de Dados (Multi-Tenancy)**
   - Todas as queries filtradas por `seller_id`
   - Middleware de validação de tenant
   - Testes automatizados de isolamento

2. **Autenticação & Autorização**
   - JWT com refresh tokens
   - Role-based access control (RBAC)
   - Rate limiting por IP/usuário

3. **Proteção de Dados**
   - Senhas com bcrypt (12+ rounds)
   - HTTPS obrigatório
   - Dados sensíveis criptografados

4. **Validação de Entrada**
   - Pydantic para todas as entradas
   - Sanitização de strings
   - Validação de documentos brasileiros

### Middleware de Tenant Isolation

```python
# app/middleware/tenant.py
from fastapi import Request, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.seller import Seller
from app.api.deps import get_current_user

async def validate_seller_access(
    request: Request,
    seller_id: str,
    current_user,
    db: AsyncSession
) -> Seller:
    """
    Valida se o usuário atual tem acesso ao seller.
    Retorna o Seller se válido, caso contrário lança exceção.
    """
    # Admin tem acesso a tudo
    if current_user.role == "admin":
        return await db.get(Seller, seller_id)

    # Seller só tem acesso aos próprios dados
    if current_user.role == "seller":
        seller = await db.get(Seller, seller_id)
        if not seller or seller.user_id != current_user.id:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Acesso negado a este seller"
            )
        return seller

    # Customer não tem acesso direto a dados de seller
    raise HTTPException(
        status_code=status.HTTP_403_FORBIDDEN,
        detail="Acesso negado"
    )
```

### Rate Limiting Middleware

```python
# app/middleware/rate_limit.py
from fastapi import Request, HTTPException, status
from redis.asyncio import Redis
from app.services.cache_service import CacheService

async def rate_limit_middleware(request: Request, redis: Redis):
    """
    Rate limiting por IP.
    100 requests por minuto por IP.
    """
    client_ip = request.client.host
    cache = CacheService(redis)

    allowed = await cache.check_rate_limit(
        identifier=f"ip:{client_ip}",
        limit=100,
        window=60
    )

    if not allowed:
        raise HTTPException(
            status_code=status.HTTP_429_TOO_MANY_REQUESTS,
            detail="Muitas requisições. Tente novamente em breve."
        )
```

### Security Headers

```python
# app/middleware/security.py
from fastapi import Request
from starlette.middleware.base import BaseHTTPMiddleware

class SecurityHeadersMiddleware(BaseHTTPMiddleware):
    async def dispatch(self, request: Request, call_next):
        response = await call_next(request)

        # Security headers
        response.headers["X-Content-Type-Options"] = "nosniff"
        response.headers["X-Frame-Options"] = "DENY"
        response.headers["X-XSS-Protection"] = "1; mode=block"
        response.headers["Strict-Transport-Security"] = "max-age=31536000; includeSubDomains"
        response.headers["Referrer-Policy"] = "strict-origin-when-cross-origin"

        return response
```

---

## 📈 ESCALABILIDADE {#escalabilidade}

### Arquitetura para Escala

```
                    ┌─────────────────┐
                    │  Load Balancer  │
                    │   (Nginx/AWS)   │
                    └────────┬────────┘
                             │
              ┌──────────────┼──────────────┐
              │              │              │
         ┌────▼───┐     ┌────▼───┐    ┌────▼───┐
         │ App 1  │     │ App 2  │    │ App 3  │
         │FastAPI │     │FastAPI │    │FastAPI │
         └────┬───┘     └────┬───┘    └────┬───┘
              │              │              │
              └──────────────┼──────────────┘
                             │
                    ┌────────▼─────────┐
                    │ PostgreSQL +     │
                    │    PostGIS       │
                    │  (Read Replicas) │
                    └──────────────────┘
                             │
                    ┌────────▼─────────┐
                    │  Redis Cluster   │
                    │  (Cache + Queue) │
                    └──────────────────┘
```

### Estratégias de Escalabilidade

1. **Horizontal Scaling**
   - Stateless application servers
   - Session storage no Redis
   - Load balancer para distribuir carga

2. **Database Scaling**
   - Read replicas para queries de leitura
   - Connection pooling (SQLAlchemy)
   - Índices otimizados (especialmente GIST para geo)

3. **Cache Strategy**
   - Redis para cache de queries frequentes
   - TTL apropriado por tipo de dado
   - Cache invalidation inteligente

4. **Background Processing**
   - Celery workers para tarefas assíncronas
   - Filas separadas por prioridade
   - Retry logic para operações críticas

### Database Connection Pool

```python
# app/database.py
from sqlalchemy.ext.asyncio import create_async_engine, AsyncSession
from sqlalchemy.orm import sessionmaker
from app.core.config import settings

# Engine com connection pooling
engine = create_async_engine(
    settings.DATABASE_URL,
    echo=False,
    pool_size=20,  # Conexões ativas
    max_overflow=40,  # Conexões extras em picos
    pool_timeout=30,
    pool_recycle=1800,  # Recicla conexões a cada 30min
    pool_pre_ping=True  # Verifica conexão antes de usar
)

# Session factory
AsyncSessionLocal = sessionmaker(
    engine,
    class_=AsyncSession,
    expire_on_commit=False
)

async def get_db():
    async with AsyncSessionLocal() as session:
        try:
            yield session
        finally:
            await session.close()
```

---

## 📊 MONITORAMENTO & OBSERVABILIDADE {#monitoramento}

### Métricas Chave

1. **Application Metrics**
   - Request rate (requests/second)
   - Response time (p50, p95, p99)
   - Error rate (%)
   - Active connections

2. **Business Metrics**
   - New subscriptions/day
   - Active sellers
   - GMV (Gross Merchandise Value)
   - Churn rate

3. **Geo Metrics**
   - Geo queries/second
   - Average distance seller-customer
   - Cache hit rate (geo queries)

4. **Database Metrics**
   - Query duration
   - Connection pool usage
   - Slow query log
   - PostGIS query performance

### Logging Estruturado

```python
# app/core/logging.py
import logging
import json
from datetime import datetime
from app.utils.datetime_helpers import now_brazil

class StructuredLogger:
    def __init__(self, name: str):
        self.logger = logging.getLogger(name)

    def _log(self, level: str, message: str, **kwargs):
        log_data = {
            "timestamp": now_brazil().isoformat(),
            "level": level,
            "message": message,
            **kwargs
        }

        log_method = getattr(self.logger, level.lower())
        log_method(json.dumps(log_data, ensure_ascii=False))

    def info(self, message: str, **kwargs):
        self._log("INFO", message, **kwargs)

    def error(self, message: str, **kwargs):
        self._log("ERROR", message, **kwargs)

    def warning(self, message: str, **kwargs):
        self._log("WARNING", message, **kwargs)

# Usage
logger = StructuredLogger(__name__)
logger.info(
    "Geo query executed",
    lat=-19.9167,
    lng=-43.9345,
    radius_km=10,
    results_count=15,
    execution_time_ms=45
)
```

### Health Check Endpoint

```python
# app/api/v1/endpoints/health.py
from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from redis.asyncio import Redis
from app.api.deps import get_db, get_redis
from sqlalchemy import text

router = APIRouter()

@router.get("/health")
async def health_check(
    db: AsyncSession = Depends(get_db),
    redis: Redis = Depends(get_redis)
):
    """
    Health check endpoint.
    Verifica status do DB, Redis e PostGIS.
    """
    status = {
        "status": "healthy",
        "timestamp": datetime.utcnow().isoformat(),
        "services": {}
    }

    # Check PostgreSQL
    try:
        result = await db.execute(text("SELECT 1"))
        status["services"]["postgres"] = "ok"
    except Exception as e:
        status["status"] = "unhealthy"
        status["services"]["postgres"] = f"error: {str(e)}"

    # Check PostGIS
    try:
        result = await db.execute(text("SELECT PostGIS_Version()"))
        version = result.scalar()
        status["services"]["postgis"] = f"ok (version: {version})"
    except Exception as e:
        status["status"] = "unhealthy"
        status["services"]["postgis"] = f"error: {str(e)}"

    # Check Redis
    try:
        await redis.ping()
        status["services"]["redis"] = "ok"
    except Exception as e:
        status["status"] = "unhealthy"
        status["services"]["redis"] = f"error: {str(e)}"

    return status
```

---

## 🚢 DEPLOY & INFRAESTRUTURA {#deploy}

### Stack de Infraestrutura Recomendada

```yaml
# Opção 1: Cloud Nativa (AWS)
Application:
  - AWS ECS/Fargate (containers)
  - Auto Scaling (2-10 instâncias)
  - Application Load Balancer

Database:
  - AWS RDS PostgreSQL 16 + PostGIS
  - Multi-AZ deployment
  - Read replicas (2x)

Cache:
  - AWS ElastiCache (Redis)
  - Cluster mode enabled

Storage:
  - AWS S3 (imagens, documentos)
  - CloudFront (CDN)

Monitoring:
  - AWS CloudWatch
  - Datadog / New Relic

# Opção 2: Simplificada (Render/Railway)
Application:
  - Render Web Service (auto-scaling)

Database:
  - Supabase (PostgreSQL + PostGIS)
  - Neon.tech (alternativa)

Cache:
  - Upstash Redis

Storage:
  - Cloudinary (imagens + CDN)

Monitoring:
  - Render metrics
  - Sentry (error tracking)
```

### Docker Setup

```dockerfile
# Dockerfile
FROM python:3.12-slim

# Install system dependencies
RUN apt-get update && apt-get install -y \
    gcc \
    postgresql-client \
    libpq-dev \
    && rm -rf /var/lib/apt/lists/*

# Install UV
RUN pip install uv

WORKDIR /app

# Copy dependency files
COPY pyproject.toml uv.lock ./

# Install dependencies
RUN uv sync --frozen

# Copy application
COPY . .

# Run migrations and start app
CMD ["sh", "-c", "alembic upgrade head && uvicorn app.main:app --host 0.0.0.0 --port 8000"]
```

```yaml
# docker-compose.yml
version: '3.8'

services:
  app:
    build: .
    ports:
      - "${APP_PORT:-8000}:8000"
    env_file:
      - .env
    environment:
      - DATABASE_URL=postgresql+asyncpg://${POSTGRES_USER}:${POSTGRES_PASSWORD}@db:5432/${POSTGRES_DB}
      - REDIS_URL=redis://:${REDIS_PASSWORD}@redis:6379/0
      - RABBITMQ_URL=amqp://${RABBITMQ_USER}:${RABBITMQ_PASSWORD}@rabbitmq:5672//
    depends_on:
      db:
        condition: service_healthy
      redis:
        condition: service_healthy
      rabbitmq:
        condition: service_healthy
    restart: unless-stopped
    networks:
      - uailoop-network

  db:
    image: postgis/postgis:16-3.4
    env_file:
      - .env
    environment:
      - POSTGRES_USER=${POSTGRES_USER}
      - POSTGRES_PASSWORD=${POSTGRES_PASSWORD}
      - POSTGRES_DB=${POSTGRES_DB}
    ports:
      - "${POSTGRES_PORT:-5432}:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
      - ./scripts/init-db.sql:/docker-entrypoint-initdb.d/init.sql
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U ${POSTGRES_USER} -d ${POSTGRES_DB}"]
      interval: 10s
      timeout: 5s
      retries: 5
    restart: unless-stopped
    networks:
      - uailoop-network

  redis:
    image: redis:7-alpine
    command: redis-server --requirepass ${REDIS_PASSWORD} --appendonly yes
    env_file:
      - .env
    ports:
      - "${REDIS_PORT:-6379}:6379"
    volumes:
      - redis_data:/data
    healthcheck:
      test: ["CMD", "redis-cli", "--raw", "incr", "ping"]
      interval: 10s
      timeout: 3s
      retries: 5
    restart: unless-stopped
    networks:
      - uailoop-network

  rabbitmq:
    image: rabbitmq:3.12-management-alpine
    env_file:
      - .env
    environment:
      - RABBITMQ_DEFAULT_USER=${RABBITMQ_USER}
      - RABBITMQ_DEFAULT_PASS=${RABBITMQ_PASSWORD}
      - RABBITMQ_DEFAULT_VHOST=${RABBITMQ_VHOST:-/}
    ports:
      - "${RABBITMQ_PORT:-5672}:5672"
      - "${RABBITMQ_MANAGEMENT_PORT:-15672}:15672"
    volumes:
      - rabbitmq_data:/var/lib/rabbitmq
    healthcheck:
      test: ["CMD", "rabbitmq-diagnostics", "-q", "ping"]
      interval: 10s
      timeout: 5s
      retries: 5
    restart: unless-stopped
    networks:
      - uailoop-network

  celery-worker:
    build: .
    command: celery -A app.core.celery_app worker --loglevel=info -Q critical,default,low
    env_file:
      - .env
    environment:
      - DATABASE_URL=postgresql+asyncpg://${POSTGRES_USER}:${POSTGRES_PASSWORD}@db:5432/${POSTGRES_DB}
      - REDIS_URL=redis://:${REDIS_PASSWORD}@redis:6379/0
      - RABBITMQ_URL=amqp://${RABBITMQ_USER}:${RABBITMQ_PASSWORD}@rabbitmq:5672//
    depends_on:
      - db
      - redis
      - rabbitmq
    restart: unless-stopped
    networks:
      - uailoop-network

  celery-beat:
    build: .
    command: celery -A app.core.celery_app beat --loglevel=info
    env_file:
      - .env
    environment:
      - DATABASE_URL=postgresql+asyncpg://${POSTGRES_USER}:${POSTGRES_PASSWORD}@db:5432/${POSTGRES_DB}
      - REDIS_URL=redis://:${REDIS_PASSWORD}@redis:6379/0
      - RABBITMQ_URL=amqp://${RABBITMQ_USER}:${RABBITMQ_PASSWORD}@rabbitmq:5672//
    depends_on:
      - db
      - redis
      - rabbitmq
    restart: unless-stopped
    networks:
      - uailoop-network

volumes:
  postgres_data:
  redis_data:
  rabbitmq_data:

networks:
  uailoop-network:
    driver: bridge
```

### Environment Variables

**IMPORTANTE:** ⚠️ Nunca commitar o arquivo `.env` no Git! Usar apenas `.env.example` como template.

```bash
# .gitignore
.env
.env.local
.env.*.local
*.key
*.pem
secrets/
```

```.env
# .env.example
# ============================================================================
# UAILOOP - Environment Variables Template
# ============================================================================
# INSTRUÇÕES:
# 1. Copie este arquivo: cp .env.example .env
# 2. Gere senhas seguras para TODAS as variáveis marcadas com [GERAR]
# 3. NUNCA commite o arquivo .env no Git
# 4. Use senhas diferentes para cada ambiente (dev, staging, prod)
# ============================================================================

# ============================================================================
# APPLICATION
# ============================================================================
APP_NAME=UaiLoop
APP_VERSION=1.0.0
ENVIRONMENT=development  # development, staging, production
DEBUG=true  # false em produção!
APP_PORT=8000

# ============================================================================
# SECURITY - [GERAR SENHAS FORTES!]
# ============================================================================
# Gerar com: python -c "import secrets; print(secrets.token_urlsafe(32))"
SECRET_KEY=  # [GERAR] Mínimo 32 caracteres
JWT_SECRET_KEY=  # [GERAR] Mínimo 32 caracteres, DIFERENTE do SECRET_KEY
JWT_ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=15
REFRESH_TOKEN_EXPIRE_DAYS=7

# ============================================================================
# DATABASE - PostgreSQL + PostGIS
# ============================================================================
POSTGRES_USER=uailoop_user  # [ALTERAR]
POSTGRES_PASSWORD=  # [GERAR] Senha forte
POSTGRES_DB=uailoop_db
POSTGRES_HOST=localhost  # ou 'db' para Docker
POSTGRES_PORT=5432

# URL completa (construída automaticamente)
DATABASE_URL=postgresql+asyncpg://${POSTGRES_USER}:${POSTGRES_PASSWORD}@${POSTGRES_HOST}:${POSTGRES_PORT}/${POSTGRES_DB}

# Connection Pool
DB_POOL_SIZE=20
DB_MAX_OVERFLOW=40

# ============================================================================
# REDIS
# ============================================================================
REDIS_PASSWORD=  # [GERAR] Senha forte
REDIS_HOST=localhost  # ou 'redis' para Docker
REDIS_PORT=6379
REDIS_DB=0

# URL completa
REDIS_URL=redis://:${REDIS_PASSWORD}@${REDIS_HOST}:${REDIS_PORT}/${REDIS_DB}

# ============================================================================
# RABBITMQ
# ============================================================================
RABBITMQ_USER=uailoop_rabbit  # [ALTERAR]
RABBITMQ_PASSWORD=  # [GERAR] Senha forte
RABBITMQ_HOST=localhost  # ou 'rabbitmq' para Docker
RABBITMQ_PORT=5672
RABBITMQ_MANAGEMENT_PORT=15672
RABBITMQ_VHOST=/

# URL completa
RABBITMQ_URL=amqp://${RABBITMQ_USER}:${RABBITMQ_PASSWORD}@${RABBITMQ_HOST}:${RABBITMQ_PORT}/${RABBITMQ_VHOST}

# ============================================================================
# LOCALIZATION (Brasil)
# ============================================================================
DEFAULT_TIMEZONE=America/Sao_Paulo
DEFAULT_LOCALE=pt_BR
DEFAULT_CURRENCY=BRL

# ============================================================================
# EXTERNAL APIs
# ============================================================================

# ViaCEP (público, sem autenticação)
VIACEP_API_URL=https://viacep.com.br/ws

# Google Maps Geocoding (opcional, para fallback)
GOOGLE_MAPS_API_KEY=  # [OBTER] https://console.cloud.google.com/

# ============================================================================
# PAYMENT GATEWAY - Pagar.me
# ============================================================================
PAGARME_API_KEY=  # [OBTER] https://dashboard.pagar.me/
PAGARME_PLATFORM_RECIPIENT_ID=  # [OBTER] Após criar recipient da plataforma
PAGARME_WEBHOOK_SECRET=  # [GERAR] Senha para validar webhooks
PAGARME_ENVIRONMENT=test  # test ou live

# ============================================================================
# STORAGE - Cloudinary
# ============================================================================
CLOUDINARY_CLOUD_NAME=  # [OBTER] https://cloudinary.com/
CLOUDINARY_API_KEY=  # [OBTER]
CLOUDINARY_API_SECRET=  # [OBTER]
CLOUDINARY_FOLDER=uailoop  # Pasta raiz no Cloudinary

# ============================================================================
# EMAIL - SendGrid
# ============================================================================
SENDGRID_API_KEY=  # [OBTER] https://sendgrid.com/
FROM_EMAIL=noreply@uailoop.com.br
FROM_NAME=UaiLoop

# ============================================================================
# SMS/WhatsApp - Twilio
# ============================================================================
TWILIO_ACCOUNT_SID=  # [OBTER] https://twilio.com/
TWILIO_AUTH_TOKEN=  # [OBTER]
TWILIO_PHONE_NUMBER=  # Ex: +5511999999999

# ============================================================================
# MONITORING
# ============================================================================

# Sentry (Error Tracking)
SENTRY_DSN=  # [OBTER] https://sentry.io/

# Grafana Cloud (opcional)
GRAFANA_CLOUD_API_KEY=  # [OBTER] https://grafana.com/

# ============================================================================
# CORS (Produção)
# ============================================================================
CORS_ORIGINS=http://localhost:3000,http://localhost:8000  # Separado por vírgula
# Em produção: CORS_ORIGINS=https://uailoop.com.br,https://www.uailoop.com.br

# ============================================================================
# RATE LIMITING
# ============================================================================
RATE_LIMIT_PER_MINUTE=100
RATE_LIMIT_BURST=200

# ============================================================================
# CELERY
# ============================================================================
CELERY_BROKER_URL=${RABBITMQ_URL}  # RabbitMQ para tarefas críticas
CELERY_RESULT_BACKEND=${REDIS_URL}  # Redis para resultados
CELERY_TASK_SERIALIZER=json
CELERY_RESULT_SERIALIZER=json
CELERY_ACCEPT_CONTENT=json
CELERY_TIMEZONE=${DEFAULT_TIMEZONE}
CELERY_ENABLE_UTC=false
```

### Script para Gerar Senhas Seguras

```python
# scripts/generate_secrets.py
import secrets
import string

def generate_password(length=32, include_special=True):
    """Gera senha segura"""
    alphabet = string.ascii_letters + string.digits
    if include_special:
        alphabet += "!@#$%^&*()-_=+[]{}|;:,.<>?"

    password = ''.join(secrets.choice(alphabet) for i in range(length))
    return password

def generate_token(length=32):
    """Gera token URL-safe"""
    return secrets.token_urlsafe(length)

if __name__ == "__main__":
    print("=== UAILOOP - Gerador de Senhas Seguras ===\n")

    print("SECRET_KEY:")
    print(generate_token(32))
    print()

    print("JWT_SECRET_KEY:")
    print(generate_token(32))
    print()

    print("POSTGRES_PASSWORD:")
    print(generate_password(32))
    print()

    print("REDIS_PASSWORD:")
    print(generate_password(32))
    print()

    print("RABBITMQ_PASSWORD:")
    print(generate_password(32))
    print()

    print("PAGARME_WEBHOOK_SECRET:")
    print(generate_token(32))
    print()

    print("\n⚠️  IMPORTANTE:")
    print("1. Copie essas senhas para seu arquivo .env")
    print("2. NUNCA compartilhe ou commite essas senhas")
    print("3. Use senhas DIFERENTES para cada ambiente")
```

**Uso:**
```bash
# Gerar todas as senhas
python scripts/generate_secrets.py

# Copiar output para .env
```

### Validação de Variáveis de Ambiente

```python
# app/core/config.py
from pydantic_settings import BaseSettings, SettingsConfigDict
from pydantic import validator, Field
import secrets
from typing import Literal

class Settings(BaseSettings):
    """
    Configurações da aplicação com validação.
    Todas as variáveis são obrigatórias (exceto as com default).
    """

    # Application
    APP_NAME: str = "UaiLoop"
    APP_VERSION: str = "1.0.0"
    ENVIRONMENT: Literal["development", "staging", "production"]
    DEBUG: bool = False
    APP_PORT: int = 8000

    # Security
    SECRET_KEY: str = Field(..., min_length=32)
    JWT_SECRET_KEY: str = Field(..., min_length=32)
    JWT_ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 15
    REFRESH_TOKEN_EXPIRE_DAYS: int = 7

    # Database
    POSTGRES_USER: str
    POSTGRES_PASSWORD: str = Field(..., min_length=12)
    POSTGRES_DB: str
    POSTGRES_HOST: str = "localhost"
    POSTGRES_PORT: int = 5432
    DATABASE_URL: str | None = None
    DB_POOL_SIZE: int = 20
    DB_MAX_OVERFLOW: int = 40

    # Redis
    REDIS_PASSWORD: str = Field(..., min_length=12)
    REDIS_HOST: str = "localhost"
    REDIS_PORT: int = 6379
    REDIS_DB: int = 0
    REDIS_URL: str | None = None

    # RabbitMQ
    RABBITMQ_USER: str
    RABBITMQ_PASSWORD: str = Field(..., min_length=12)
    RABBITMQ_HOST: str = "localhost"
    RABBITMQ_PORT: int = 5672
    RABBITMQ_VHOST: str = "/"
    RABBITMQ_URL: str | None = None

    # Localization
    DEFAULT_TIMEZONE: str = "America/Sao_Paulo"
    DEFAULT_LOCALE: str = "pt_BR"
    DEFAULT_CURRENCY: str = "BRL"

    # External APIs
    VIACEP_API_URL: str = "https://viacep.com.br/ws"
    GOOGLE_MAPS_API_KEY: str | None = None

    # Payment
    PAGARME_API_KEY: str
    PAGARME_PLATFORM_RECIPIENT_ID: str
    PAGARME_WEBHOOK_SECRET: str = Field(..., min_length=16)
    PAGARME_ENVIRONMENT: Literal["test", "live"] = "test"

    # Storage
    CLOUDINARY_CLOUD_NAME: str
    CLOUDINARY_API_KEY: str
    CLOUDINARY_API_SECRET: str
    CLOUDINARY_FOLDER: str = "uailoop"

    # Email
    SENDGRID_API_KEY: str | None = None
    FROM_EMAIL: str = "noreply@uailoop.com.br"
    FROM_NAME: str = "UaiLoop"

    # SMS
    TWILIO_ACCOUNT_SID: str | None = None
    TWILIO_AUTH_TOKEN: str | None = None
    TWILIO_PHONE_NUMBER: str | None = None

    # Monitoring
    SENTRY_DSN: str | None = None
    GRAFANA_CLOUD_API_KEY: str | None = None

    # CORS
    CORS_ORIGINS: str = "http://localhost:3000,http://localhost:8000"

    # Rate Limiting
    RATE_LIMIT_PER_MINUTE: int = 100
    RATE_LIMIT_BURST: int = 200

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=True
    )

    @validator("SECRET_KEY", "JWT_SECRET_KEY")
    def validate_secrets_different(cls, v, values):
        """Garante que SECRET_KEY e JWT_SECRET_KEY são diferentes"""
        if "SECRET_KEY" in values and v == values["SECRET_KEY"]:
            raise ValueError("JWT_SECRET_KEY deve ser diferente de SECRET_KEY")
        return v

    @validator("DATABASE_URL", always=True)
    def assemble_db_url(cls, v, values):
        """Constrói DATABASE_URL se não fornecida"""
        if v:
            return v
        return (
            f"postgresql+asyncpg://{values['POSTGRES_USER']}:"
            f"{values['POSTGRES_PASSWORD']}@{values['POSTGRES_HOST']}:"
            f"{values['POSTGRES_PORT']}/{values['POSTGRES_DB']}"
        )

    @validator("REDIS_URL", always=True)
    def assemble_redis_url(cls, v, values):
        """Constrói REDIS_URL se não fornecida"""
        if v:
            return v
        return (
            f"redis://:{values['REDIS_PASSWORD']}@{values['REDIS_HOST']}:"
            f"{values['REDIS_PORT']}/{values['REDIS_DB']}"
        )

    @validator("RABBITMQ_URL", always=True)
    def assemble_rabbitmq_url(cls, v, values):
        """Constrói RABBITMQ_URL se não fornecida"""
        if v:
            return v
        return (
            f"amqp://{values['RABBITMQ_USER']}:{values['RABBITMQ_PASSWORD']}"
            f"@{values['RABBITMQ_HOST']}:{values['RABBITMQ_PORT']}"
            f"/{values['RABBITMQ_VHOST']}"
        )

    @validator("ENVIRONMENT")
    def validate_production_settings(cls, v, values):
        """Valida configurações de produção"""
        if v == "production":
            if values.get("DEBUG"):
                raise ValueError("DEBUG deve ser False em produção")
            if values.get("PAGARME_ENVIRONMENT") == "test":
                raise ValueError("PAGARME_ENVIRONMENT deve ser 'live' em produção")
        return v

# Instância global
settings = Settings()

# Validação no startup
def validate_settings():
    """Valida configurações críticas no startup"""
    errors = []

    # Validar que senhas não são defaults
    if "your-" in settings.SECRET_KEY.lower():
        errors.append("SECRET_KEY ainda está com valor padrão!")

    if "your-" in settings.PAGARME_API_KEY.lower():
        errors.append("PAGARME_API_KEY ainda está com valor padrão!")

    # Validar comprimento mínimo de senhas
    if len(settings.POSTGRES_PASSWORD) < 12:
        errors.append("POSTGRES_PASSWORD muito curta (mínimo 12 caracteres)")

    if len(settings.REDIS_PASSWORD) < 12:
        errors.append("REDIS_PASSWORD muito curta (mínimo 12 caracteres)")

    if errors:
        raise ValueError(
            "❌ Erros de configuração:\n" + "\n".join(f"  - {e}" for e in errors)
        )

    print("✅ Configurações validadas com sucesso!")

# Chamar no startup da aplicação
# from app.core.config import validate_settings
# validate_settings()
```

---

## 🎯 STACK RECOMENDADO POR FASE {#stack-recomendado}

### 🥇 FASE 1: MVP (0-6 meses) - Validação de Produto

**Objetivo:** Validar modelo de negócio com custo mínimo

```yaml
Stack MVP:
  Application:
    - FastAPI (async) + Pydantic 2
    - Middleware nativo (CORS, rate limit, security)
    - UV para package management

  Database:
    - PostgreSQL 16 + PostGIS
    - Deploy: Render/Supabase (managed)
    - Migrations: Alembic

  Cache & Queue:
    - Redis (Upstash free tier)
    - Celery + Redis (tarefas simples)
    - RabbitMQ (CloudAMQP free) APENAS para pagamentos críticos

  Storage:
    - Cloudinary (free tier - 25GB/mês)

  Payment:
    - Pagar.me (split payment nativo)
    - Incentivar PIX (taxa 0,99% vs 4,99% cartão)

  Deploy:
    - Render ou Railway (PaaS)
    - PostgreSQL + PostGIS incluído
    - Auto-deploy via Git
    - Auto-scaling básico

  Monitoring:
    - Grafana Cloud (free tier)
    - Sentry (error tracking free)
    - Logs estruturados (JSON)

  API Gateway:
    - ❌ NÃO usar Kong (complexidade desnecessária)
    - ✅ Usar middleware FastAPI nativo

  Orchestration:
    - ❌ NÃO usar Kubernetes
    - ✅ Docker Compose + PaaS auto-scaling

Custo Total: US$ 20-30/mês (R$ 100-150/mês)
Complexidade: ⭐⭐ (baixa)
Time: 1-2 devs
Setup time: 2-3 dias
Time to Market: 4-6 semanas
```

**Por que essa stack para MVP?**
- **Custo 95% menor** que Kubernetes + AWS
- **Zero complexidade de infra** (foco no produto)
- **Deploy em minutos** (não dias/semanas)
- **Escalabilidade automática** via PaaS
- **Tempo para validar produto** (não construir infra)

---

### 🥈 FASE 2: Crescimento (6-18 meses) - Escala Inicial

**Gatilho para migrar:**
- 5.000+ assinaturas ativas
- Faturamento > R$ 50k/mês
- 1.000+ sellers ativos
- Traffic > 1M requests/mês

```yaml
Stack Crescimento:
  Application:
    - FastAPI (async)
    - 3-4 instâncias (load balanced)

  Database:
    - PostgreSQL 16 + PostGIS
    - Cloud: AWS RDS ou GCP Cloud SQL
    - 1-2 read replicas
    - PgBouncer (connection pooling)

  Cache & Queue:
    - Redis Cluster (AWS ElastiCache)
    - RabbitMQ Cluster (CloudAMQP ou self-hosted)
    - Celery workers (3-4 workers, filas prioritizadas)

  Storage:
    - S3/Cloud Storage
    - CloudFront/CDN

  Payment:
    - Pagar.me (negociar taxa por volume)

  API Gateway:
    - Kong OSS (self-hosted) ou Traefik
    - Rate limiting avançado
    - Analytics centralizado

  Deploy:
    - AWS ou GCP
    - Docker Compose ou Kubernetes (DigitalOcean - mais barato)
    - CI/CD (GitHub Actions)

  Monitoring:
    - Prometheus + Grafana (self-hosted)
    - Alertmanager (PagerDuty/Opsgenie)
    - Sentry (plan pago)
    - Logs: Loki ou CloudWatch

Custo Total: US$ 300-500/mês (R$ 1.500-2.500/mês)
Complexidade: ⭐⭐⭐ (média)
Time: 2-3 devs + 0.5 devops (part-time)
Migration time: 2-3 semanas
```

**Mudanças principais:**
- Migrar de PaaS para Cloud Provider (controle total)
- Adicionar read replicas (performance)
- Implementar Kong Gateway (múltiplos serviços)
- Prometheus + Grafana (observabilidade)
- RabbitMQ Cluster (HA para mensageria crítica)

---

### 🥉 FASE 3: Escala (18+ meses) - Operação Robusta

**Gatilho para migrar:**
- 50.000+ assinaturas ativas
- Faturamento > R$ 500k/mês
- 5.000+ sellers ativos
- Traffic > 10M requests/mês
- Necessidade de 99.9% uptime SLA

```yaml
Stack Escala:
  Application:
    - FastAPI (microservices)
    - Auto-scaling (5-20 pods Kubernetes)
    - Service mesh (Istio) - opcional

  Database:
    - PostgreSQL 16 + PostGIS (managed)
    - 2-3 read replicas
    - Sharding (se necessário)
    - PgBouncer + Connection pooling

  Cache & Queue:
    - Redis Cluster (HA, multi-AZ)
    - RabbitMQ Cluster (3+ nodes, HA)
    - Filas prioritizadas (critical, normal, low)

  Storage:
    - S3/Cloud Storage (multi-region)
    - CDN global (CloudFront/Cloudflare)

  Payment:
    - Pagar.me (taxa negociada ~2.5%)
    - Backup: Stripe (para internacional)

  API Gateway:
    - Kong Enterprise (managed) ou Kong OSS + cluster
    - Rate limiting avançado
    - Analytics + Vitals
    - Developer Portal

  Orchestration:
    - Kubernetes (GKE ou EKS)
    - Helm charts
    - GitOps (ArgoCD/Flux)
    - Auto-scaling (HPA + VPA)

  Monitoring:
    - Prometheus + Grafana (HA)
    - Datadog (APM completo)
    - Distributed tracing (Jaeger/Tempo)
    - PagerDuty (on-call management)
    - Logs: Loki ou ELK Stack

  Security:
    - HashiCorp Vault (secrets management)
    - WAF (Cloudflare Enterprise)
    - DDoS protection
    - Security scanning (Snyk/Trivy)

Custo Total: US$ 2.000-4.000/mês (R$ 10k-20k/mês)
Complexidade: ⭐⭐⭐⭐⭐ (alta)
Time: 4-6 devs + 1-2 devops
Migration time: 2-3 meses
```

---

### 💰 Comparação de Custos (Mensal)

| Componente | MVP | Crescimento | Escala |
|------------|-----|-------------|--------|
| **Compute** | US$ 7 | US$ 150 | US$ 800 |
| **Database** | US$ 7 | US$ 100 | US$ 500 |
| **Cache** | US$ 0 | US$ 30 | US$ 200 |
| **Queue** | US$ 0 | US$ 50 | US$ 200 |
| **Storage** | US$ 0 | US$ 20 | US$ 100 |
| **CDN** | US$ 0 | US$ 30 | US$ 150 |
| **Monitoring** | US$ 0 | US$ 30 | US$ 300 |
| **API Gateway** | US$ 0 | US$ 50 | US$ 250 |
| **Misc** | US$ 6 | US$ 40 | US$ 200 |
| **TOTAL** | **US$ 20** | **US$ 500** | **US$ 2.700** |
| **TOTAL (R$)** | **R$ 100** | **R$ 2.500** | **R$ 13.500** |

---

### 🎯 Decisão Final Recomendada

```
┌─────────────────────────────────────────────────────────────┐
│               STACK MVP UAILOOP (0-6 meses)                  │
└─────────────────────────────────────────────────────────────┘

✅ Application: FastAPI (async) + Pydantic 2 + UV
✅ Database: PostgreSQL 16 + PostGIS (Render/Supabase)
✅ Cache: Redis (Upstash free tier)
✅ Queue: RabbitMQ (CloudAMQP free) + Celery
✅ Storage: Cloudinary (free tier)
✅ Payment: Pagar.me (split payment + PIX)
✅ Deploy: Render (US$ 21/mês) ou Railway (US$ 15/mês)
✅ Monitoring: Grafana Cloud (free) + Sentry
❌ API Gateway: NÃO (usar middleware FastAPI)
❌ Kubernetes: NÃO (usar PaaS auto-scaling)
❌ AWS/GCP: NÃO (usar PaaS até 5k assinaturas)

💰 Custo: R$ 100/mês
🚀 Setup: 2-3 dias
👥 Time: 1-2 devs
⏱️ Time to Market: 4-6 semanas
```

---

## 📊 ANÁLISE TÉCNICA DETALHADA {#analise-tecnica}

> Para análise completa e comparações detalhadas, ver [TECH_ANALYSIS.md](./TECH_ANALYSIS.md)

### Principais Decisões Técnicas

#### 1. **RabbitMQ vs Celery + Redis**

**Recomendação: HÍBRIDA** ✅

```
Redis:
├── Cache (queries geo, produtos, CEP)
├── Session storage
├── Rate limiting
└── Pub/Sub (notificações não-críticas)

RabbitMQ:
├── Pagamentos (CRÍTICO - precisa de garantias)
├── Confirmação de assinaturas (CRÍTICO)
├── Webhooks (retry + dead letter queue)
└── Workflows complexos (estado consistente)

Celery Workers:
├── Broker: RabbitMQ (crítico) ou Redis (não-crítico)
└── Backend: Redis (resultados)
```

**Por quê?**
- RabbitMQ garante entrega para operações críticas (pagamentos)
- Redis é mais rápido/simples para cache e rate limiting
- Melhor custo-benefício (usa ambos onde fazem sentido)

---

#### 2. **Kong API Gateway**

**Recomendação: NÃO no MVP, SIM no Crescimento** ⚠️

| Fase | Recomendação | Alternativa |
|------|--------------|-------------|
| MVP (0-6m) | ❌ NÃO usar | Middleware FastAPI nativo |
| Crescimento (6-18m) | ✅ Considerar | Kong OSS ou Traefik |
| Escala (18m+) | ✅ Definitivamente | Kong Enterprise |

**Por quê não no MVP?**
- Complexidade desnecessária
- Time pequeno deve focar no produto
- FastAPI já tem tudo (CORS, rate limit, auth)

**Quando migrar:**
- Múltiplos serviços (microservices)
- Analytics centralizado necessário
- Rate limiting por plano/seller

---

#### 3. **GCP vs AWS**

**Recomendação: RENDER/RAILWAY para MVP, AWS para Crescimento** 💰

| Fase | Recomendação | Custo/mês |
|------|--------------|-----------|
| MVP | Render ou Railway | R$ 100 |
| Crescimento | AWS (free tier acabou) | R$ 1.500 |
| Escala | GCP (Kubernetes melhor) | R$ 8.000 |

**Por quê Render/Railway para MVP?**
- **95% mais barato** que AWS/GCP
- PostgreSQL + PostGIS incluído
- Auto-deploy via Git
- Zero configuração

**Por quê AWS para Crescimento?**
- Free tier de 12 meses economiza ~R$ 500
- Ecossistema maior
- ElastiCache mais barato que GCP Memorystore

**Por quê GCP para Escala?**
- GKE superior ao EKS (Kubernetes)
- BigQuery para analytics
- Billing mais simples

---

#### 4. **Prometheus + Grafana**

**Recomendação: SIM (desde o MVP)** ✅

| Fase | Setup | Custo |
|------|-------|-------|
| MVP | Grafana Cloud (free tier) | R$ 0 |
| Crescimento | Self-hosted Prometheus + Grafana | R$ 0-100 |
| Escala | Grafana Cloud Pro ou Datadog | R$ 500-1500 |

**Por quê?**
- Essencial para observabilidade
- Gratuito no início (Grafana Cloud)
- Métricas de negócio + infra

---

#### 5. **Kubernetes**

**Recomendação: NÃO no MVP, CONSIDERAR no Crescimento** ⚠️

| Fase | Kubernetes? | Custo | Alternativa |
|------|-------------|-------|-------------|
| MVP | ❌ NÃO | - | Render/Railway (PaaS) |
| Crescimento | ⚠️ Talvez | R$ 240/mês | Docker Compose + VPS |
| Escala | ✅ SIM | R$ 800-2000/mês | GKE ou EKS |

**Por quê NÃO no MVP?**
- Custo mínimo de US$ 165/mês (vs US$ 20 do Render)
- Complexidade alta (precisa DevOps)
- Time pequeno deve focar no produto

**Quando migrar para Kubernetes?**
- 10.000+ assinaturas ativas
- Faturamento > R$ 100k/mês
- Necessidade de 99.9% uptime
- Múltiplos ambientes (dev, staging, prod)

**Se usar Kubernetes, qual?**
- **DigitalOcean Kubernetes (DOKS):** US$ 48/mês (mais barato!)
- **GKE:** US$ 165/mês (melhor UX)
- **EKS:** US$ 185/mês (AWS ecosystem)

---

#### 6. **Pagar.me para Pagamentos**

**Recomendação: SIM, é perfeito para UaiLoop** ✅

**Por quê Pagar.me?**
- ✅ Split payment nativo (essencial para marketplace)
- ✅ PIX com taxa de 0,99% (vs 4,99% cartão)
- ✅ Recorrência robusta
- ✅ Anti-fraude incluído
- ✅ API brasileira + suporte PT-BR

**Comparação de Taxas:**
| Gateway | Cartão | PIX | Boleto | Split Payment |
|---------|--------|-----|--------|---------------|
| Pagar.me | 4,99% | 0,99% | R$ 3,49 | ✅ Nativo |
| Stripe | 4,99% + $0,39 | ❌ | ❌ | ⚠️ Connect |
| Asaas | 3,49% | 0,99% | R$ 2,49 | ✅ Nativo |
| Mercado Pago | 4,99% | 0,99% | R$ 3,99 | ✅ Nativo |

**Estratégia Recomendada:**
1. **Incentivar PIX** com desconto de 5%
   - R$ 50 no cartão → R$ 47,50 no PIX
   - Economia: R$ 2,02 por transação (81% de taxa)
2. Aceitar cartão para conveniência
3. Boleto como fallback

**Economia Anual (10k assinaturas/mês, R$ 50 ticket médio):**
- Cartão: R$ 5.000 × 4,99% = R$ 250/mês em taxas
- PIX: R$ 4.750 × 0,99% = R$ 47/mês em taxas
- **Economia: R$ 203/mês = R$ 2.436/ano** 💰

---

### 🎯 Stack Final Recomendado - UAILOOP MVP

```yaml
┌─────────────────────────────────────────────────────────────┐
│                  DECISÃO FINAL - MVP                         │
└─────────────────────────────────────────────────────────────┘

Core:
  ✅ FastAPI (async) + Pydantic 2
  ✅ PostgreSQL 16 + PostGIS (Render/Supabase)
  ✅ UV (package manager)

Cache & Queue:
  ✅ Redis (Upstash free) - cache, session, rate limit
  ✅ RabbitMQ (CloudAMQP free) - pagamentos críticos apenas
  ✅ Celery - workers assíncronos

Storage & CDN:
  ✅ Cloudinary (free tier 25GB) - imagens + CDN

Payment:
  ✅ Pagar.me (split payment + PIX incentivado)

Deploy:
  ✅ Render ou Railway (PaaS)
  ✅ Docker + docker-compose
  ❌ NÃO Kubernetes (ainda)

Monitoring:
  ✅ Prometheus + Grafana Cloud (free tier)
  ✅ Sentry (error tracking)
  ✅ Structured logs (JSON)

Gateway:
  ❌ NÃO Kong (usar middleware FastAPI)

Cloud:
  ❌ NÃO AWS/GCP (usar PaaS até 5k assinaturas)

Custo Total: R$ 100/mês
Complexidade: Baixa (⭐⭐)
Time: 1-2 devs
Time to Market: 4-6 semanas
```

---

## 📝 RESUMO EXECUTIVO

### Decisões Arquiteturais Chave

1. **PostgreSQL + PostGIS**
   - ACID compliance para transações financeiras
   - PostGIS para operações geoespaciais eficientes
   - Full-text search em português

2. **Redis**
   - Cache de queries geográficas (5min TTL)
   - Session storage
   - Rate limiting
   - Pub/Sub para notificações real-time

3. **FastAPI Async**
   - Alta performance com async/await
   - Type safety com Pydantic
   - Auto-documentação (OpenAPI)

4. **Localização Brasileira**
   - Validação de CPF/CNPJ
   - Formato de moeda (R$), datas, telefones
   - Timezone America/Sao_Paulo
   - Integração ViaCEP

5. **Multi-Tenancy**
   - Isolamento rigoroso por seller_id
   - Middleware de validação
   - Índices otimizados

### Próximos Passos

1. **Fase 1: Setup** (Semana 1-2)
   - Configurar ambiente com UV
   - Setup PostgreSQL + PostGIS
   - Setup Redis
   - Estrutura de projeto

2. **Fase 2: Core** (Semana 3-6)
   - Autenticação JWT
   - Models + Migrations
   - Sistema de geolocalização
   - Validações brasileiras

3. **Fase 3: Features** (Semana 7-10)
   - CRUD completo
   - Sistema de assinaturas
   - Integração de pagamento
   - Dashboards

4. **Fase 4: Launch** (Semana 11-12)
   - Testes
   - Deploy
   - Monitoramento
   - Beta testing

---

**Documento vivo - Atualizar conforme o projeto evolui**

*Última atualização: Outubro 2025*
*Versão: 1.0.0*
