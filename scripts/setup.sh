#!/bin/bash

# ============================================================================
# UAILOOP - Script de Setup Inicial
# ============================================================================
# Este script configura o ambiente de desenvolvimento local
# Executar: bash scripts/setup.sh
# ============================================================================

set -e  # Exit on error

echo "============================================================================"
echo "🚀 UAILOOP - Setup Inicial"
echo "============================================================================"
echo ""

# Cores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Funções auxiliares
print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# ============================================================================
# 1. Verificar pré-requisitos
# ============================================================================
echo "🔍 Verificando pré-requisitos..."
echo ""

# Python
if command -v python3 &> /dev/null; then
    PYTHON_VERSION=$(python3 --version)
    print_success "Python instalado: $PYTHON_VERSION"
else
    print_error "Python 3.12+ não encontrado. Instale: https://www.python.org/"
    exit 1
fi

# Docker
if command -v docker &> /dev/null; then
    DOCKER_VERSION=$(docker --version)
    print_success "Docker instalado: $DOCKER_VERSION"
else
    print_warning "Docker não encontrado. Recomendado para desenvolvimento."
    echo "   Instale em: https://www.docker.com/"
fi

# Docker Compose
if command -v docker-compose &> /dev/null; then
    COMPOSE_VERSION=$(docker-compose --version)
    print_success "Docker Compose instalado: $COMPOSE_VERSION"
else
    print_warning "Docker Compose não encontrado."
fi

# Git
if command -v git &> /dev/null; then
    GIT_VERSION=$(git --version)
    print_success "Git instalado: $GIT_VERSION"
else
    print_error "Git não encontrado. Instale: https://git-scm.com/"
    exit 1
fi

echo ""

# ============================================================================
# 2. Verificar se UV está instalado
# ============================================================================
echo "📦 Verificando UV (package manager)..."
echo ""

if command -v uv &> /dev/null; then
    UV_VERSION=$(uv --version)
    print_success "UV instalado: $UV_VERSION"
else
    print_warning "UV não encontrado. Instalando..."
    curl -LsSf https://astral.sh/uv/install.sh | sh

    # Adicionar UV ao PATH (temporário)
    export PATH="$HOME/.cargo/bin:$PATH"

    if command -v uv &> /dev/null; then
        print_success "UV instalado com sucesso!"
    else
        print_error "Falha ao instalar UV. Instale manualmente: https://github.com/astral-sh/uv"
        exit 1
    fi
fi

echo ""

# ============================================================================
# 3. Criar arquivo .env
# ============================================================================
echo "⚙️  Configurando variáveis de ambiente..."
echo ""

if [ -f ".env" ]; then
    print_warning "Arquivo .env já existe."
    read -p "   Deseja sobrescrever? (s/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Ss]$ ]]; then
        print_success "Mantendo .env existente"
    else
        cp .env.example .env
        print_success "Arquivo .env criado a partir de .env.example"
    fi
else
    cp .env.example .env
    print_success "Arquivo .env criado a partir de .env.example"
fi

echo ""

# ============================================================================
# 4. Gerar senhas seguras
# ============================================================================
echo "🔐 Gerando senhas seguras..."
echo ""

if [ -f "scripts/generate_secrets.py" ]; then
    print_warning "ATENÇÃO: As senhas serão exibidas APENAS UMA VEZ!"
    print_warning "Copie-as para um local seguro ANTES de prosseguir."
    echo ""
    read -p "Pressione ENTER para gerar senhas..."
    echo ""

    python3 scripts/generate_secrets.py

    echo ""
    print_warning "Copie as senhas acima e cole no arquivo .env"
    print_warning "Edite o arquivo .env: nano .env ou code .env"
    echo ""
    read -p "Pressione ENTER após preencher o .env..."
else
    print_warning "Script generate_secrets.py não encontrado"
    print_warning "Gere senhas manualmente: python -c \"import secrets; print(secrets.token_urlsafe(32))\""
fi

echo ""

# ============================================================================
# 5. Verificar .gitignore
# ============================================================================
echo "📝 Verificando .gitignore..."
echo ""

if [ -f ".gitignore" ]; then
    if grep -q "^\.env$" .gitignore; then
        print_success ".env está no .gitignore"
    else
        print_warning ".env NÃO está no .gitignore. Adicionando..."
        echo "" >> .gitignore
        echo "# Environment variables" >> .gitignore
        echo ".env" >> .gitignore
        echo ".env.local" >> .gitignore
        echo ".env.*.local" >> .gitignore
        print_success ".env adicionado ao .gitignore"
    fi
else
    print_warning ".gitignore não encontrado. Criando..."
    cat > .gitignore << 'EOF'
