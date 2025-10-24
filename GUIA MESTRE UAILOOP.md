# 🚀 GUIA MESTRE - [NOME_PROJETO]

> **Plataforma SaaS de Assinaturas para Vendedores Locais**  
> Stack: Python (FastAPI Async) + HTML/CSS/JavaScript  
> Banco: PostgreSQL + SQLAlchemy Async  
> Package Manager: UV  
> Data: Outubro 2025

---

## 🎨 IDENTIDADE VISUAL

**Paleta de Cores Principal:**
- **Verde Principal**: `#1DB954` (estilo Spotify)
- **Verde Escuro**: `#1AA34A`
- **Preto**: `#191414`
- **Cinza Escuro**: `#282828`
- **Branco**: `#FFFFFF`
- **Cinza Claro**: `#B3B3B3`

**Inspiração Visual:** Spotify, MongoDB - Clean, Moderno, Tech

---

## 📋 ÍNDICE

1. [Visão Geral do Projeto](#visão-geral)
2. [Proposta de Valor](#proposta-de-valor)
3. [Análise de Mercado](#análise-de-mercado)
4. [Análise Competitiva](#análise-competitiva)
5. [Modelo de Negócio](#modelo-de-negócio)
6. [Arquitetura Técnica](#arquitetura-técnica)
7. [Esquema do Banco de Dados](#banco-de-dados)
8. [MVP - Funcionalidades](#mvp-funcionalidades)
9. [Estrutura do Projeto](#estrutura-projeto)
10. [Roadmap de Desenvolvimento](#roadmap)
11. [Segurança e Multi-Tenancy](#segurança)
12. [APIs e Endpoints](#apis-endpoints)
13. [Próximos Passos](#próximos-passos)

---

## 🎯 VISÃO GERAL DO PROJETO {#visão-geral}

### Conceito
Plataforma SaaS multi-tenant que conecta vendedores locais (microempreendedores, pequenos negócios) com consumidores finais através de assinaturas recorrentes de produtos e serviços.

### Problema que Resolve

**Para Sellers (Vendedores):**
- Dificuldade de fidelização de clientes
- Imprevisibilidade de receita mensal
- Falta de plataforma acessível e simples
- Dependência de vendas pontuais

**Para Customers (Consumidores):**
- Necessidade de recomprar produtos perecíveis constantemente
- Falta de conveniência e perda de tempo
- Dificuldade de encontrar fornecedores locais confiáveis

### Diferencial Principal
Primeira plataforma brasileira focada em transformar vendedores locais em negócios de receita recorrente, conectando-os a clientes que precisam de produtos com frequência (semanal, quinzenal, mensal).

---

## 💡 PROPOSTA DE VALOR {#proposta-de-valor}

### Para Sellers (Vendedores)
- **Receita Previsível**: Transforme vendas pontuais em renda mensal garantida
- **Fidelização Automática**: Clientes assinam e renovam automaticamente
- **Zero Complexidade**: Plataforma pronta, sem necessidade de criar site próprio
- **Pagamentos Garantidos**: Receba antes de entregar
- **Dashboard Simples**: Gerencie tudo em um lugar

### Para Customers (Clientes)
- **Economia de Tempo**: Produtos chegam automaticamente
- **Produtos Frescos**: Fornecedores locais garantem qualidade
- **Previsibilidade**: Sabe exatamente o que vai receber
- **Apoio ao Local**: Fortalece negócios da sua região
- **Gestão Fácil**: Pause, altere ou cancele quando quiser

---

## 📊 ANÁLISE DE MERCADO {#análise-de-mercado}

### Contexto Brasileiro
- **16 milhões de MEIs** ativos no Brasil
- Mercado de clubes de assinatura movimenta **R$ 1+ bilhão/ano**
- **88%** dos consumidores pretendem aderir a nova assinatura nos próximos 6 meses
- Consumidores mantêm média de **4 assinaturas**, gastando **R$ 225/mês**
- Crescimento de **2.000%** em clubes de assinatura desde 2014

### Segmentos Prioritários (MVP)

1. **Alimentos Perecíveis**
   - Açougues (carnes semanais)
   - Padarias (pão diário/semanal)
   - Sacolões (hortifrúti semanal)
   - Peixarias (peixes frescos)

2. **Pet**
   - Petshops (ração mensal)
   - Produtos recorrentes (areia, petiscos)

3. **Produtos de Limpeza**
   - Recorrência mensal
   - Kits personalizados

4. **Bebidas**
   - Água mineral
   - Cervejas artesanais
   - Sucos naturais

### Oportunidade
**NÃO EXISTE concorrente direto** focado em vendedores locais + assinaturas de produtos essenciais. Oceano azul comprovado.

---

## 🏆 ANÁLISE COMPETITIVA {#análise-competitiva}

### Concorrentes Indiretos

| Plataforma | Modelo | Por que NÃO são concorrentes diretos |
|------------|--------|---------------------------------------|
| **Hub Home Box** | Marketplace de boxes surpresa | Foco em experiência/descoberta, não necessidade. Trabalha com clubes estabelecidos, não vendedores locais |
| **iFood/Rappi** | Delivery on-demand | Pedidos únicos, não assinaturas recorrentes |
| **Mercado Livre/Amazon** | E-commerce tradicional | Não têm foco em assinaturas nem em vendedores locais |
| **WhatsApp** | Venda direta | Sem automação, pagamentos ou gestão |

### Diferencial Competitivo

✅ **Foco exclusivo em vendedores locais**  
✅ **Modelo de assinatura (receita recorrente)**  
✅ **Proximidade geográfica** (entrega local, custos menores)  
✅ **Onboarding simplificado** para vendedores sem conhecimento técnico  
✅ **Produtos essenciais**, não experiência/surpresa  

---

## 💰 MODELO DE NEGÓCIO {#modelo-de-negócio}

### Estratégia de Monetização (Híbrida)

#### Fase 1 - MVP (0-6 meses)
- **0% de comissão** para primeiros 100 sellers (tração)
- Taxa fixa de **R$ 1,50 por transação**

#### Fase 2 - Crescimento (6-18 meses)
- **Comissão de 5-8%** sobre vendas
- **Planos opcionais:**

| Plano | Mensalidade | Comissão | Benefícios |
|-------|-------------|----------|------------|
| Básico | R$ 0 | 8% | Acesso básico |
| Pro | R$ 29,90 | 5% | Destaque + Analytics |
| Premium | R$ 79,90 | 3% | Marketing + Consultoria |

#### Fase 3 - Escala (18+ meses)
- Publicidade (sellers pagam para destaque)
- Serviços adicionais (fotos, social media)
- White label para outras plataformas

### Projeção Financeira (Ano 1)

**Cenário Conservador:**
- 50 sellers × R$ 500/mês × 6% comissão = **R$ 1.500/mês** = **R$ 18k/ano**

**Cenário Otimista:**
- 200 sellers × R$ 800/mês × 6% comissão + planos = **R$ 9.600/mês** = **R$ 115k/ano**

---

## 🏗️ ARQUITETURA TÉCNICA {#arquitetura-técnica}

### Stack Tecnológico Moderno (2025)

```
Package Management:
└── UV (ultrafast Python package installer)

Backend:
├── Python 3.12+
├── FastAPI 0.115+ (Async)
├── SQLAlchemy 2.0+ (Async ORM)
├── PostgreSQL 16+ (Banco)
├── Alembic (Migrations)
├── Pydantic 2.9+ (Validação & Serialização)
└── Python-Jose + Passlib (Auth)

Code Quality:
├── Black (Formatação)
├── isort (Imports)
├── Ruff (Linting)
└── mypy (Type checking)

Testing:
├── pytest
├── pytest-asyncio
└── httpx (async client)

Frontend:
├── HTML5
├── CSS3 (Tailwind via CDN)
├── JavaScript (ES6+)
└── Axios (HTTP requests)

Pagamentos:
├── Stripe (Recomendado - melhor API)
└── Asaas (Alternativa brasileira)

Infraestrutura:
├── Backend: Render.com / Railway / Fly.io
├── Frontend: Vercel / Netlify
├── Banco: Supabase / Neon.tech
└── Storage: Cloudinary (imagens)
```

### Por que UV?

```bash
# Instalação mais rápida (10-100x vs pip)
uv pip install fastapi

# Gestão de dependências moderna
uv add fastapi sqlalchemy

# Lock file automático
uv lock

# Sync rápido
uv sync
```

### Por que SQLAlchemy Async?

- **Performance**: Handles múltiplas requisições simultâneas
- **Escalabilidade**: Non-blocking I/O
- **Modernidade**: Padrão atual para novas aplicações
- **FastAPI**: Integração nativa com async

### Arquitetura Multi-Tenant (SaaS)

**Princípio:** Múltiplos sellers (tenants) usam o mesmo banco/aplicação, mas dados são isolados por `seller_id`.

**Regras Críticas:**
1. Todas as tabelas de dados de sellers devem ter coluna `seller_id`
2. Todas as queries devem filtrar por `seller_id`
3. Validar permissões antes de retornar dados
4. Usar índices em `seller_id` para performance

---

## 🗄️ ESQUEMA DO BANCO DE DADOS {#banco-de-dados}

### Tabelas Principais (com SKU)

#### 1. `users` - Autenticação Central
```sql
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL CHECK (role IN ('customer', 'seller', 'admin')),
    is_active BOOLEAN DEFAULT TRUE,
    email_verified BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
```

#### 2. `sellers` - Vendedores (Tenants)
```sql
CREATE TABLE sellers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    
    -- Identificação
    business_document VARCHAR(20) UNIQUE NOT NULL, -- CNPJ ou CPF
    business_name VARCHAR(255) NOT NULL,
    slug VARCHAR(100) UNIQUE NOT NULL,
    
    -- Detalhes
    description TEXT,
    category VARCHAR(50),
    logo_url TEXT,
    banner_url TEXT,
    
    -- Contato
    phone VARCHAR(20),
    whatsapp VARCHAR(20),
    address JSONB NOT NULL,
    
    -- Business Logic
    plan_type VARCHAR(20) DEFAULT 'free' CHECK (plan_type IN ('free', 'basic', 'pro', 'premium')),
    commission_rate DECIMAL(5,2) DEFAULT 8.00,
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'active', 'suspended', 'cancelled')),
    
    -- Metadata
    approved_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_sellers_document ON sellers(business_document);
CREATE INDEX idx_sellers_slug ON sellers(slug);
CREATE INDEX idx_sellers_status ON sellers(status);
CREATE INDEX idx_sellers_category ON sellers(category);
```

#### 3. `customers` - Clientes Finais
```sql
CREATE TABLE customers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    
    -- Identificação
    name VARCHAR(255) NOT NULL,
    cpf VARCHAR(11),
    
    -- Contato
    phone VARCHAR(20) NOT NULL,
    whatsapp VARCHAR(20),
    address JSONB NOT NULL,
    
    -- Metadata
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_customers_user_id ON customers(user_id);
CREATE INDEX idx_customers_phone ON customers(phone);
```

#### 4. `products` - Produtos com SKU
```sql
CREATE TABLE products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    seller_id UUID REFERENCES sellers(id) ON DELETE CASCADE NOT NULL, -- ISOLAMENTO!
    
    -- Identificação (SKU Pattern)
    sku VARCHAR(50) UNIQUE NOT NULL, -- Ex: SELLER123-PROD-001
    name VARCHAR(255) NOT NULL,
    slug VARCHAR(255),
    
    -- Detalhes
    description TEXT,
    category VARCHAR(50),
    
    -- Pricing
    base_price DECIMAL(10,2) NOT NULL,
    compare_at_price DECIMAL(10,2), -- Preço "de"
    
    -- Media
    image_url TEXT,
    images JSONB, -- Array de URLs
    
    -- Inventory
    track_inventory BOOLEAN DEFAULT FALSE,
    stock_quantity INTEGER,
    
    -- Status
    is_active BOOLEAN DEFAULT TRUE,
    
    -- Metadata
    metadata JSONB, -- Dados extras flexíveis
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_products_seller_id ON products(seller_id); -- CRÍTICO!
CREATE INDEX idx_products_sku ON products(sku);
CREATE INDEX idx_products_category ON products(category);
CREATE INDEX idx_products_is_active ON products(is_active);
```

#### 5. `subscription_plans` - Planos de Assinatura
```sql
CREATE TABLE subscription_plans (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    product_id UUID REFERENCES products(id) ON DELETE CASCADE NOT NULL,
    
    -- Identificação
    name VARCHAR(100) NOT NULL, -- Ex: "Semanal", "Mensal"
    description TEXT,
    
    -- Recorrência
    frequency VARCHAR(20) NOT NULL CHECK (frequency IN ('daily', 'weekly', 'biweekly', 'monthly', 'quarterly', 'yearly')),
    interval_days INTEGER NOT NULL, -- 1, 7, 14, 30, 90, 365
    
    -- Pricing
    price DECIMAL(10,2) NOT NULL,
    discount_percentage DECIMAL(5,2) DEFAULT 0,
    
    -- Features
    features JSONB, -- Lista de benefícios
    
    -- Status
    is_active BOOLEAN DEFAULT TRUE,
    
    -- Metadata
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_subscription_plans_product_id ON subscription_plans(product_id);
CREATE INDEX idx_subscription_plans_frequency ON subscription_plans(frequency);
```

#### 6. `subscriptions` - Assinaturas Ativas
```sql
CREATE TABLE subscriptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID REFERENCES customers(id) ON DELETE CASCADE NOT NULL,
    plan_id UUID REFERENCES subscription_plans(id) NOT NULL,
    
    -- Status
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'paused', 'cancelled', 'expired')),
    
    -- Datas
    start_date DATE NOT NULL,
    next_billing_date DATE NOT NULL,
    next_delivery_date DATE,
    
    -- Cancelamento
    paused_at TIMESTAMPTZ,
    cancelled_at TIMESTAMPTZ,
    cancellation_reason TEXT,
    
    -- Metadata
    metadata JSONB, -- Dados extras (preferências, notas)
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_subscriptions_customer_id ON subscriptions(customer_id);
CREATE INDEX idx_subscriptions_plan_id ON subscriptions(plan_id);
CREATE INDEX idx_subscriptions_status ON subscriptions(status);
CREATE INDEX idx_subscriptions_next_billing_date ON subscriptions(next_billing_date);
```

#### 7. `payments` - Pagamentos
```sql
CREATE TABLE payments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    subscription_id UUID REFERENCES subscriptions(id) ON DELETE CASCADE NOT NULL,
    
    -- Valores
    amount DECIMAL(10,2) NOT NULL,
    platform_fee DECIMAL(10,2) NOT NULL,
    seller_amount DECIMAL(10,2) NOT NULL,
    
    -- Status
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'paid', 'failed', 'refunded', 'disputed')),
    
    -- Método de Pagamento
    payment_method VARCHAR(20) CHECK (payment_method IN ('credit_card', 'debit_card', 'pix', 'boleto')),
    
    -- Gateway
    gateway VARCHAR(50), -- 'stripe', 'asaas'
    gateway_payment_id VARCHAR(255),
    gateway_customer_id VARCHAR(255),
    
    -- Datas
    paid_at TIMESTAMPTZ,
    refunded_at TIMESTAMPTZ,
    
    -- Metadata
    metadata JSONB, -- Dados extras do gateway
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_payments_subscription_id ON payments(subscription_id);
CREATE INDEX idx_payments_status ON payments(status);
CREATE INDEX idx_payments_gateway_payment_id ON payments(gateway_payment_id);
CREATE INDEX idx_payments_paid_at ON payments(paid_at);
```

#### 8. `deliveries` - Entregas
```sql
CREATE TABLE deliveries (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    subscription_id UUID REFERENCES subscriptions(id) ON DELETE CASCADE NOT NULL,
    
    -- Datas
    scheduled_date DATE NOT NULL,
    delivered_at TIMESTAMPTZ,
    
    -- Status
    status VARCHAR(20) DEFAULT 'scheduled' CHECK (status IN ('scheduled', 'preparing', 'in_transit', 'delivered', 'failed', 'cancelled')),
    
    -- Detalhes
    tracking_code VARCHAR(100),
    delivery_method VARCHAR(50), -- 'own_delivery', 'courier', 'pickup'
    notes TEXT,
    
    -- Proof of Delivery
    signature_url TEXT,
    photo_url TEXT,
    
    -- Metadata
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_deliveries_subscription_id ON deliveries(subscription_id);
CREATE INDEX idx_deliveries_scheduled_date ON deliveries(scheduled_date);
CREATE INDEX idx_deliveries_status ON deliveries(status);
```

### Diagrama de Relacionamentos

```
users (1) ─────> (1) sellers ─────> (*) products ─────> (*) subscription_plans
  │                                                              │
  │                                                              │
  └──────> (1) customers ─────> (*) subscriptions <─────────────┘
                                        │
                                        ├────> (*) payments
                                        └────> (*) deliveries
```

### Função para Gerar SKU

```sql
-- Função para gerar SKU automático
CREATE OR REPLACE FUNCTION generate_sku(seller_slug TEXT, product_name TEXT)
RETURNS TEXT AS $$
DECLARE
    base_sku TEXT;
    counter INTEGER := 1;
    final_sku TEXT;
BEGIN
    -- Criar base do SKU: SELLERNAME-PRODNAME
    base_sku := UPPER(
        REGEXP_REPLACE(seller_slug, '[^a-zA-Z0-9]', '', 'g')
    ) || '-' || 
    UPPER(
        REGEXP_REPLACE(LEFT(product_name, 10), '[^a-zA-Z0-9]', '', 'g')
    );
    
    -- Adicionar contador único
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

## 🛠️ MVP - FUNCIONALIDADES {#mvp-funcionalidades}

### Para Customers (Clientes)

**Essenciais:**
- [ ] Cadastro/Login (email + senha)
- [ ] Busca por CEP/localização para sellers próximos
- [ ] Catálogo de produtos/assinaturas
- [ ] Sistema de assinatura (frequência: semanal/quinzenal/mensal)
- [ ] Checkout com pagamento recorrente
- [ ] Área do cliente (gerenciar assinaturas)
- [ ] Pausar/Cancelar assinatura
- [ ] Histórico de pedidos

**Desejáveis (v2):**
- Sistema de avaliações
- Chat com seller
- Notificações de entrega

### Para Sellers (Vendedores)

**Essenciais:**
- [ ] Cadastro com validação de CNPJ/CPF
- [ ] Dashboard simples (vendas, assinantes, receita)
- [ ] Cadastro de produtos (SKU auto-gerado)
- [ ] Configuração de planos de assinatura
- [ ] Notificações de novos assinantes
- [ ] Marcar entregas como concluídas
- [ ] Gerenciar produtos (ativar/desativar)

**Desejáveis (v2):**
- Analytics avançado
- Gestão de estoque
- Envio de mensagens aos clientes

### Para Admin (Plataforma)

**Essenciais:**
- [ ] Painel administrativo
- [ ] Aprovar/Reprovar sellers cadastrados
- [ ] Gestão de comissões
- [ ] Analytics básico (GMV, usuários, assinaturas)
- [ ] Suporte/Tickets

---

## 📁 ESTRUTURA DO PROJETO {#estrutura-projeto}

```
[nome-projeto]/
│
├── pyproject.toml                 # UV config
├── uv.lock                        # Lock file
├── .env.example
├── .gitignore
├── README.md
│
├── alembic/                       # Database migrations
│   ├── versions/
│   ├── env.py
│   └── alembic.ini
│
├── app/
│   ├── __init__.py
│   ├── main.py                    # FastAPI app entry point
│   ├── config.py                  # Settings (Pydantic Settings)
│   ├── database.py                # AsyncEngine, AsyncSession
│   │
│   ├── api/                       # API layer
│   │   ├── __init__.py
│   │   ├── deps.py                # Dependencies (get_db, get_current_user)
│   │   │
│   │   └── v1/                    # API versioning
│   │       ├── __init__.py
│   │       ├── router.py          # Main API router
│   │       │
│   │       └── endpoints/         # Route handlers
│   │           ├── __init__.py
│   │           ├── auth.py
│   │           ├── sellers.py
│   │           ├── customers.py
│   │           ├── products.py
│   │           ├── subscriptions.py
│   │           ├── payments.py
│   │           └── admin.py
│   │
│   ├── core/                      # Core functionality
│   │   ├── __init__.py
│   │   ├── security.py            # JWT, password hashing
│   │   ├── config.py              # Settings
│   │   └── events.py              # Startup/shutdown events
│   │
│   ├── models/                    # SQLAlchemy models (async)
│   │   ├── __init__.py
│   │   ├── base.py                # Base model
│   │   ├── user.py
│   │   ├── seller.py
│   │   ├── customer.py
│   │   ├── product.py
│   │   ├── subscription.py
│   │   ├── payment.py
│   │   └── delivery.py
│   │
│   ├── schemas/                   # Pydantic models (v2)
│   │   ├── __init__.py
│   │   ├── user.py
│   │   ├── seller.py
│   │   ├── customer.py
│   │   ├── product.py
│   │   ├── subscription.py
│   │   ├── payment.py
│   │   └── common.py              # Shared schemas
│   │
│   ├── services/                  # Business logic
│   │   ├── __init__.py
│   │   ├── auth_service.py
│   │   ├── seller_service.py
│   │   ├── product_service.py
│   │   ├── subscription_service.py
│   │   ├── payment_service.py
│   │   ├── notification_service.py
│   │   └── sku_service.py         # SKU generation
│   │
│   ├── repositories/              # Data access layer
│   │   ├── __init__.py
│   │   ├── base.py                # Base repository (async)
│   │   ├── user_repository.py
│   │   ├── seller_repository.py
│   │   ├── product_repository.py
│   │   └── subscription_repository.py
│   │
│   └── utils/                     # Utilities
│       ├── __init__.py
│       ├── email.py
│       ├── validators.py
│       └── helpers.py
│
├── tests/
│   ├── __init__.py
│   ├── conftest.py                # Pytest fixtures
│   ├── test_auth.py
│   ├── test_sellers.py
│   ├── test_products.py
│   ├── test_subscriptions.py
│   └── test_payments.py
│
└── frontend/
    ├── index.html
    ├── login.html
    ├── cadastro.html
    ├── dashboard-seller.html
    ├── dashboard-customer.html
    ├── produtos.html
    ├── checkout.html
    │
    └── assets/
        ├── css/
        │   └── style.css          # Cores: Verde #1DB954 + Preto #191414
        ├── js/
        │   ├── main.js
        │   ├── auth.js
        │   ├── subscriptions.js
        │   └── utils.js
        └── img/
            └── logo.svg
```

---

## 🛣️ ROADMAP DE DESENVOLVIMENTO {#roadmap}

### Sprint 0: Setup Moderno (3-4 dias)

**Objetivos:**
- Setup UV + Python 3.12
- Estrutura de projeto com boas práticas
- Tools (black, isort, ruff, pytest)

**Comandos:**
```bash
# Instalar UV
curl -LsSf https://astral.sh/uv/install.sh | sh

# Criar projeto
mkdir [nome-projeto]
cd [nome-projeto]

# Inicializar projeto
uv init

# Adicionar dependências
uv add fastapi uvicorn[standard]
uv add "sqlalchemy[asyncio]" asyncpg alembic
uv add "pydantic[email]" pydantic-settings
uv add python-jose[cryptography] passlib[bcrypt]

# Dev dependencies
uv add --dev pytest pytest-asyncio httpx
uv add --dev black isort ruff mypy
uv add --dev pre-commit

# Lock dependencies
uv lock
```

**Criar pyproject.toml:**
```toml
[project]
name = "[nome-projeto]"
version = "0.1.0"
description = "Plataforma SaaS de Assinaturas para Vendedores Locais"
requires-python = ">=3.12"
dependencies = [
    "fastapi>=0.115.0",
    "uvicorn[standard]>=0.30.0",
    "sqlalchemy[asyncio]>=2.0.35",
    "asyncpg>=0.29.0",
    "alembic>=1.13.0",
    "pydantic>=2.9.0",
    "pydantic-settings>=2.5.2",
    "python-jose[cryptography]>=3.3.0",
    "passlib[bcrypt]>=1.7.4",
    "python-multipart>=0.0.9",
]

[project.optional-dependencies]
dev = [
    "pytest>=8.3.0",
    "pytest-asyncio>=0.24.0",
    "httpx>=0.27.0",
    "black>=24.8.0",
    "isort>=5.13.2",
    "ruff>=0.6.0",
    "mypy>=1.11.0",
    "pre-commit>=3.8.0",
]

[tool.black]
line-length = 100
target-version = ['py312']

[tool.isort]
profile = "black"
line_length = 100

[tool.ruff]
line-length = 100
target-version = "py312"

[tool.pytest.ini_options]
asyncio_mode = "auto"
testpaths = ["tests"]

[tool.mypy]
python_version = "3.12"
strict = true
```

### Sprint 1-2: Fundação Async (Semanas 1-4)

**Objetivos:**
- Banco de dados PostgreSQL + SQLAlchemy Async
- Autenticação JWT
- CRUD base funcionando

**Exemplo de Model (SQLAlchemy Async):**
```python
# app/models/seller.py
from sqlalchemy import String, Boolean, DECIMAL, Text, Index
from sqlalchemy.orm import Mapped, mapped_column, relationship
from sqlalchemy.dialects.postgresql import UUID, JSONB
from datetime import datetime
import uuid

from app.models.base import Base

class Seller(Base):
    __tablename__ = "sellers"
    
    # Primary Key
    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4
    )
    
    # Foreign Keys
    user_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("users.id", ondelete="CASCADE")
    )
    
    # Business Info
    business_document: Mapped[str] = mapped_column(String(20), unique=True, index=True)
    business_name: Mapped[str] = mapped_column(String(255))
    slug: Mapped[str] = mapped_column(String(100), unique=True, index=True)
    description: Mapped[str | None] = mapped_column(Text)
    category: Mapped[str | None] = mapped_column(String(50), index=True)
    
    # Media
    logo_url: Mapped[str | None] = mapped_column(Text)
    banner_url: Mapped[str | None] = mapped_column(Text)
    
    # Contact
    phone: Mapped[str | None] = mapped_column(String(20))
    whatsapp: Mapped[str | None] = mapped_column(String(20))
    address: Mapped[dict] = mapped_column(JSONB)
    
    # Business Logic
    plan_type: Mapped[str] = mapped_column(String(20), default="free")
    commission_rate: Mapped[float] = mapped_column(DECIMAL(5, 2), default=8.00)
    status: Mapped[str] = mapped_column(String(20), default="pending", index=True)
    
    # Timestamps
    approved_at: Mapped[datetime | None]
    created_at: Mapped[datetime] = mapped_column(default=datetime.utcnow)
    updated_at: Mapped[datetime] = mapped_column(
        default=datetime.utcnow,
        onupdate=datetime.utcnow
    )
    
    # Relationships
    user = relationship("User", back_populates="seller")
    products = relationship("Product", back_populates="seller", cascade="all, delete-orphan")
    
    __table_args__ = (
        Index("idx_sellers_status_category", "status", "category"),
    )
```

**Exemplo de Schema (Pydantic 2):**
```python
# app/schemas/seller.py
from pydantic import BaseModel, Field, ConfigDict, field_validator
from datetime import datetime
import uuid

class SellerBase(BaseModel):
    business_name: str = Field(..., min_length=3, max_length=255)
    business_document: str = Field(..., min_length=11, max_length=20)
    slug: str | None = None
    description: str | None = None
    category: str | None = None
    phone: str | None = None
    address: dict

class SellerCreate(SellerBase):
    @field_validator("business_document")
    @classmethod
    def validate_document(cls, v: str) -> str:
        # Remove caracteres especiais
        clean = "".join(filter(str.isdigit, v))
        if len(clean) not in (11, 14):
            raise ValueError("Documento inválido")
        return clean

class SellerUpdate(BaseModel):
    business_name: str | None = None
    description: str | None = None
    category: str | None = None
    logo_url: str | None = None
    phone: str | None = None
    address: dict | None = None

class SellerResponse(SellerBase):
    id: uuid.UUID
    user_id: uuid.UUID
    slug: str
    logo_url: str | None
    plan_type: str
    status: str
    created_at: datetime
    
    model_config = ConfigDict(from_attributes=True)
```

**Exemplo de Repository (Async):**
```python
# app/repositories/seller_repository.py
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from typing import Optional, List
import uuid

from app.models.seller import Seller
from app.repositories.base import BaseRepository

class SellerRepository(BaseRepository[Seller]):
    def __init__(self, session: AsyncSession):
        super().__init__(Seller, session)
    
    async def get_by_slug(self, slug: str) -> Optional[Seller]:
        """Get seller by slug"""
        result = await self.session.execute(
            select(Seller).where(Seller.slug == slug)
        )
        return result.scalar_one_or_none()
    
    async def get_by_document(self, document: str) -> Optional[Seller]:
        """Get seller by business document"""
        result = await self.session.execute(
            select(Seller).where(Seller.business_document == document)
        )
        return result.scalar_one_or_none()
    
    async def list_active_sellers(
        self, 
        category: Optional[str] = None,
        limit: int = 50,
        offset: int = 0
    ) -> List[Seller]:
        """List active sellers with optional category filter"""
        query = select(Seller).where(Seller.status == "active")
        
        if category:
            query = query.where(Seller.category == category)
        
        query = query.offset(offset).limit(limit)
        result = await self.session.execute(query)
        return list(result.scalars().all())
```

**Exemplo de Endpoint (FastAPI Async):**
```python
# app/api/v1/endpoints/sellers.py
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from typing import List

from app.api.deps import get_db, get_current_user
from app.schemas.seller import SellerCreate, SellerResponse
from app.services.seller_service import SellerService

router = APIRouter()

@router.post("/", response_model=SellerResponse, status_code=status.HTTP_201_CREATED)
async def create_seller(
    seller_in: SellerCreate,
    current_user = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Create new seller account"""
    service = SellerService(db)
    
    # Check if user already has a seller account
    existing = await service.get_by_user_id(current_user.id)
    if existing:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="User already has a seller account"
        )
    
    seller = await service.create_seller(current_user.id, seller_in)
    return seller

@router.get("/{seller_id}", response_model=SellerResponse)
async def get_seller(
    seller_id: str,
    db: AsyncSession = Depends(get_db)
):
    """Get seller by ID"""
    service = SellerService(db)
    seller = await service.get_by_id(seller_id)
    
    if not seller:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Seller not found"
        )
    
    return seller
```

### Sprint 3-4: Produtos & SKU (Semanas 5-8)

**Tarefas:**
- [ ] Implementar sistema de SKU automático
- [ ] CRUD de produtos com isolamento por seller_id
- [ ] Upload de imagens (Cloudinary)
- [ ] Planos de assinatura
- [ ] Frontend: catálogo de produtos

### Sprint 5-6: Assinaturas & Pagamentos (Semanas 9-12)

**Tarefas:**
- [ ] Sistema de assinaturas
- [ ] Integração Stripe/Asaas
- [ ] Webhooks de pagamento
- [ ] Cálculo de comissões
- [ ] Dashboard seller e customer

### Sprint 7: Beta Testing (Semanas 13-14)

**Tarefas:**
- [ ] Testes com 5-10 sellers beta
- [ ] 30 clientes beta
- [ ] Correção de bugs
- [ ] Otimização

### Sprint 8: Lançamento (Semanas 15-16)

**Tarefas:**
- [ ] Deploy produção
- [ ] Landing page
- [ ] Marketing local
- [ ] Suporte ativo

---

## 🔒 SEGURANÇA E MULTI-TENANCY {#segurança}

### Regras de Isolamento (Async)

```python
# ❌ ERRADO - Vulnerável
async def get_products(db: AsyncSession):
    result = await db.execute(select(Product))
    return result.scalars().all()

# ✅ CORRETO - Isolado por tenant
async def get_products(db: AsyncSession, seller_id: uuid.UUID):
    result = await db.execute(
        select(Product).where(Product.seller_id == seller_id)
    )
    return result.scalars().all()
```

### Middleware de Tenant (Async)

```python
# app/api/deps.py
from fastapi import Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession

async def get_current_seller(
    current_user = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
) -> Seller:
    """Get current seller from authenticated user"""
    if current_user.role != "seller":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Not a seller account"
        )
    
    result = await db.execute(
        select(Seller).where(Seller.user_id == current_user.id)
    )
    seller = result.scalar_one_or_none()
    
    if not seller:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Seller profile not found"
        )
    
    return seller
```

### Checklist de Segurança

- [ ] Sempre validar `seller_id` antes de retornar dados
- [ ] Usar índices em `seller_id` para performance
- [ ] Senhas hasheadas com bcrypt (12+ rounds)
- [ ] JWT com expiração (15min access, 7d refresh)
- [ ] HTTPS obrigatório em produção
- [ ] Rate limiting nas APIs
- [ ] CORS configurado corretamente
- [ ] Validação de entrada com Pydantic 2
- [ ] SQL injection prevenido (SQLAlchemy ORM)
- [ ] Async: usar `asyncio.gather()` com cuidado

---

## 🌐 APIs E ENDPOINTS {#apis-endpoints}

### Autenticação

```
POST   /api/v1/auth/register           # Criar usuário
POST   /api/v1/auth/login              # Login (retorna JWT)
POST   /api/v1/auth/refresh            # Refresh token
POST   /api/v1/auth/logout             # Logout
GET    /api/v1/auth/me                 # Dados do usuário atual
```

### Sellers

```
POST   /api/v1/sellers                 # Criar seller
GET    /api/v1/sellers/{id}            # Obter seller
PUT    /api/v1/sellers/{id}            # Atualizar seller
GET    /api/v1/sellers/search          # Buscar por CEP/categoria
GET    /api/v1/sellers/me/dashboard    # Dashboard do seller logado
GET    /api/v1/sellers/slug/{slug}     # Obter por slug
```

### Produtos (com SKU)

```
POST   /api/v1/products                # Criar produto (SKU auto)
GET    /api/v1/products/{id}           # Obter produto
GET    /api/v1/products/sku/{sku}      # Obter por SKU
PUT    /api/v1/products/{id}           # Atualizar produto
DELETE /api/v1/products/{id}           # Deletar produto
GET    /api/v1/products                # Listar (filtrado por seller)
GET    /api/v1/sellers/{id}/products   # Produtos de um seller
```

### Exemplo de Response (JSON)

```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "business_name": "Açougue do João",
  "slug": "acougue-do-joao",
  "category": "alimentos",
  "logo_url": "https://cdn.example.com/logo.jpg",
  "products": [
    {
      "id": "123e4567-e89b-12d3-a456-426614174000",
      "sku": "ACOUGUE-CARNESOL-001",
      "name": "Carne de Sol - 1kg",
      "base_price": 45.90,
      "image_url": "https://cdn.example.com/carne.jpg",
      "subscription_plans": [
        {
          "id": "plan-001",
          "frequency": "weekly",
          "interval_days": 7,
          "price": 42.90,
          "discount_percentage": 6.5
        }
      ]
    }
  ]
}
```

---

## 🚀 PRÓXIMOS PASSOS {#próximos-passos}

### Semana 1: Validação

- [ ] Entrevistar 20 vendedores locais
- [ ] Criar landing page com cores da marca (Verde #1DB954 + Preto)
- [ ] Meta: 20+ cadastros na lista de espera

### Semana 2: Setup Moderno

```bash
# Instalar UV
curl -LsSf https://astral.sh/uv/install.sh | sh

# Criar projeto
uv init [nome-projeto]
cd [nome-projeto]

# Adicionar dependências
uv add fastapi "sqlalchemy[asyncio]" asyncpg
uv add --dev pytest pytest-asyncio black isort ruff

# Setup pre-commit
cat > .pre-commit-config.yaml << EOF
repos:
  - repo: https://github.com/psf/black
    rev: 24.8.0
    hooks:
      - id: black
  
  - repo: https://github.com/pycqa/isort
    rev: 5.13.2
    hooks:
      - id: isort
  
  - repo: https://github.com/astral-sh/ruff-pre-commit
    rev: v0.6.0
    hooks:
      - id: ruff
EOF

pre-commit install
```

### Semana 3-4: Fundação Async

- [ ] Database models (async)
- [ ] Repositories (async)
- [ ] Authentication JWT
- [ ] Testes (pytest-asyncio)

### Semana 5-12: MVP Completo

- [ ] Sistema de SKU
- [ ] CRUD produtos e assinaturas
- [ ] Integração pagamento
- [ ] Dashboards (seller + customer)

---

## 📚 RECURSOS E REFERÊNCIAS

### Documentação
- **FastAPI**: https://fastapi.tiangolo.com/
- **SQLAlchemy Async**: https://docs.sqlalchemy.org/en/20/orm/extensions/asyncio.html
- **Pydantic 2**: https://docs.pydantic.dev/latest/
- **UV**: https://github.com/astral-sh/uv

### Ferramentas
- **Black**: https://black.readthedocs.io/
- **isort**: https://pycqa.github.io/isort/
- **Ruff**: https://github.com/astral-sh/ruff
- **pytest-asyncio**: https://pytest-asyncio.readthedocs.io/

---

## 🎨 IDENTIDADE VISUAL - CSS

```css
/* assets/css/style.css */
:root {
  /* Cores principais */
  --color-primary: #1DB954; /* Verde Spotify */
  --color-primary-dark: #1AA34A;
  --color-black: #191414;
  --color-gray-dark: #282828;
  --color-gray-light: #B3B3B3;
  --color-white: #FFFFFF;
  
  /* Espaçamentos */
  --spacing-xs: 4px;
  --spacing-sm: 8px;
  --spacing-md: 16px;
  --spacing-lg: 24px;
  --spacing-xl: 32px;
}

body {
  font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
  background-color: var(--color-black);
  color: var(--color-white);
}

.btn-primary {
  background-color: var(--color-primary);
  color: var(--color-black);
  font-weight: 600;
  transition: background-color 0.2s;
}

.btn-primary:hover {
  background-color: var(--color-primary-dark);
}
```

---

## 📝 NOTAS FINAIS

### Convenções
- Python: PEP 8 + Black
- Async/await em TODAS as operações de I/O
- Type hints obrigatórios
- Pydantic 2 para validações
- SKU pattern: `SELLER-PRODUCT-NNN`

### Prioridades
1. ✅ **Async first**: Performance e escalabilidade
2. ✅ **Type safety**: mypy + Pydantic 2
3. ✅ **Code quality**: black + isort + ruff
4. ✅ **Testing**: pytest-asyncio (70%+ coverage)
5. ✅ **Multi-tenancy**: Isolamento por seller_id

---

**Este documento é um guia vivo. Atualize conforme o projeto evolui!**

*Última atualização: Outubro 2025*
*Versão: 2.0.0 (Modernizado com UV, Async, Pydantic 2)*
