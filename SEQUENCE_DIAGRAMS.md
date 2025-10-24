# 📊 DIAGRAMAS DE SEQUÊNCIA - UAILOOP

> Fluxos detalhados de interação dos usuários com o sistema
> Plataforma SaaS Multi-Tenant de Assinaturas para Vendedores Locais
> Data: Outubro 2025

---

## 📑 ÍNDICE

1. [Cadastro de Vendedor](#1-cadastro-de-vendedor)
2. [Assinatura de Cliente](#2-assinatura-de-cliente)
3. [Pagamento Recorrente Mensal](#3-pagamento-recorrente-mensal)
4. [Busca Geolocalizada de Vendedores](#4-busca-geolocalizada-de-vendedores)
5. [Cancelamento de Assinatura](#5-cancelamento-de-assinatura)
6. [Webhook de Pagamento (Pagar.me)](#6-webhook-de-pagamento-pagarme)
7. [Login e Autenticação JWT](#7-login-e-autenticação-jwt)
8. [Atualização de Geolocalização](#8-atualização-de-geolocalização)

---

## 1. CADASTRO DE VENDEDOR

Fluxo completo de cadastro de um novo vendedor na plataforma, incluindo validação de CNPJ, geolocalização via CEP e criação de conta.

```mermaid
sequenceDiagram
    actor Vendedor
    participant Frontend
    participant API as FastAPI
    participant Validator as BR Validators
    participant ViaCEP as ViaCEP API
    participant PostGIS as PostgreSQL+PostGIS
    participant Redis
    participant Queue as RabbitMQ
    participant Celery as Celery Worker
    participant Email as Email Service

    Note over Vendedor,Email: 1. Preenchimento de Formulário
    Vendedor->>Frontend: Preenche formulário de cadastro
    Note right of Frontend: Nome, Email, Senha<br/>CNPJ, CEP, Telefone<br/>Descrição, Categoria

    Frontend->>API: POST /api/v1/sellers/register
    Note right of API: Body: {<br/>  email, password,<br/>  business_name,<br/>  business_document,<br/>  cep, phone<br/>}

    Note over API,PostGIS: 2. Validações

    API->>Validator: validate_cnpj(business_document)
    Note right of Validator: Suporta numérico (legado)<br/>e alfanumérico (2026+)

    alt CNPJ Inválido
        Validator-->>API: False
        API-->>Frontend: 400 Bad Request
        Frontend-->>Vendedor: "CNPJ inválido"
    end

    Validator-->>API: True ✓

    API->>PostGIS: SELECT business_document
    Note right of PostGIS: Verifica se CNPJ<br/>já está cadastrado

    alt CNPJ Já Existe
        PostGIS-->>API: EXISTS
        API-->>Frontend: 409 Conflict
        Frontend-->>Vendedor: "CNPJ já cadastrado"
    end

    PostGIS-->>API: NOT EXISTS ✓

    Note over API,ViaCEP: 3. Busca Geolocalização

    API->>Redis: GET cep:{cep}

    alt Cache Hit
        Redis-->>API: Cached coordinates
    else Cache Miss
        API->>ViaCEP: GET /{cep}/json/
        ViaCEP-->>API: {logradouro, bairro, cidade, estado, lat, lng}
        API->>Redis: SET cep:{cep} (TTL 30d)
    end

    Note over API,PostGIS: 4. Criação da Conta

    API->>API: hash_password(password)
    Note right of API: Bcrypt, 12 rounds

    API->>PostGIS: BEGIN TRANSACTION

    API->>PostGIS: INSERT INTO users
    Note right of PostGIS: email, password_hash,<br/>role='seller'
    PostGIS-->>API: user_id

    API->>PostGIS: INSERT INTO sellers
    Note right of PostGIS: user_id, business_document,<br/>business_name, cep,<br/>location: ST_SetSRID(<br/>  ST_MakePoint(lng, lat),<br/>  4326<br/>)

    PostGIS-->>API: seller_id

    API->>PostGIS: COMMIT TRANSACTION

    Note over Queue,Email: 5. Processamento Assíncrono

    API->>Queue: Publish message
    Note right of Queue: Queue: critical<br/>Task: send_welcome_email<br/>Task: notify_admin

    API-->>Frontend: 201 Created
    Note right of API: {<br/>  seller_id,<br/>  status: "pending",<br/>  message: "Aguardando aprovação"<br/>}

    Frontend-->>Vendedor: "Cadastro realizado!<br/>Aguarde aprovação"

    Note over Celery,Email: 6. Background Tasks

    Queue->>Celery: Consume message
    Celery->>Email: send_welcome_email()
    Email-->>Celery: Sent ✓

    Celery->>Email: notify_admin_new_seller()
    Email-->>Celery: Sent ✓

    Note over Vendedor,Email: Vendedor aguarda aprovação manual
```

### Detalhes Técnicos

**Validações Realizadas:**
- ✅ CNPJ válido (formato numérico ou alfanumérico 2026)
- ✅ CNPJ único no sistema
- ✅ Email único
- ✅ CEP válido (8 dígitos)
- ✅ Senha forte (min 8 caracteres)

**Cache Strategy:**
- CEP → Coordenadas: 30 dias (dados raramente mudam)

**Security:**
- Password hashing: Bcrypt com 12 rounds
- CNPJ armazenado sem formatação (apenas A-Z0-9)

**Estado Inicial:**
- Status: `pending` (aguarda aprovação manual)
- Plan: `free`

---

## 2. ASSINATURA DE CLIENTE

Fluxo completo de um cliente assinando um produto de um vendedor, incluindo criação de conta, validação de geolocalização, processamento de pagamento via Pagar.me e criação da assinatura.

```mermaid
sequenceDiagram
    actor Cliente
    participant Frontend
    participant API as FastAPI
    participant Auth as Auth Service
    participant Geo as Geo Service
    participant PostGIS as PostgreSQL+PostGIS
    participant Pagarme as Pagar.me API
    participant Queue as RabbitMQ
    participant Celery as Celery Worker
    participant Notification

    Note over Cliente,PostGIS: 1. Cliente Descobre Produto

    Cliente->>Frontend: Acessa página do produto
    Frontend->>API: GET /api/v1/products/{product_id}
    API->>PostGIS: SELECT product, seller
    PostGIS-->>API: Product details
    API-->>Frontend: Product + Seller info
    Frontend-->>Cliente: Exibe produto

    Note over Cliente,Auth: 2. Login ou Cadastro

    alt Cliente Novo
        Cliente->>Frontend: Clica "Assinar"
        Frontend-->>Cliente: Solicita cadastro
        Cliente->>Frontend: Preenche dados
        Note right of Frontend: Nome, Email, CPF<br/>Senha, CEP, Telefone

        Frontend->>API: POST /api/v1/customers/register
        API->>PostGIS: INSERT INTO users, customers
        PostGIS-->>API: customer_id
        API->>Auth: generate_jwt_tokens()
        Auth-->>API: access_token, refresh_token
        API-->>Frontend: 201 + tokens
        Frontend->>Frontend: Store tokens
    else Cliente Existente
        Cliente->>Frontend: Faz login
        Frontend->>API: POST /api/v1/auth/login
        API->>Auth: authenticate(email, password)
        Auth->>PostGIS: SELECT user
        PostGIS-->>Auth: user + hashed_password
        Auth->>Auth: verify_password()
        Auth-->>API: access_token, refresh_token
        API-->>Frontend: 200 + tokens
    end

    Note over Geo,PostGIS: 3. Validação de Geolocalização

    Frontend->>API: POST /api/v1/subscriptions/validate
    Note right of API: Headers: Authorization<br/>Body: {<br/>  product_id,<br/>  customer_cep<br/>}

    API->>Auth: verify_jwt(access_token)
    Auth-->>API: customer_id ✓

    API->>Geo: check_delivery_radius()
    Geo->>PostGIS: SELECT customer location
    Geo->>PostGIS: SELECT seller location + radius

    Geo->>PostGIS: ST_DWithin(customer_location, seller_location, radius_km * 1000)

    alt Fora da Área de Entrega
        PostGIS-->>Geo: FALSE
        Geo-->>API: out_of_range
        API-->>Frontend: 400 Bad Request
        Frontend-->>Cliente: "Vendedor não atende sua região"
        Note over Cliente: Fluxo termina
    end

    PostGIS-->>Geo: TRUE ✓
    Geo-->>API: in_range ✓

    Note over API,Pagarme: 4. Processamento de Pagamento

    API-->>Frontend: 200 OK (área válida)
    Frontend-->>Cliente: Solicita dados de pagamento
    Cliente->>Frontend: Informa cartão ou PIX

    Frontend->>API: POST /api/v1/subscriptions/create
    Note right of API: Body: {<br/>  product_id,<br/>  payment_method: "credit_card" | "pix",<br/>  card_data: {...}<br/>}

    API->>PostGIS: BEGIN TRANSACTION

    API->>PostGIS: INSERT INTO subscriptions
    Note right of PostGIS: customer_id, product_id<br/>seller_id, status: "pending"<br/>price_cents
    PostGIS-->>API: subscription_id

    Note over API,Pagarme: 5. Criar Assinatura no Pagar.me

    API->>Pagarme: POST /subscriptions
    Note right of Pagarme: {<br/>  plan_id,<br/>  customer: {...},<br/>  card: {...},<br/>  split_rules: [<br/>    {seller: 92%},<br/>    {platform: 8%}<br/>  ]<br/>}

    alt Pagamento Recusado
        Pagarme-->>API: 400 Payment Failed
        API->>PostGIS: UPDATE subscriptions SET status='failed'
        API->>PostGIS: COMMIT
        API-->>Frontend: 402 Payment Required
        Frontend-->>Cliente: "Pagamento recusado"
        Note over Cliente: Fluxo termina
    end

    Pagarme-->>API: 201 Created
    Note right of API: {<br/>  pagarme_subscription_id,<br/>  status: "active",<br/>  current_period_start,<br/>  current_period_end<br/>}

    API->>PostGIS: UPDATE subscriptions
    Note right of PostGIS: pagarme_subscription_id<br/>status: "active"<br/>started_at: NOW()

    API->>PostGIS: INSERT INTO transactions
    Note right of PostGIS: subscription_id<br/>amount_cents<br/>status: "paid"<br/>pagarme_transaction_id

    API->>PostGIS: COMMIT TRANSACTION

    Note over Queue,Notification: 6. Notificações Assíncronas

    API->>Queue: Publish messages
    Note right of Queue: Queue: default<br/>- notify_customer_subscription<br/>- notify_seller_new_customer<br/>- send_invoice_email

    API-->>Frontend: 201 Created
    Note right of API: {<br/>  subscription_id,<br/>  status: "active",<br/>  next_billing_date<br/>}

    Frontend-->>Cliente: "Assinatura ativada!<br/>Primeiro pagamento confirmado"

    Note over Celery,Notification: 7. Background Notifications

    Queue->>Celery: Consume messages
    Celery->>Notification: send_customer_confirmation()
    Notification-->>Cliente: Email + SMS

    Celery->>Notification: notify_seller_new_customer()
    Notification-->>Vendedor: Email + Push notification

    Celery->>Notification: send_invoice_pdf()
    Notification-->>Cliente: Email com nota fiscal
```

### Detalhes Técnicos

**Validações:**
- ✅ Cliente dentro da área de entrega do vendedor (PostGIS)
- ✅ CPF válido e único
- ✅ Produto ativo e disponível
- ✅ Cartão de crédito válido (Pagar.me)

**Split Payment (Pagar.me):**
- Vendedor: 92% (100% - 8% comissão)
- Plataforma: 8%
- Taxas Pagar.me:
  - PIX: 0.99%
  - Cartão de crédito: 4.99%

**Cache Strategy:**
- Produto: 5 minutos
- Vendedor: 10 minutos

**Security:**
- JWT obrigatório
- Dados de cartão nunca armazenados (PCI-DSS)
- HTTPS obrigatório

---

## 3. PAGAMENTO RECORRENTE MENSAL

Fluxo de cobrança automática mensal executado via Celery Beat (scheduled task), processamento de pagamentos via Pagar.me e tratamento de falhas.

```mermaid
sequenceDiagram
    participant CeleryBeat as Celery Beat
    participant Queue as RabbitMQ
    participant Worker as Celery Worker
    participant API as FastAPI
    participant PostGIS as PostgreSQL+PostGIS
    participant Pagarme as Pagar.me API
    participant Notification
    actor Vendedor
    actor Cliente

    Note over CeleryBeat: Executa diariamente às 03:00 BRT

    CeleryBeat->>Queue: Schedule task: process_recurring_payments
    Note right of Queue: Queue: critical<br/>Routing: critical

    Queue->>Worker: Consume task

    Worker->>API: GET /internal/subscriptions/due
    Note right of API: Busca assinaturas<br/>com vencimento hoje

    API->>PostGIS: SELECT subscriptions
    Note right of PostGIS: WHERE status='active'<br/>AND next_billing_date <= TODAY()

    PostGIS-->>API: List[subscriptions]
    Note right of API: Exemplo: 1.000 assinaturas

    API-->>Worker: subscriptions[]

    loop Para cada assinatura
        Worker->>Worker: Process subscription

        Worker->>PostGIS: BEGIN TRANSACTION

        Worker->>PostGIS: SELECT subscription + customer + seller
        PostGIS-->>Worker: Subscription details

        Note over Worker,Pagarme: Tentativa de Cobrança

        Worker->>Pagarme: POST /transactions
        Note right of Pagarme: {<br/>  subscription_id,<br/>  amount_cents,<br/>  payment_method: "saved_card",<br/>  split_rules: [...]<br/>}

        alt Pagamento Aprovado ✓
            Pagarme-->>Worker: 201 Success
            Note right of Worker: {<br/>  transaction_id,<br/>  status: "paid"<br/>}

            Worker->>PostGIS: INSERT INTO transactions
            Note right of PostGIS: status: "paid"<br/>amount_cents<br/>pagarme_transaction_id

            Worker->>PostGIS: UPDATE subscriptions
            Note right of PostGIS: next_billing_date: +1 month<br/>failed_payments_count: 0<br/>last_payment_at: NOW()

            Worker->>PostGIS: COMMIT

            Worker->>Queue: Publish notification
            Note right of Queue: Queue: default<br/>send_payment_success

            Queue->>Notification: send_invoice()
            Notification-->>Cliente: Email com recibo
            Notification-->>Vendedor: Notificação de pagamento

        else Pagamento Recusado ✗
            Pagarme-->>Worker: 400 Payment Failed
            Note right of Worker: {<br/>  error: "insufficient_funds"<br/>}

            Worker->>PostGIS: INSERT INTO transactions
            Note right of PostGIS: status: "failed"<br/>error_message

            Worker->>PostGIS: UPDATE subscriptions
            Note right of PostGIS: failed_payments_count: +1<br/>last_failed_at: NOW()

            Worker->>PostGIS: SELECT failed_payments_count
            PostGIS-->>Worker: count

            alt Primeira Falha (count = 1)
                Worker->>PostGIS: UPDATE subscriptions
                Note right of PostGIS: status: "pending_payment"

                Worker->>Queue: Publish retry_payment
                Note right of Queue: Retry em 3 dias

                Worker->>Queue: Publish notification
                Queue->>Notification: send_payment_failed_retry()
                Notification-->>Cliente: "Falha no pagamento<br/>Nova tentativa em 3 dias"

            else Segunda Falha (count = 2)
                Worker->>Queue: Publish retry_payment
                Note right of Queue: Retry em 7 dias

                Worker->>Queue: Publish notification
                Queue->>Notification: send_payment_failed_urgent()
                Notification-->>Cliente: "URGENTE: Atualize cartão<br/>Última tentativa em 7 dias"

            else Terceira Falha (count >= 3)
                Worker->>PostGIS: UPDATE subscriptions
                Note right of PostGIS: status: "suspended"<br/>suspended_at: NOW()

                Worker->>Queue: Publish notification
                Queue->>Notification: send_subscription_suspended()
                Notification-->>Cliente: "Assinatura suspensa<br/>Atualize dados de pagamento"
                Notification-->>Vendedor: "Cliente suspenso"

            end

            Worker->>PostGIS: COMMIT
        end
    end

    Worker-->>Queue: Task completed
    Note right of Worker: Processed: 1000<br/>Success: 970<br/>Failed: 30

    Worker->>PostGIS: INSERT INTO job_logs
    Note right of PostGIS: Log de execução<br/>para auditoria
```

### Detalhes Técnicos

**Schedule:**
- Execução: Diária, 03:00 BRT (America/Sao_Paulo)
- Celery Beat: Agendador de tarefas periódicas

**Retry Logic:**
- 1ª falha: Retry em 3 dias → Status `pending_payment`
- 2ª falha: Retry em 7 dias → Email urgente
- 3ª falha: Status `suspended` → Assinatura bloqueada

**Notificações:**
- ✅ Sucesso: Email com recibo + Push notification para vendedor
- ⚠️ Falha 1: Email informativo
- 🚨 Falha 2: Email urgente + SMS
- ❌ Falha 3: Email + SMS + Status suspenso

**Performance:**
- Processamento em lotes de 100 assinaturas
- Timeout por transação: 30s
- Dead letter queue para falhas críticas

---

## 4. BUSCA GEOLOCALIZADA DE VENDEDORES

Fluxo de busca de vendedores próximos ao cliente usando PostGIS, com cache inteligente via Redis.

```mermaid
sequenceDiagram
    actor Cliente
    participant Frontend
    participant API as FastAPI
    participant Redis
    participant PostGIS as PostgreSQL+PostGIS
    participant ViaCEP as ViaCEP API

    Note over Cliente: Cliente acessa homepage

    Cliente->>Frontend: Abre aplicação
    Frontend->>Frontend: Request browser geolocation

    alt Geolocalização Permitida
        Frontend-->>Frontend: navigator.geolocation
        Note right of Frontend: lat: -19.9167<br/>lng: -43.9345
        Frontend->>API: GET /api/v1/sellers/nearby?lat=-19.9167&lng=-43.9345&radius=10
    else Geolocalização Negada
        Frontend-->>Cliente: Solicita CEP
        Cliente->>Frontend: Informa CEP
        Frontend->>API: GET /api/v1/sellers/nearby?cep=30110-000&radius=10
    end

    Note over API,Redis: Verificar Cache

    alt Busca por CEP
        API->>Redis: GET geo:cep:{cep}

        alt Cache Miss
            API->>ViaCEP: GET /{cep}/json/
            ViaCEP-->>API: {lat, lng, ...}
            API->>Redis: SET geo:cep:{cep} (TTL 30d)
        else Cache Hit
            Redis-->>API: {lat, lng}
        end
    end

    Note over API,PostGIS: Busca Espacial com PostGIS

    API->>Redis: GET sellers:nearby:{lat}:{lng}:{radius}
    Note right of Redis: Cache de resultado<br/>TTL 5 minutos

    alt Cache Hit
        Redis-->>API: Cached sellers[]
        Note right of Redis: Lista pré-computada
        API-->>Frontend: 200 OK + sellers[]
        Frontend-->>Cliente: Exibe mapa + lista
    else Cache Miss
        API->>PostGIS: CALL find_nearby_sellers()
        Note right of PostGIS: SELECT id, business_name,<br/>  category, logo_url,<br/>  ST_Distance(location,<br/>    ST_SetSRID(<br/>      ST_MakePoint(lng, lat),<br/>      4326<br/>    )<br/>  ) as distance_meters<br/>FROM sellers<br/>WHERE status='active'<br/>  AND ST_DWithin(<br/>    location,<br/>    ST_SetSRID(...),<br/>    radius_km * 1000<br/>  )<br/>ORDER BY distance_meters

        PostGIS-->>API: sellers[]
        Note right of API: Exemplo: 15 vendedores<br/>ordenados por distância

        API->>API: Calcular distâncias em km
        Note right of API: distance_meters / 1000

        loop Para cada vendedor
            API->>PostGIS: SELECT COUNT(products)
            Note right of PostGIS: Produtos ativos<br/>do vendedor
            PostGIS-->>API: product_count
        end

        API->>Redis: SET sellers:nearby:{lat}:{lng}:{radius}
        Note right of Redis: TTL 5 minutos<br/>Cache do resultado completo

        API-->>Frontend: 200 OK + sellers[]
        Note right of API: [<br/>  {<br/>    seller_id,<br/>    business_name,<br/>    category,<br/>    logo_url,<br/>    distance_km: 2.5,<br/>    product_count: 12,<br/>    rating: 4.8<br/>  },<br/>  ...<br/>]

        Frontend->>Frontend: Renderizar mapa
        Note right of Frontend: Google Maps ou Leaflet

        Frontend-->>Cliente: Exibe vendedores próximos
        Note right of Cliente: Mapa interativo +<br/>Lista com filtros
    end

    Note over Cliente,Frontend: Interação com Filtros

    Cliente->>Frontend: Aplica filtro (categoria)
    Note right of Frontend: Ex: "Alimentos"

    Frontend->>API: GET /api/v1/sellers/nearby?lat=...&category=alimentos

    API->>PostGIS: find_nearby_sellers() + WHERE category
    PostGIS-->>API: Filtered sellers[]
    API-->>Frontend: 200 OK
    Frontend-->>Cliente: Lista atualizada
```

### Detalhes Técnicos

**PostGIS Functions:**
- `ST_DWithin()`: Busca dentro de raio (usa índice GIST - muito rápido!)
- `ST_Distance()`: Calcula distância exata em metros
- `ST_SetSRID()`: Define sistema de coordenadas (4326 = WGS84/GPS)

**Performance:**
- Índice GIST em `sellers.location` (CRITICAL!)
- Cache Redis: 5 minutos
- Busca típica: < 50ms (com índice)
- Sem índice: > 2000ms ⚠️

**Cache Strategy:**
```
Key: sellers:nearby:{lat}:{lng}:{radius}
TTL: 5 minutos
Razão: Vendedores não mudam com frequência
```

**Filtros Suportados:**
- `radius`: Raio em km (padrão: 10km)
- `category`: Categoria do vendedor
- `rating_min`: Avaliação mínima
- `has_products`: Apenas com produtos ativos

---

## 5. CANCELAMENTO DE ASSINATURA

Fluxo de cancelamento de assinatura pelo cliente, incluindo cancelamento no Pagar.me e processamento de reembolso proporcional (se aplicável).

```mermaid
sequenceDiagram
    actor Cliente
    participant Frontend
    participant API as FastAPI
    participant Auth as Auth Service
    participant PostGIS as PostgreSQL+PostGIS
    participant Pagarme as Pagar.me API
    participant Queue as RabbitMQ
    participant Celery as Celery Worker
    participant Notification
    actor Vendedor

    Cliente->>Frontend: Acessa "Minhas Assinaturas"

    Frontend->>API: GET /api/v1/subscriptions/my
    Note right of API: Headers: Authorization

    API->>Auth: verify_jwt(access_token)
    Auth-->>API: customer_id ✓

    API->>PostGIS: SELECT subscriptions WHERE customer_id
    PostGIS-->>API: subscriptions[]
    API-->>Frontend: 200 OK
    Frontend-->>Cliente: Lista de assinaturas ativas

    Note over Cliente: Cliente decide cancelar

    Cliente->>Frontend: Clica "Cancelar Assinatura"
    Frontend-->>Cliente: Modal de confirmação
    Note right of Frontend: "Tem certeza?<br/>Cancelamento imediato<br/>sem reembolso"

    Cliente->>Frontend: Confirma cancelamento
    Note right of Cliente: Seleciona motivo<br/>(opcional)

    Frontend->>API: DELETE /api/v1/subscriptions/{subscription_id}
    Note right of API: Headers: Authorization<br/>Body: {<br/>  reason: "too_expensive",<br/>  feedback: "..."<br/>}

    API->>Auth: verify_jwt(access_token)
    Auth-->>API: customer_id ✓

    Note over API,PostGIS: Validações

    API->>PostGIS: SELECT subscription
    Note right of PostGIS: WHERE id = subscription_id<br/>AND customer_id = {customer_id}

    alt Assinatura não encontrada
        PostGIS-->>API: NULL
        API-->>Frontend: 404 Not Found
        Frontend-->>Cliente: "Assinatura não encontrada"
        Note over Cliente: Fluxo termina
    end

    PostGIS-->>API: Subscription details

    alt Já está cancelada
        API-->>Frontend: 400 Bad Request
        Frontend-->>Cliente: "Assinatura já cancelada"
        Note over Cliente: Fluxo termina
    end

    Note over API,Pagarme: Cancelar no Pagar.me

    API->>PostGIS: BEGIN TRANSACTION

    API->>Pagarme: DELETE /subscriptions/{pagarme_subscription_id}

    alt Falha ao cancelar
        Pagarme-->>API: 400 Error
        API->>PostGIS: ROLLBACK
        API-->>Frontend: 500 Internal Error
        Frontend-->>Cliente: "Erro ao cancelar.<br/>Tente novamente"
        Note over Cliente: Fluxo termina
    end

    Pagarme-->>API: 200 Canceled ✓

    Note over API,PostGIS: Atualizar Status

    API->>PostGIS: UPDATE subscriptions
    Note right of PostGIS: status: 'canceled'<br/>canceled_at: NOW()<br/>cancel_reason: {reason}<br/>cancel_feedback: {feedback}

    API->>PostGIS: SELECT last transaction
    Note right of PostGIS: Verificar se houve<br/>pagamento recente

    PostGIS-->>API: last_transaction

    alt Pagamento nos últimos 7 dias
        API->>API: calculate_prorated_refund()
        Note right of API: Reembolso proporcional<br/>se cancelou logo após pagamento

        API->>Pagarme: POST /refunds
        Note right of Pagarme: {<br/>  transaction_id,<br/>  amount_cents: prorated<br/>}

        Pagarme-->>API: 201 Refund Created

        API->>PostGIS: INSERT INTO refunds
        Note right of PostGIS: subscription_id<br/>amount_cents<br/>status: 'pending'
    end

    API->>PostGIS: INSERT INTO cancellation_logs
    Note right of PostGIS: Auditoria:<br/>customer_id, subscription_id<br/>reason, timestamp

    API->>PostGIS: COMMIT TRANSACTION

    Note over Queue,Notification: Notificações Assíncronas

    API->>Queue: Publish messages
    Note right of Queue: Queue: default<br/>- notify_customer_cancellation<br/>- notify_seller_churn<br/>- log_analytics

    API-->>Frontend: 200 OK
    Note right of API: {<br/>  message: "Cancelado",<br/>  access_until: "2025-11-30",<br/>  refund_amount: 1500<br/>}

    Frontend-->>Cliente: "Assinatura cancelada.<br/>Você tem acesso até 30/11.<br/>Reembolso: R$ 15,00"

    Note over Celery,Notification: Background Processing

    Queue->>Celery: Consume messages

    Celery->>Notification: send_cancellation_confirmation()
    Notification-->>Cliente: Email de confirmação

    Celery->>Notification: notify_seller_churn()
    Notification-->>Vendedor: "Cliente cancelou assinatura"
    Note right of Vendedor: Dashboard atualizado

    Celery->>API: POST /internal/analytics/churn
    Note right of API: Registra churn rate<br/>para métricas
```

### Detalhes Técnicos

**Política de Cancelamento:**
- Cancelamento imediato (não aguarda fim do período)
- Acesso mantido até o fim do período pago
- Reembolso proporcional SE:
  - Cancelou em até 7 dias após pagamento
  - Primeiro ciclo de cobrança
  - Não usou produtos/serviços

**Cálculo de Reembolso:**
```python
days_used = (cancel_date - last_payment_date).days
days_in_period = 30
refund_percentage = (days_in_period - days_used) / days_in_period
refund_amount = subscription_price * refund_percentage
```

**Motivos de Cancelamento (Analytics):**
- `too_expensive`: Preço alto
- `not_satisfied`: Insatisfeito com produto
- `moving_away`: Mudou de endereço
- `found_alternative`: Encontrou alternativa
- `other`: Outro motivo

**Métricas Registradas:**
- Churn rate por vendedor
- Motivo de cancelamento
- Tempo de vida da assinatura
- Valor total pago (LTV - Lifetime Value)

---

## 6. WEBHOOK DE PAGAMENTO (PAGAR.ME)

Fluxo de processamento de webhooks do Pagar.me para notificações de pagamento (aprovado, recusado, estornado).

```mermaid
sequenceDiagram
    participant Pagarme as Pagar.me
    participant API as FastAPI Webhook
    participant Validator as Webhook Validator
    participant PostGIS as PostgreSQL+PostGIS
    participant Queue as RabbitMQ
    participant Celery as Celery Worker
    participant Notification
    actor Cliente
    actor Vendedor

    Note over Pagarme: Evento de pagamento ocorre<br/>(aprovado, recusado, estornado)

    Pagarme->>API: POST /webhooks/pagarme
    Note right of Pagarme: Headers:<br/>  X-Hub-Signature: {hmac}<br/>Body: {<br/>  event: "transaction.paid",<br/>  transaction: {<br/>    id, status, amount,<br/>    subscription_id, ...<br/>  }<br/>}

    Note over API,Validator: 1. Validação de Segurança

    API->>Validator: validate_signature()
    Note right of Validator: HMAC-SHA256<br/>Secret: PAGARME_WEBHOOK_SECRET

    Validator->>Validator: Calculate HMAC
    Note right of Validator: hmac.new(<br/>  secret,<br/>  request.body,<br/>  'sha256'<br/>)

    Validator->>Validator: Compare signatures

    alt Assinatura Inválida ⚠️
        Validator-->>API: INVALID
        API-->>Pagarme: 401 Unauthorized
        Note over API: Log security incident<br/>Possível ataque
        Note over Pagarme: Fluxo termina
    end

    Validator-->>API: VALID ✓

    Note over API,PostGIS: 2. Processamento do Evento

    API->>API: Parse event type

    alt Event: transaction.paid
        Note over API: Pagamento Aprovado ✅

        API->>PostGIS: BEGIN TRANSACTION

        API->>PostGIS: SELECT subscription
        Note right of PostGIS: WHERE pagarme_subscription_id

        alt Assinatura não encontrada
            PostGIS-->>API: NULL
            API->>PostGIS: ROLLBACK
            API-->>Pagarme: 404 Not Found
            Note over API: Log: Webhook órfão
        end

        PostGIS-->>API: subscription

        API->>PostGIS: INSERT INTO transactions
        Note right of PostGIS: subscription_id<br/>pagarme_transaction_id<br/>amount_cents<br/>status: "paid"<br/>paid_at: NOW()

        API->>PostGIS: UPDATE subscriptions
        Note right of PostGIS: status: "active"<br/>last_payment_at: NOW()<br/>next_billing_date: +1 month<br/>failed_payments_count: 0

        API->>PostGIS: COMMIT

        API->>Queue: Publish notification
        Note right of Queue: Queue: default<br/>send_payment_success

        API-->>Pagarme: 200 OK

        Queue->>Celery: Consume
        Celery->>Notification: send_payment_receipt()
        Notification-->>Cliente: Email + PDF recibo

        Celery->>Notification: notify_seller()
        Notification-->>Vendedor: Push: "Pagamento recebido"

    else Event: transaction.failed
        Note over API: Pagamento Recusado ❌

        API->>PostGIS: BEGIN TRANSACTION

        API->>PostGIS: SELECT subscription
        PostGIS-->>API: subscription

        API->>PostGIS: INSERT INTO transactions
        Note right of PostGIS: status: "failed"<br/>error_code<br/>error_message

        API->>PostGIS: UPDATE subscriptions
        Note right of PostGIS: failed_payments_count: +1<br/>last_failed_at: NOW()

        API->>PostGIS: SELECT failed_payments_count
        PostGIS-->>API: count

        alt count >= 3
            API->>PostGIS: UPDATE subscriptions
            Note right of PostGIS: status: "suspended"<br/>suspended_at: NOW()
        end

        API->>PostGIS: COMMIT

        API->>Queue: Publish notification
        Note right of Queue: send_payment_failed

        API-->>Pagarme: 200 OK

        Queue->>Celery: Consume
        Celery->>Notification: send_payment_failed_alert()
        Notification-->>Cliente: Email urgente<br/>"Falha no pagamento"

    else Event: transaction.refunded
        Note over API: Pagamento Estornado 💸

        API->>PostGIS: BEGIN TRANSACTION

        API->>PostGIS: SELECT transaction
        Note right of PostGIS: WHERE pagarme_transaction_id

        PostGIS-->>API: transaction

        API->>PostGIS: UPDATE transactions
        Note right of PostGIS: status: "refunded"<br/>refunded_at: NOW()

        API->>PostGIS: UPDATE subscriptions
        Note right of PostGIS: SE aplicável:<br/>status: "canceled"

        API->>PostGIS: INSERT INTO refunds
        Note right of PostGIS: transaction_id<br/>amount_cents<br/>status: "completed"

        API->>PostGIS: COMMIT

        API->>Queue: Publish notification
        Note right of Queue: send_refund_notification

        API-->>Pagarme: 200 OK

        Queue->>Celery: Consume
        Celery->>Notification: send_refund_confirmation()
        Notification-->>Cliente: "Reembolso processado<br/>R$ XX,XX"

    else Event: subscription.canceled
        Note over API: Assinatura Cancelada (pelo Pagar.me)

        API->>PostGIS: UPDATE subscriptions
        Note right of PostGIS: status: "canceled"<br/>canceled_at: NOW()<br/>cancel_reason: "payment_gateway"

        API-->>Pagarme: 200 OK

    else Unknown Event
        Note over API: Evento desconhecido
        API->>PostGIS: INSERT INTO webhook_logs
        Note right of PostGIS: Para análise posterior
        API-->>Pagarme: 200 OK
    end
```

### Detalhes Técnicos

**Security:**
- HMAC-SHA256 signature validation
- Webhook secret armazenado em `.env`
- Rate limiting: 100 req/min
- Log de todas as tentativas (válidas e inválidas)

**Idempotência:**
```python
# Prevenir processamento duplicado
if transaction_exists(pagarme_transaction_id):
    return 200 OK  # Já processado
```

**Event Types (Pagar.me):**
- `transaction.paid`: Pagamento aprovado
- `transaction.failed`: Pagamento recusado
- `transaction.refunded`: Estorno processado
- `subscription.canceled`: Assinatura cancelada
- `subscription.renewed`: Renovação automática
- `charge_back.created`: Contestação de cobrança

**Retry Logic (Pagar.me):**
- Tentativas: 1, 5, 15, 30 minutos
- Se todas falharem: Email para time técnico

**Webhook Logs:**
```sql
CREATE TABLE webhook_logs (
    id UUID PRIMARY KEY,
    event_type VARCHAR(50),
    payload JSONB,
    signature VARCHAR(256),
    valid BOOLEAN,
    processed_at TIMESTAMPTZ,
    error_message TEXT
);
```

---

## 7. LOGIN E AUTENTICAÇÃO JWT

Fluxo de autenticação com JWT, incluindo geração de access token e refresh token.

```mermaid
sequenceDiagram
    actor Usuario as Usuário<br/>(Cliente ou Vendedor)
    participant Frontend
    participant API as FastAPI
    participant Auth as Auth Service
    participant PostGIS as PostgreSQL+PostGIS
    participant Redis

    Usuario->>Frontend: Acessa página de login
    Frontend-->>Usuario: Exibe formulário

    Usuario->>Frontend: Informa email + senha
    Frontend->>API: POST /api/v1/auth/login
    Note right of API: Body: {<br/>  email,<br/>  password<br/>}

    Note over Auth,PostGIS: 1. Validar Credenciais

    API->>Auth: authenticate(email, password)

    Auth->>PostGIS: SELECT users WHERE email

    alt Usuário não encontrado
        PostGIS-->>Auth: NULL
        Auth-->>API: Invalid credentials
        API-->>Frontend: 401 Unauthorized
        Frontend-->>Usuario: "Email ou senha inválidos"
        Note over Usuario: Fluxo termina
    end

    PostGIS-->>Auth: user (email, password_hash, role, id)

    Auth->>Auth: verify_password()
    Note right of Auth: bcrypt.checkpw(<br/>  password,<br/>  stored_hash<br/>)

    alt Senha incorreta
        Auth-->>API: Invalid credentials
        API->>PostGIS: UPDATE users SET failed_login_attempts += 1

        alt failed_login_attempts >= 5
            API->>PostGIS: UPDATE users SET locked_until = NOW() + 15 minutes
        end

        API-->>Frontend: 401 Unauthorized
        Frontend-->>Usuario: "Email ou senha inválidos"
        Note over Usuario: Fluxo termina
    end

    Auth-->>API: Credentials valid ✓

    Note over Auth: 2. Gerar Tokens JWT

    Auth->>Auth: generate_access_token()
    Note right of Auth: Payload: {<br/>  sub: user_id,<br/>  role: "customer" | "seller",<br/>  exp: NOW() + 15min<br/>}<br/>Algoritmo: HS256<br/>Secret: JWT_SECRET_KEY

    Auth->>Auth: generate_refresh_token()
    Note right of Auth: Payload: {<br/>  sub: user_id,<br/>  type: "refresh",<br/>  exp: NOW() + 7 days<br/>}

    Auth->>Auth: create_session_id()
    Note right of Auth: UUID único

    Note over Redis: 3. Armazenar Sessão

    Auth->>Redis: SET session:{session_id}
    Note right of Redis: Value: {<br/>  user_id,<br/>  role,<br/>  device_info,<br/>  ip_address<br/>}<br/>TTL: 7 days

    Auth->>PostGIS: UPDATE users
    Note right of PostGIS: last_login_at: NOW()<br/>failed_login_attempts: 0

    Auth-->>API: Tokens + session_id

    API-->>Frontend: 200 OK
    Note right of API: {<br/>  access_token,<br/>  refresh_token,<br/>  token_type: "Bearer",<br/>  expires_in: 900,<br/>  user: {<br/>    id, email, role<br/>  }<br/>}

    Frontend->>Frontend: Store tokens
    Note right of Frontend: localStorage:<br/>- access_token<br/>- refresh_token<br/><br/>httpOnly Cookie:<br/>- session_id

    Frontend-->>Usuario: Redireciona para dashboard

    Note over Frontend,API: 4. Requisições Autenticadas

    Usuario->>Frontend: Acessa recurso protegido
    Frontend->>API: GET /api/v1/customers/profile
    Note right of API: Headers:<br/>Authorization: Bearer {access_token}

    API->>Auth: verify_jwt(access_token)

    alt Token Expirado
        Auth-->>API: Token expired
        API-->>Frontend: 401 Unauthorized

        Frontend->>API: POST /api/v1/auth/refresh
        Note right of API: Body: {<br/>  refresh_token<br/>}

        API->>Auth: verify_jwt(refresh_token)

        alt Refresh Token válido
            Auth->>Redis: GET session:{session_id}
            Redis-->>Auth: Session data

            Auth->>Auth: generate_new_access_token()
            Auth-->>API: new_access_token

            API-->>Frontend: 200 OK + new_access_token
            Frontend->>Frontend: Update stored token

            Frontend->>API: Retry original request
            Note right of API: Com novo token
        else Refresh Token inválido
            Auth-->>API: Invalid refresh token
            API-->>Frontend: 401 Unauthorized
            Frontend-->>Usuario: Redireciona para login
        end
    else Token Válido
        Auth-->>API: user_id + role ✓
        API->>PostGIS: SELECT customer profile
        PostGIS-->>API: Profile data
        API-->>Frontend: 200 OK + profile
        Frontend-->>Usuario: Exibe perfil
    end
```

### Detalhes Técnicos

**Token Lifetimes:**
- Access Token: 15 minutos
- Refresh Token: 7 dias
- Session (Redis): 7 dias

**JWT Claims:**
```json
{
  "sub": "user_id",           // Subject (user ID)
  "role": "customer|seller",  // User role
  "exp": 1730000000,          // Expiration
  "iat": 1729999100,          // Issued at
  "jti": "unique_token_id"    // JWT ID (para revogação)
}
```

**Security Features:**
- Rate limiting: 5 tentativas/15min por IP
- Account lockout: 15 min após 5 falhas
- Password hashing: Bcrypt (12 rounds)
- Refresh token rotation (cada uso gera novo token)

**Session Storage (Redis):**
```python
key = f"session:{session_id}"
value = {
    "user_id": "uuid",
    "role": "customer",
    "device": "Chrome/Windows",
    "ip": "189.x.x.x",
    "created_at": "2025-10-24T10:00:00Z"
}
TTL = 7 * 24 * 60 * 60  # 7 dias
```

---

## 8. ATUALIZAÇÃO DE GEOLOCALIZAÇÃO

Fluxo de atualização de localização do vendedor, incluindo mudança de CEP e recálculo de área de cobertura.

```mermaid
sequenceDiagram
    actor Vendedor
    participant Frontend
    participant API as FastAPI
    participant Auth as Auth Service
    participant Validator as BR Validators
    participant PostGIS as PostgreSQL+PostGIS
    participant ViaCEP as ViaCEP API
    participant Redis
    participant Queue as RabbitMQ
    participant Celery as Celery Worker

    Vendedor->>Frontend: Acessa configurações
    Frontend->>API: GET /api/v1/sellers/me
    API->>Auth: verify_jwt(access_token)
    Auth-->>API: seller_id ✓
    API->>PostGIS: SELECT seller
    PostGIS-->>API: Seller data (current CEP, location)
    API-->>Frontend: 200 OK
    Frontend-->>Vendedor: Exibe dados atuais

    Note over Vendedor: Vendedor muda endereço

    Vendedor->>Frontend: Atualiza CEP + raio de entrega
    Note right of Frontend: Novo CEP: 01310-100<br/>Raio: 15 km

    Frontend->>API: PATCH /api/v1/sellers/me/location
    Note right of API: Headers: Authorization<br/>Body: {<br/>  cep: "01310-100",<br/>  delivery_radius_km: 15<br/>}

    API->>Auth: verify_jwt(access_token)
    Auth-->>API: seller_id ✓

    Note over Validator,ViaCEP: 1. Validar e Buscar CEP

    API->>Validator: validate_cep(cep)

    alt CEP Inválido
        Validator-->>API: False
        API-->>Frontend: 400 Bad Request
        Frontend-->>Vendedor: "CEP inválido"
        Note over Vendedor: Fluxo termina
    end

    Validator-->>API: True ✓

    API->>Redis: GET geo:cep:{cep}

    alt Cache Hit
        Redis-->>API: Cached coordinates
    else Cache Miss
        API->>ViaCEP: GET /{cep}/json/

        alt CEP não encontrado
            ViaCEP-->>API: 404 Not Found
            API-->>Frontend: 404 Not Found
            Frontend-->>Vendedor: "CEP não encontrado"
            Note over Vendedor: Fluxo termina
        end

        ViaCEP-->>API: {logradouro, bairro, cidade, estado, lat, lng}
        API->>Redis: SET geo:cep:{cep} (TTL 30d)
    end

    Note over API,PostGIS: 2. Verificar Impacto da Mudança

    API->>PostGIS: SELECT COUNT(subscriptions)
    Note right of PostGIS: WHERE seller_id = {seller_id}<br/>AND status = 'active'

    PostGIS-->>API: active_subscriptions_count

    alt Tem assinaturas ativas
        API->>PostGIS: Check affected customers
        Note right of PostGIS: WITH new_location AS (<br/>  SELECT ST_SetSRID(<br/>    ST_MakePoint(new_lng, new_lat),<br/>    4326<br/>  ) as loc<br/>)<br/>SELECT COUNT(*)<br/>FROM subscriptions s<br/>JOIN customers c<br/>WHERE s.seller_id = {seller_id}<br/>  AND s.status = 'active'<br/>  AND NOT ST_DWithin(<br/>    c.location,<br/>    new_location.loc,<br/>    new_radius_km * 1000<br/>  )

        PostGIS-->>API: customers_out_of_range_count

        alt Clientes ficarão fora da área
            API-->>Frontend: 409 Conflict
            Note right of API: {<br/>  error: "location_conflict",<br/>  affected_customers: 3,<br/>  message: "3 clientes ficarão<br/>    fora da área de entrega"<br/>}

            Frontend-->>Vendedor: Exibe aviso
            Note right of Vendedor: "3 clientes serão afetados.<br/>Deseja continuar?"

            Vendedor->>Frontend: Confirma mudança
            Note right of Frontend: force: true

            Frontend->>API: PATCH /api/v1/sellers/me/location?force=true
        end
    end

    Note over API,PostGIS: 3. Atualizar Localização

    API->>PostGIS: BEGIN TRANSACTION

    API->>PostGIS: UPDATE sellers
    Note right of PostGIS: SET<br/>  address.cep = {new_cep}<br/>  location = ST_SetSRID(<br/>    ST_MakePoint(lng, lat),<br/>    4326<br/>  )<br/>  delivery_radius_km = {radius}<br/>  updated_at = NOW()

    API->>PostGIS: INSERT INTO location_history
    Note right of PostGIS: Auditoria:<br/>seller_id<br/>old_location, new_location<br/>old_cep, new_cep<br/>changed_at

    Note over Queue,Celery: 4. Processar Impactos

    alt Tem clientes fora da área
        API->>PostGIS: UPDATE subscriptions
        Note right of PostGIS: SET status = 'out_of_range'<br/>WHERE seller_id = {seller_id}<br/>  AND customer fora do raio

        API->>Queue: Publish task
        Note right of Queue: Queue: critical<br/>notify_customers_out_of_range

        Queue->>Celery: Consume

        loop Para cada cliente afetado
            Celery->>PostGIS: SELECT customer
            Celery->>Notification: send_out_of_range_notification()
            Note right of Notification: Email + Push:<br/>"Vendedor mudou de local<br/>e não atende mais sua região"
        end
    end

    API->>PostGIS: COMMIT TRANSACTION

    Note over Redis: 5. Invalidar Caches

    API->>Redis: DEL sellers:nearby:*
    Note right of Redis: Invalida TODOS os caches<br/>de busca geolocalizada<br/>(próxima busca recalcula)

    API->>Redis: DEL seller:{seller_id}
    Note right of Redis: Cache do vendedor específico

    API-->>Frontend: 200 OK
    Note right of API: {<br/>  location_updated: true,<br/>  new_coordinates: {lat, lng},<br/>  affected_customers: 3<br/>}

    Frontend-->>Vendedor: "Localização atualizada!<br/>3 clientes foram notificados"

    Note over Celery: 6. Recalcular Métricas

    Celery->>PostGIS: Recalculate seller coverage
    Note right of PostGIS: Área de cobertura em km²<br/>População estimada<br/>Concorrentes na região

    Celery->>PostGIS: UPDATE seller_analytics
```

### Detalhes Técnicos

**Validações:**
- ✅ CEP válido (8 dígitos)
- ✅ CEP existe (ViaCEP)
- ✅ Raio entre 1-50km
- ⚠️ Verificar impacto em assinaturas ativas

**Impacto em Clientes:**
- Se cliente ficar fora da área:
  - Status: `out_of_range`
  - Notificação imediata
  - Assinatura mantida até fim do período pago
  - Renovação automática desabilitada

**Cache Invalidation:**
```python
# Invalida caches geoespaciais
redis.delete_pattern("sellers:nearby:*")
redis.delete(f"seller:{seller_id}")
```

**Location History (Auditoria):**
```sql
CREATE TABLE location_history (
    id UUID PRIMARY KEY,
    seller_id UUID,
    old_cep VARCHAR(10),
    new_cep VARCHAR(10),
    old_location GEOGRAPHY(POINT, 4326),
    new_location GEOGRAPHY(POINT, 4326),
    old_radius_km DECIMAL(5,2),
    new_radius_km DECIMAL(5,2),
    affected_customers_count INT,
    changed_at TIMESTAMPTZ,
    changed_by UUID  -- admin ou seller
);
```

---

## 📊 RESUMO DAS INTERAÇÕES

| Fluxo | Atores | Componentes Principais | Duração Típica |
|-------|--------|------------------------|----------------|
| Cadastro Vendedor | Vendedor | API, PostGIS, ViaCEP, RabbitMQ | ~2s |
| Assinatura Cliente | Cliente, Vendedor | API, PostGIS, Pagar.me | ~5s |
| Pagamento Recorrente | Sistema | Celery, Pagar.me, PostGIS | ~30min (lote) |
| Busca Geo | Cliente | API, PostGIS, Redis | ~50ms (cached) |
| Cancelamento | Cliente, Vendedor | API, PostGIS, Pagar.me | ~3s |
| Webhook Pagar.me | Pagar.me, Sistema | API, PostGIS, RabbitMQ | ~100ms |
| Login JWT | Usuário | API, PostGIS, Redis | ~200ms |
| Atualização Geo | Vendedor | API, PostGIS, ViaCEP, Redis | ~2s |

---

## 🔐 CONSIDERAÇÕES DE SEGURANÇA

**Todos os fluxos implementam:**
- ✅ Autenticação JWT (exceto registro e login)
- ✅ Rate limiting por IP
- ✅ Validação de dados de entrada (Pydantic)
- ✅ Sanitização de CNPJ/CPF
- ✅ HTTPS obrigatório
- ✅ Webhook signature validation (HMAC)
- ✅ SQL injection protection (SQLAlchemy ORM)
- ✅ Logs de auditoria

---

## 📚 REFERÊNCIAS

- **System Design**: SYSTEM_DESIGN.md
- **Análise Técnica**: TECH_ANALYSIS.md
- **Segurança**: SECURITY_GUIDE.md
- **CNPJ 2026**: BR_CNPJ_2026.md

---

**Última atualização**: Outubro 2025
**Versão**: 1.0.0