# Environment Variables
.env
.env.local
.env.*.local
.env.development
.env.staging
.env.production

# Secrets
*.key
*.pem
secrets/

# Python
__pycache__/
*.py[cod]
.venv/
venv/
ENV/

# Database
*.db
*.sqlite

# IDE
.vscode/
.idea/
*.swp

# OS
.DS_Store
Thumbs.db

# Logs
*.log
logs/
EOF
    print_success ".gitignore criado"
fi

echo ""

# ============================================================================
# 6. Instalar dependências
# ============================================================================
echo "📚 Instalando dependências..."
echo ""

if [ -f "pyproject.toml" ]; then
    uv sync
    print_success "Dependências instaladas com sucesso!"
else
    print_warning "pyproject.toml não encontrado. Pulando instalação de dependências."
fi

echo ""

# ============================================================================
# 7. Pre-commit hooks (opcional)
# ============================================================================
echo "🪝 Configurando pre-commit hooks..."
echo ""

read -p "Deseja instalar pre-commit hooks para segurança? (S/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Nn]$ ]]; then
    if command -v pre-commit &> /dev/null; then
        pre-commit install
        print_success "Pre-commit hooks instalados"
    else
        print_warning "pre-commit não encontrado. Instalando..."
        uv add --dev pre-commit
        pre-commit install
        print_success "Pre-commit hooks instalados"
    fi
else
    print_warning "Pre-commit hooks não instalados (recomendado para produção)"
fi

echo ""

# ============================================================================
# 8. Docker (opcional)
# ============================================================================
if command -v docker &> /dev/null; then
    echo "🐳 Docker Setup..."
    echo ""

    read -p "Deseja subir os containers agora? (S/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Nn]$ ]]; then
        if [ -f "docker-compose.yml" ]; then
            docker-compose up -d
            print_success "Containers iniciados!"
            echo ""
            echo "   Serviços disponíveis:"
            echo "   - PostgreSQL: localhost:5432"
            echo "   - Redis: localhost:6379"
            echo "   - RabbitMQ: localhost:5672"
            echo "   - RabbitMQ Management: http://localhost:15672"
        else
            print_warning "docker-compose.yml não encontrado"
        fi
    fi

    echo ""
fi

# ============================================================================
# 9. Validar configuração
# ============================================================================
echo "✅ Validando configuração..."
echo ""

if [ -f "app/core/config.py" ]; then
    python3 -c "
try:
    from app.core.config import settings
    print('✅ Configurações carregadas com sucesso!')
    print(f'   Ambiente: {settings.ENVIRONMENT}')
    print(f'   Debug: {settings.DEBUG}')
except Exception as e:
    print(f'❌ Erro ao carregar configurações: {e}')
    print('   Verifique se todas as variáveis obrigatórias estão no .env')
    exit(1)
" || print_error "Falha na validação. Verifique o arquivo .env"
else
    print_warning "app/core/config.py não encontrado. Pulando validação."
fi

echo ""

# ============================================================================
# 10. Próximos passos
# ============================================================================
echo "============================================================================"
echo "🎉 Setup concluído!"
echo "============================================================================"
echo ""
echo "📋 Próximos passos:"
echo ""
echo "1. Revisar e completar o arquivo .env com suas credenciais:"
echo "   ${YELLOW}nano .env${NC} ou ${YELLOW}code .env${NC}"
echo ""
echo "2. Se estiver usando Docker, os serviços já estão rodando."
echo "   Caso contrário, inicie-os com:"
echo "   ${YELLOW}docker-compose up -d${NC}"
echo ""
echo "3. Executar migrations do banco de dados:"
echo "   ${YELLOW}uv run alembic upgrade head${NC}"
echo ""
echo "4. Iniciar o servidor de desenvolvimento:"
echo "   ${YELLOW}uv run uvicorn app.main:app --reload${NC}"
echo ""
echo "5. Acessar a documentação da API:"
echo "   ${YELLOW}http://localhost:8000/docs${NC}"
echo ""
echo "6. Verificar os serviços:"
echo "   - API: http://localhost:8000"
echo "   - PostgreSQL: localhost:5432"
echo "   - Redis: localhost:6379"
echo "   - RabbitMQ Management: http://localhost:15672"
echo ""
echo "============================================================================"
echo "📚 Documentação:"
echo "   - System Design: ${YELLOW}system-design/SYSTEM_DESIGN.md${NC}"
echo "   - Análise Técnica: ${YELLOW}system-design/TECH_ANALYSIS.md${NC}"
echo "   - Guia de Segurança: ${YELLOW}system-design/SECURITY_GUIDE.md${NC}"
echo "============================================================================"
echo ""
echo "${GREEN}Bom desenvolvimento! 🚀${NC}"
echo ""
