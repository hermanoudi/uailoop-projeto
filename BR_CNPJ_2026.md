# 🇧🇷 CNPJ ALFANUMÉRICO 2026 - GUIA DE IMPLEMENTAÇÃO

> Preparação para o novo formato de CNPJ alfanumérico da Receita Federal
> Vigência: A partir de 2026 (coexistirá com formato numérico por período de transição)
> Data: Outubro 2025

---

## 📑 ÍNDICE

1. [Visão Geral da Mudança](#visao-geral)
2. [Novo Formato](#novo-formato)
3. [Período de Transição](#transicao)
4. [Impacto no Sistema](#impacto)
5. [Implementação](#implementacao)
6. [Validação](#validacao)
7. [Migration Path](#migration)

---

## 🎯 VISÃO GERAL DA MUDANÇA {#visao-geral}

### O que está mudando?

A Receita Federal do Brasil está modernizando o sistema de CNPJ para um formato **alfanumérico**, similar ao que já existe em outros países.

**Formato Atual (até 2026):**
- **Numérico:** 14 dígitos
- Exemplo: `12.345.678/0001-90`
- Apenas números: `0-9`

**Novo Formato (a partir de 2026):**
- **Alfanumérico:** Até 14 caracteres
- Exemplo: `1A.B45.C78/0D01-E2`
- Caracteres permitidos: `A-Z`, `0-9`
- Mantém mesma estrutura de formatação

### Por que a mudança?

1. **Esgotamento numérico:** Aproximando-se do limite de CNPJs disponíveis
2. **Alinhamento internacional:** Padrão já usado em UE, EUA, etc.
3. **Maior capacidade:** De ~100 bilhões para trilhões de combinações possíveis
4. **Segurança:** Mais difícil falsificar/adivinhar

---

## 🔢 NOVO FORMATO {#novo-formato}

### Estrutura Completa

```
CNPJ Alfanumérico: XX.XXX.XXX/XXXX-XX
                   ↓  ↓   ↓   ↓    ↓
                   Raiz   Ordem  DV

Onde X pode ser: A-Z ou 0-9

Exemplo válido:
- 1A.B45.C78/0D01-E2  (alfanumérico)
- 12.345.678/0001-90  (numérico legado - ainda válido)
```

### Caracteres Permitidos

| Posição | Caracteres | Exemplo |
|---------|-----------|---------|
| Todas | `A-Z`, `0-9` | `1`, `A`, `Z`, `9` |
| **Excluídos** | `I`, `O` | Para evitar confusão com `1`, `0` |

### Formatação

**Com máscara:**
```
XX.XXX.XXX/XXXX-XX
```

**Sem máscara (armazenamento):**
```
XXXXXXXXXXXXXX  (14 caracteres alfanuméricos)
```

### Exemplos Válidos

```python
# Formato numérico (legado - válido até prazo da Receita)
"12.345.678/0001-90"  ✅
"12345678000190"      ✅

# Formato alfanumérico (novo - válido a partir de 2026)
"1A.B45.C78/0D01-E2"  ✅
"1AB45C780D01E2"      ✅

# Formato misto (transição)
"12.A45.678/0001-90"  ✅
"12A45678000190"      ✅
```

---

## ⏰ PERÍODO DE TRANSIÇÃO {#transicao}

### Timeline

| Período | Status |
|---------|--------|
| **Até 2025** | Apenas CNPJ numérico |
| **2026** | Início da emissão de CNPJs alfanuméricos |
| **2026-2030** | Coexistência (ambos formatos válidos) |
| **2030+** | Gradual descontinuação do formato numérico |

### Importante

- ⚠️ **Sistemas devem aceitar AMBOS os formatos durante transição**
- ✅ CNPJs antigos (numéricos) permanecem válidos
- ✅ Não haverá conversão automática de CNPJs antigos
- ⚠️ Novos CNPJs podem ser alfanuméricos OU numéricos (decisão da Receita)

---

## 🎯 IMPACTO NO SISTEMA UAILOOP {#impacto}

### Áreas Afetadas

#### 1. Banco de Dados
```sql
-- ANTES (inadequado para 2026)
business_document VARCHAR(14)  -- ❌ Pode truncar alfanuméricos formatados

-- DEPOIS (preparado para 2026)
business_document VARCHAR(20)  -- ✅ Aceita formato com pontuação
```

#### 2. Validação
```python
# ANTES (apenas numérico)
def validate_cnpj(cnpj: str) -> bool:
    clean = re.sub(r'[^0-9]', '', cnpj)  # ❌ Remove letras!
    return len(clean) == 14

# DEPOIS (alfanumérico)
def validate_cnpj(cnpj: str) -> bool:
    clean = re.sub(r'[^A-Z0-9]', '', cnpj.upper())  # ✅ Mantém letras
    return len(clean) == 14
```

#### 3. Formatação
```python
# ANTES (assume apenas números)
def format_cnpj(cnpj: str) -> str:
    return f"{cnpj[:2]}.{cnpj[2:5]}.{cnpj[5:8]}/{cnpj[8:12]}-{cnpj[12:]}"

# DEPOIS (aceita alfanumérico)
def format_cnpj(cnpj: str) -> str:
    clean = re.sub(r'[^A-Z0-9]', '', cnpj.upper())
    return f"{clean[:2]}.{clean[2:5]}.{clean[5:8]}/{clean[8:12]}-{clean[12:]}"
```

#### 4. Busca e Indexação
```sql
-- ANTES (case-sensitive pode dar problema)
SELECT * FROM sellers WHERE business_document = '1AB45C780D01E2';

-- DEPOIS (sempre uppercase no banco)
SELECT * FROM sellers WHERE UPPER(business_document) = UPPER('1ab45c780d01e2');
```

---

## 💻 IMPLEMENTAÇÃO {#implementacao}

### 1. Schema do Banco de Dados

```sql
-- Migration para preparar para CNPJ alfanumérico
-- alembic/versions/xxx_prepare_cnpj_alphanumeric.py

ALTER TABLE sellers
  ALTER COLUMN business_document TYPE VARCHAR(20);

-- Adicionar constraint para aceitar formato alfanumérico
ALTER TABLE sellers
  ADD CONSTRAINT business_document_format
  CHECK (
    business_document ~ '^[A-Z0-9]{14}$' OR           -- Sem formatação
    business_document ~ '^[A-Z0-9]{2}\.[A-Z0-9]{3}\.[A-Z0-9]{3}/[A-Z0-9]{4}-[A-Z0-9]{2}$'  -- Com formatação
  );

-- Criar índice case-insensitive
CREATE INDEX idx_sellers_business_document_upper
  ON sellers (UPPER(business_document));

-- Comentário na tabela
COMMENT ON COLUMN sellers.business_document IS
  'CPF (11 dígitos numéricos) ou CNPJ (14 caracteres alfanuméricos a partir de 2026)';
```

### 2. Validadores Python

```python
# app/utils/br_validators.py
import re
from typing import Literal

def validate_cpf(cpf: str) -> bool:
    """
    Valida CPF brasileiro (sempre numérico).

    Args:
        cpf: CPF formatado ou não

    Returns:
        True se válido
    """
    # Remove formatação
    cpf = re.sub(r'[^0-9]', '', cpf)

    if len(cpf) != 11:
        return False

    # CPF não pode ser sequência repetida
    if cpf == cpf[0] * 11:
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


def validate_cnpj_numeric(cnpj: str) -> bool:
    """
    Valida CNPJ numérico (formato legado).

    Args:
        cnpj: CNPJ formatado ou não

    Returns:
        True se válido
    """
    # Remove formatação
    cnpj = re.sub(r'[^0-9]', '', cnpj)

    if len(cnpj) != 14:
        return False

    # CNPJ não pode ser sequência repetida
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


def validate_cnpj_alphanumeric(cnpj: str) -> bool:
    """
    Valida CNPJ alfanumérico (formato novo a partir de 2026).

    NOTA: A Receita Federal ainda não divulgou o algoritmo de validação
    dos dígitos verificadores para o formato alfanumérico.

    Por enquanto, apenas valida formato e comprimento.

    Args:
        cnpj: CNPJ alfanumérico formatado ou não

    Returns:
        True se formato válido
    """
    # Remove formatação e converte para uppercase
    cnpj_clean = re.sub(r'[^A-Z0-9]', '', cnpj.upper())

    # Deve ter 14 caracteres
    if len(cnpj_clean) != 14:
        return False

    # Não pode ter caracteres excluídos (I, O)
    if 'I' in cnpj_clean or 'O' in cnpj_clean:
        return False

    # TODO: Implementar validação de dígito verificador quando Receita divulgar
    # Por enquanto, apenas valida formato

    return True


def validate_cnpj(cnpj: str) -> bool:
    """
    Valida CNPJ (aceita formato numérico E alfanumérico).

    Args:
        cnpj: CNPJ em qualquer formato

    Returns:
        True se válido
    """
    # Remove formatação
    cnpj_clean = re.sub(r'[^A-Z0-9]', '', cnpj.upper())

    # Verifica comprimento
    if len(cnpj_clean) != 14:
        return False

    # Se é apenas numérico, usa validação legada
    if cnpj_clean.isdigit():
        return validate_cnpj_numeric(cnpj)

    # Se é alfanumérico, usa nova validação
    return validate_cnpj_alphanumeric(cnpj)


def is_cnpj_alphanumeric(cnpj: str) -> bool:
    """
    Verifica se CNPJ é alfanumérico (novo formato).

    Args:
        cnpj: CNPJ formatado ou não

    Returns:
        True se alfanumérico
    """
    cnpj_clean = re.sub(r'[^A-Z0-9]', '', cnpj.upper())
    return not cnpj_clean.isdigit()


def format_cnpj(cnpj: str) -> str:
    """
    Formata CNPJ (alfanumérico ou numérico).

    Args:
        cnpj: CNPJ sem formatação

    Returns:
        CNPJ formatado: XX.XXX.XXX/XXXX-XX
    """
    # Remove formatação existente e converte para uppercase
    clean = re.sub(r'[^A-Z0-9]', '', cnpj.upper())

    if len(clean) != 14:
        raise ValueError(f"CNPJ inválido (deve ter 14 caracteres): {cnpj}")

    # Aplica máscara
    return f"{clean[:2]}.{clean[2:5]}.{clean[5:8]}/{clean[8:12]}-{clean[12:]}"


def format_cpf(cpf: str) -> str:
    """
    Formata CPF.

    Args:
        cpf: CPF sem formatação

    Returns:
        CPF formatado: XXX.XXX.XXX-XX
    """
    clean = re.sub(r'[^0-9]', '', cpf)

    if len(clean) != 11:
        raise ValueError(f"CPF inválido (deve ter 11 dígitos): {cpf}")

    return f"{clean[:3]}.{clean[3:6]}.{clean[6:9]}-{clean[9:]}"


def normalize_br_document(document: str) -> str:
    """
    Normaliza documento brasileiro (CPF ou CNPJ) para armazenamento.

    - Remove formatação
    - Converte para uppercase (importante para CNPJ alfanumérico)
    - Remove caracteres inválidos

    Args:
        document: CPF ou CNPJ formatado

    Returns:
        Documento normalizado (apenas números/letras, uppercase)
    """
    # Remove tudo exceto letras e números
    clean = re.sub(r'[^A-Z0-9]', '', document.upper())
    return clean


def get_document_type(document: str) -> Literal["CPF", "CNPJ", "UNKNOWN"]:
    """
    Identifica tipo de documento brasileiro.

    Args:
        document: CPF ou CNPJ

    Returns:
        Tipo do documento
    """
    clean = normalize_br_document(document)

    if len(clean) == 11:
        return "CPF"
    elif len(clean) == 14:
        return "CNPJ"
    else:
        return "UNKNOWN"
```

### 3. Pydantic Schemas

```python
# app/schemas/br_types.py
from pydantic import BaseModel, Field, field_validator
from typing import Literal
from app.utils.br_validators import (
    validate_cpf,
    validate_cnpj,
    normalize_br_document,
    format_cpf,
    format_cnpj,
    get_document_type,
    is_cnpj_alphanumeric
)

class BrazilianDocument(BaseModel):
    """
    Documento brasileiro (CPF ou CNPJ).

    Suporta:
    - CPF: 11 dígitos numéricos
    - CNPJ numérico: 14 dígitos (formato legado)
    - CNPJ alfanumérico: 14 caracteres (formato novo a partir de 2026)
    """

    document: str = Field(
        ...,
        min_length=11,
        max_length=20,  # Aumentado para aceitar formatação
        description="CPF (11 dígitos) ou CNPJ (14 caracteres alfanuméricos)"
    )

    @field_validator("document")
    @classmethod
    def validate_brazilian_document(cls, v: str) -> str:
        """Valida e normaliza documento brasileiro"""
        # Normaliza (remove formatação, uppercase)
        clean = normalize_br_document(v)

        # Identifica tipo
        doc_type = get_document_type(clean)

        if doc_type == "CPF":
            if not validate_cpf(clean):
                raise ValueError("CPF inválido")
        elif doc_type == "CNPJ":
            if not validate_cnpj(clean):
                raise ValueError("CNPJ inválido")
        else:
            raise ValueError("Documento inválido (deve ser CPF ou CNPJ)")

        # Retorna normalizado (sem formatação, uppercase)
        return clean

    @property
    def document_type(self) -> Literal["CPF", "CNPJ"]:
        """Tipo do documento"""
        return get_document_type(self.document)

    @property
    def is_alphanumeric_cnpj(self) -> bool:
        """Verifica se é CNPJ alfanumérico (novo formato)"""
        if self.document_type == "CNPJ":
            return is_cnpj_alphanumeric(self.document)
        return False

    def formatted(self) -> str:
        """Retorna documento formatado"""
        if self.document_type == "CPF":
            return format_cpf(self.document)
        return format_cnpj(self.document)


class SellerDocument(BaseModel):
    """
    Documento de seller (sempre CNPJ, pode ser alfanumérico).
    """

    cnpj: str = Field(
        ...,
        min_length=14,
        max_length=20,
        description="CNPJ (numérico ou alfanumérico a partir de 2026)"
    )

    @field_validator("cnpj")
    @classmethod
    def validate_seller_cnpj(cls, v: str) -> str:
        """Valida CNPJ do seller"""
        clean = normalize_br_document(v)

        if len(clean) != 14:
            raise ValueError("CNPJ deve ter 14 caracteres")

        if not validate_cnpj(clean):
            raise ValueError("CNPJ inválido")

        return clean

    @property
    def is_alphanumeric(self) -> bool:
        """Verifica se é CNPJ alfanumérico"""
        return is_cnpj_alphanumeric(self.cnpj)

    def formatted(self) -> str:
        """CNPJ formatado"""
        return format_cnpj(self.cnpj)
```

### 4. Migration do Banco

```python
# alembic/versions/xxx_cnpj_alphanumeric_2026.py
"""
Prepara banco para CNPJ alfanumérico (2026)

Revision ID: xxx
Revises: yyy
Create Date: 2025-10-24
"""
from alembic import op
import sqlalchemy as sa

revision = 'xxx'
down_revision = 'yyy'
branch_labels = None
depends_on = None

def upgrade():
    # 1. Aumentar tamanho do campo business_document
    op.alter_column(
        'sellers',
        'business_document',
        type_=sa.String(20),  # De 14 para 20 (aceita formatação)
        existing_type=sa.String(14)
    )

    # 2. Normalizar documentos existentes (garantir uppercase)
    op.execute("""
        UPDATE sellers
        SET business_document = UPPER(
            REGEXP_REPLACE(business_document, '[^A-Z0-9]', '', 'g')
        )
    """)

    # 3. Adicionar constraint para formato válido
    op.create_check_constraint(
        'ck_sellers_business_document_format',
        'sellers',
        """
        LENGTH(REGEXP_REPLACE(business_document, '[^A-Z0-9]', '', 'g')) IN (11, 14)
        AND business_document ~ '^[A-Z0-9\.\-/]+$'
        """
    )

    # 4. Recriar índice com UPPER (case-insensitive)
    op.drop_index('idx_sellers_document', table_name='sellers')
    op.execute("""
        CREATE UNIQUE INDEX idx_sellers_business_document_upper
        ON sellers (UPPER(REGEXP_REPLACE(business_document, '[^A-Z0-9]', '', 'g')))
    """)

    # 5. Adicionar coluna para flag de formato (opcional, para analytics)
    op.add_column(
        'sellers',
        sa.Column(
            'document_is_alphanumeric',
            sa.Boolean(),
            nullable=True,
            server_default='false'
        )
    )

    # 6. Atualizar flag para documentos existentes
    op.execute("""
        UPDATE sellers
        SET document_is_alphanumeric = (
            business_document ~ '[A-Z]'
        )
    """)

    # 7. Adicionar comentário
    op.execute("""
        COMMENT ON COLUMN sellers.business_document IS
        'CPF (11 dígitos) ou CNPJ (14 caracteres - alfanumérico a partir de 2026)'
    """)

def downgrade():
    # Reverter mudanças
    op.drop_column('sellers', 'document_is_alphanumeric')
    op.drop_constraint('ck_sellers_business_document_format', 'sellers')
    op.execute("DROP INDEX IF EXISTS idx_sellers_business_document_upper")
    op.create_index('idx_sellers_document', 'sellers', ['business_document'])
    op.alter_column(
        'sellers',
        'business_document',
        type_=sa.String(14),
        existing_type=sa.String(20)
    )
```

---

## ✅ VALIDAÇÃO {#validacao}

### Testes Unitários

```python
# tests/unit/test_br_validators.py
import pytest
from app.utils.br_validators import (
    validate_cpf,
    validate_cnpj,
    validate_cnpj_numeric,
    validate_cnpj_alphanumeric,
    format_cnpj,
    normalize_br_document,
    is_cnpj_alphanumeric
)

class TestCNPJValidation:
    """Testes para validação de CNPJ (2026 ready)"""

    # CNPJ Numérico (legado)
    def test_validate_cnpj_numeric_valid(self):
        assert validate_cnpj("12.345.678/0001-90") == True
        assert validate_cnpj("12345678000190") == True

    def test_validate_cnpj_numeric_invalid(self):
        assert validate_cnpj("12.345.678/0001-99") == False
        assert validate_cnpj("11111111111111") == False

    # CNPJ Alfanumérico (novo formato 2026)
    def test_validate_cnpj_alphanumeric_valid(self):
        assert validate_cnpj("1A.B45.C78/0D01-E2") == True
        assert validate_cnpj("1AB45C780D01E2") == True
        assert validate_cnpj("AA.BBB.CCC/DDDD-EE") == True

    def test_validate_cnpj_alphanumeric_invalid_characters(self):
        # Não pode ter I ou O
        assert validate_cnpj("1I.B45.C78/0D01-E2") == False
        assert validate_cnpj("1O.B45.C78/0D01-E2") == False

    def test_validate_cnpj_alphanumeric_invalid_length(self):
        assert validate_cnpj("1AB45C780D01") == False  # Muito curto
        assert validate_cnpj("1AB45C780D01E2FF") == False  # Muito longo

    # Formato misto (transição)
    def test_validate_cnpj_mixed_format(self):
        assert validate_cnpj("12.A45.678/0001-90") == True
        assert validate_cnpj("A2.345.B78/C001-D0") == True

    # Detecção de tipo
    def test_is_cnpj_alphanumeric(self):
        assert is_cnpj_alphanumeric("12345678000190") == False
        assert is_cnpj_alphanumeric("1AB45C780D01E2") == True
        assert is_cnpj_alphanumeric("12A45678000190") == True

    # Formatação
    def test_format_cnpj_numeric(self):
        assert format_cnpj("12345678000190") == "12.345.678/0001-90"

    def test_format_cnpj_alphanumeric(self):
        assert format_cnpj("1AB45C780D01E2") == "1A.B45.C78/0D01-E2"
        assert format_cnpj("1ab45c780d01e2") == "1A.B45.C78/0D01-E2"  # Uppercase

    # Normalização
    def test_normalize_br_document(self):
        assert normalize_br_document("12.345.678/0001-90") == "12345678000190"
        assert normalize_br_document("1a.b45.c78/0d01-e2") == "1AB45C780D01E2"
        assert normalize_br_document("1a b45-c78/0d01.e2") == "1AB45C780D01E2"


class TestCPFValidation:
    """Testes para validação de CPF (permanece numérico)"""

    def test_validate_cpf_valid(self):
        assert validate_cpf("123.456.789-09") == True
        assert validate_cpf("12345678909") == True

    def test_validate_cpf_invalid(self):
        assert validate_cpf("123.456.789-00") == False
        assert validate_cpf("11111111111") == False
```

### Testes de Integração

```python
# tests/integration/test_seller_cnpj.py
import pytest
from httpx import AsyncClient
from app.main import app

@pytest.mark.asyncio
class TestSellerCNPJ:
    """Testes de integração para CNPJ de sellers"""

    async def test_create_seller_cnpj_numeric(self, client: AsyncClient):
        """Seller com CNPJ numérico (formato legado)"""
        response = await client.post("/api/v1/sellers", json={
            "business_document": "12.345.678/0001-90",
            "business_name": "Empresa Teste LTDA",
            # ... outros campos
        })
        assert response.status_code == 201
        data = response.json()
        assert data["business_document"] == "12345678000190"  # Normalizado

    async def test_create_seller_cnpj_alphanumeric(self, client: AsyncClient):
        """Seller com CNPJ alfanumérico (formato novo 2026)"""
        response = await client.post("/api/v1/sellers", json={
            "business_document": "1A.B45.C78/0D01-E2",
            "business_name": "Empresa Futura LTDA",
            # ... outros campos
        })
        assert response.status_code == 201
        data = response.json()
        assert data["business_document"] == "1AB45C780D01E2"  # Normalizado uppercase

    async def test_search_seller_case_insensitive(self, client: AsyncClient):
        """Busca deve ser case-insensitive para CNPJ alfanumérico"""
        # Criar seller com CNPJ alfanumérico
        await client.post("/api/v1/sellers", json={
            "business_document": "1AB45C780D01E2",
            "business_name": "Empresa ABC",
        })

        # Buscar com lowercase deve funcionar
        response = await client.get("/api/v1/sellers/cnpj/1ab45c780d01e2")
        assert response.status_code == 200

        # Buscar com uppercase deve funcionar
        response = await client.get("/api/v1/sellers/cnpj/1AB45C780D01E2")
        assert response.status_code == 200
```

---

## 🔄 MIGRATION PATH {#migration}

### Checklist de Preparação

- [ ] **Database Schema**
  - [ ] Aumentar `business_document` para VARCHAR(20)
  - [ ] Adicionar constraint para aceitar alfanumérico
  - [ ] Criar índice case-insensitive
  - [ ] Normalizar documentos existentes (uppercase)

- [ ] **Validadores**
  - [ ] Implementar `validate_cnpj_alphanumeric()`
  - [ ] Atualizar `validate_cnpj()` para aceitar ambos formatos
  - [ ] Adicionar `is_cnpj_alphanumeric()`
  - [ ] Atualizar `format_cnpj()` para alfanumérico

- [ ] **API**
  - [ ] Atualizar schemas Pydantic
  - [ ] Garantir normalização (uppercase) antes de salvar
  - [ ] Busca case-insensitive

- [ ] **Testes**
  - [ ] Testes unitários (numérico + alfanumérico)
  - [ ] Testes de integração
  - [ ] Testes de migration

- [ ] **Documentação**
  - [ ] Atualizar API docs
  - [ ] Avisar usuários sobre novo formato
  - [ ] FAQ sobre CNPJ 2026

- [ ] **Monitoramento**
  - [ ] Métrica: % CNPJs alfanuméricos
  - [ ] Alertas de validação

---

## 📚 REFERÊNCIAS

### Receita Federal

- Instrução Normativa RFB (aguardando publicação oficial)
- Portal do CNPJ: https://servicos.receita.fazenda.gov.br/

### Padrões Internacionais

- **UE**: VAT Alfanumérico (exemplo: GB123456789)
- **EUA**: EIN (Employer Identification Number)
- **ISO 6523**: Identificação de organizações

### Recursos Técnicos

- Regex para validação: `^[A-Z0-9]{14}$`
- Caracteres excluídos: `I`, `O` (confusão com `1`, `0`)
- Case: Sempre **UPPERCASE** para armazenamento

---

## ⚠️ AVISOS IMPORTANTES

1. **Algoritmo de DV**: A Receita Federal ainda não divulgou oficialmente o algoritmo de cálculo dos dígitos verificadores para CNPJ alfanumérico. Implementação atual valida apenas formato.

2. **Coexistência**: Durante período de transição (estimado 2026-2030), AMBOS os formatos devem ser aceitos.

3. **Case-Sensitivity**: Sempre armazenar em **UPPERCASE** e fazer buscas **case-insensitive**.

4. **Backward Compatibility**: CNPJs numéricos antigos permanecem válidos indefinidamente.

5. **Testing**: Testar exaustivamente com ambos os formatos antes de produção.

---

**Documento preparado em Outubro 2025 - Atualizar quando Receita Federal publicar especificação oficial**

*Versão: 1.0.0*
