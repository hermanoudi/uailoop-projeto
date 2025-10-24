# ============================================================================
# UAILOOP - Makefile
# ============================================================================
# Comandos úteis para desenvolvimento
#
# Uso:
#   make help          - Mostra todos os comandos disponíveis
#   make setup         - Setup inicial do projeto
#   make dev           - Inicia servidor de desenvolvimento
#   make docker-up     - Sobe containers Docker
#   make test          - Executa testes
# ============================================================================

.PHONY: help
help: ## Mostra esta mensagem de ajuda
	@echo "============================================================================"
	@echo "UAILOOP - Comandos Disponíveis"
	@echo "============================================================================"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'
	@echo ""

# ============================================================================
# SETUP & INSTALAÇÃO
# ============================================================================

.PHONY: setup
setup: ## Setup inicial completo do projeto
	@echo "🚀 Executando setup inicial..."
	@bash scripts/setup.sh

.PHONY: install
install: ## Instala dependências com UV
	@echo "📦 Instalando dependências..."
	uv sync

.PHONY: install-dev
install-dev: ## Instala dependências de desenvolvimento
	@echo "📦 Instalando dependências de desenvolvimento..."
	uv sync --group dev

.PHONY: generate-secrets
generate-secrets: ## Gera senhas seguras para .env
	@echo "🔐 Gerando senhas seguras..."
	@python scripts/generate_secrets.py

.PHONY: env
env: ## Cria arquivo .env a partir do .env.example
	@if [ -f .env ]; then \
		echo "⚠️  Arquivo .env já existe!"; \
		read -p "Sobrescrever? (s/N): " confirm; \
		if [ "$$confirm" = "s" ] || [ "$$confirm" = "S" ]; then \
			cp .env.example .env; \
			echo "✅ Arquivo .env criado"; \
		fi \
	else \
		cp .env.example .env; \
		echo "✅ Arquivo .env criado"; \
		echo "📝 Agora execute: make generate-secrets"; \
	fi

# ============================================================================
# DESENVOLVIMENTO
# ============================================================================

.PHONY: dev
dev: ## Inicia servidor de desenvolvimento
	@echo "🚀 Iniciando servidor de desenvolvimento..."
	uv run uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

.PHONY: dev-debug
dev-debug: ## Inicia servidor em modo debug
	@echo "🐛 Iniciando servidor em modo debug..."
	DEBUG=true uv run uvicorn app.main:app --reload --host 0.0.0.0 --port 8000 --log-level debug

.PHONY: shell
shell: ## Abre shell Python com contexto da aplicação
	@echo "🐍 Abrindo shell Python..."
	uv run python

.PHONY: ipython
ipython: ## Abre IPython shell
	@echo "🐍 Abrindo IPython shell..."
	uv run ipython

# ============================================================================
# DOCKER
# ============================================================================

.PHONY: docker-build
docker-build: ## Build da imagem Docker
	@echo "🐳 Building Docker image..."
	docker-compose build

.PHONY: docker-up
docker-up: ## Sobe containers Docker
	@echo "🐳 Subindo containers..."
	docker-compose up -d
	@echo "✅ Containers iniciados!"
	@echo "   PostgreSQL: localhost:5432"
	@echo "   Redis: localhost:6379"
	@echo "   RabbitMQ: localhost:5672"
	@echo "   RabbitMQ Management: http://localhost:15672"

.PHONY: docker-down
docker-down: ## Para containers Docker
	@echo "🐳 Parando containers..."
	docker-compose down

.PHONY: docker-logs
docker-logs: ## Mostra logs dos containers
	docker-compose logs -f

.PHONY: docker-ps
docker-ps: ## Lista containers rodando
	docker-compose ps

.PHONY: docker-restart
docker-restart: ## Reinicia containers Docker
	@echo "🐳 Reiniciando containers..."
	docker-compose restart

.PHONY: docker-clean
docker-clean: ## Remove containers, volumes e imagens
	@echo "⚠️  Removendo TODOS os containers, volumes e imagens..."
	@read -p "Tem certeza? (s/N): " confirm; \
	if [ "$$confirm" = "s" ] || [ "$$confirm" = "S" ]; then \
		docker-compose down -v --rmi all; \
		echo "✅ Limpeza concluída"; \
	fi

# ============================================================================
# DATABASE
# ============================================================================

.PHONY: db-migrate
db-migrate: ## Executa migrations do banco
	@echo "🔄 Executando migrations..."
	uv run alembic upgrade head

.PHONY: db-rollback
db-rollback: ## Desfaz última migration
	@echo "⏪ Desfazendo última migration..."
	uv run alembic downgrade -1

.PHONY: db-create-migration
db-create-migration: ## Cria nova migration (use: make db-create-migration MSG="descrição")
	@if [ -z "$(MSG)" ]; then \
		echo "❌ Erro: Forneça uma mensagem"; \
		echo "Uso: make db-create-migration MSG=\"sua mensagem\""; \
		exit 1; \
	fi
	@echo "📝 Criando migration: $(MSG)..."
	uv run alembic revision --autogenerate -m "$(MSG)"

.PHONY: db-reset
db-reset: ## CUIDADO: Reseta o banco (apaga tudo e recria)
	@echo "⚠️  CUIDADO: Isto vai APAGAR TODOS OS DADOS!"
	@read -p "Tem certeza? Digite 'RESET' para confirmar: " confirm; \
	if [ "$$confirm" = "RESET" ]; then \
		docker-compose down -v; \
		docker-compose up -d db; \
		sleep 3; \
		uv run alembic upgrade head; \
		echo "✅ Banco resetado"; \
	else \
		echo "❌ Operação cancelada"; \
	fi

.PHONY: db-shell
db-shell: ## Abre shell do PostgreSQL
	@echo "🗄️  Abrindo shell PostgreSQL..."
	docker-compose exec db psql -U $${POSTGRES_USER:-uailoop_user} -d $${POSTGRES_DB:-uailoop_db}

.PHONY: db-backup
db-backup: ## Cria backup do banco
	@echo "💾 Criando backup..."
	@mkdir -p backups
	@TIMESTAMP=$$(date +%Y%m%d_%H%M%S); \
	docker-compose exec -T db pg_dump -U $${POSTGRES_USER:-uailoop_user} $${POSTGRES_DB:-uailoop_db} > backups/backup_$$TIMESTAMP.sql
	@echo "✅ Backup criado: backups/backup_$$TIMESTAMP.sql"

# ============================================================================
# CELERY (Workers)
# ============================================================================

.PHONY: worker
worker: ## Inicia Celery worker
	@echo "👷 Iniciando Celery worker..."
	uv run celery -A app.core.celery_app worker --loglevel=info -Q critical,default,low

.PHONY: worker-beat
worker-beat: ## Inicia Celery beat (tarefas agendadas)
	@echo "🕐 Iniciando Celery beat..."
	uv run celery -A app.core.celery_app beat --loglevel=info

.PHONY: worker-flower
worker-flower: ## Inicia Flower (monitoring de workers)
	@echo "🌺 Iniciando Flower..."
	uv run celery -A app.core.celery_app flower

# ============================================================================
# TESTES
# ============================================================================

.PHONY: test
test: ## Executa todos os testes
	@echo "🧪 Executando testes..."
	uv run pytest

.PHONY: test-cov
test-cov: ## Executa testes com coverage
	@echo "🧪 Executando testes com coverage..."
	uv run pytest --cov=app --cov-report=html --cov-report=term

.PHONY: test-watch
test-watch: ## Executa testes em modo watch
	@echo "👀 Executando testes em modo watch..."
	uv run ptw

.PHONY: test-unit
test-unit: ## Executa apenas testes unitários
	@echo "🧪 Executando testes unitários..."
	uv run pytest tests/unit

.PHONY: test-integration
test-integration: ## Executa apenas testes de integração
	@echo "🧪 Executando testes de integração..."
	uv run pytest tests/integration

# ============================================================================
# CODE QUALITY
# ============================================================================

.PHONY: format
format: ## Formata código com Black e isort
	@echo "✨ Formatando código..."
	uv run black app tests
	uv run isort app tests

.PHONY: lint
lint: ## Executa linters (ruff, mypy)
	@echo "🔍 Executando linters..."
	uv run ruff check app tests
	uv run mypy app

.PHONY: lint-fix
lint-fix: ## Corrige problemas de lint automaticamente
	@echo "🔧 Corrigindo problemas de lint..."
	uv run ruff check --fix app tests

.PHONY: check
check: format lint test ## Executa formatação, lint e testes
	@echo "✅ Verificação completa concluída!"

.PHONY: pre-commit
pre-commit: ## Instala pre-commit hooks
	@echo "🪝 Instalando pre-commit hooks..."
	uv run pre-commit install
	@echo "✅ Pre-commit hooks instalados"

.PHONY: pre-commit-run
pre-commit-run: ## Executa pre-commit em todos os arquivos
	@echo "🪝 Executando pre-commit..."
	uv run pre-commit run --all-files

# ============================================================================
# SEGURANÇA
# ============================================================================

.PHONY: check-secrets
check-secrets: ## Verifica se há secrets no código
	@echo "🔐 Verificando secrets..."
	@if command -v detect-secrets >/dev/null 2>&1; then \
		detect-secrets scan; \
	else \
		echo "⚠️  detect-secrets não instalado"; \
		echo "Instale com: pip install detect-secrets"; \
	fi

.PHONY: check-deps
check-deps: ## Verifica vulnerabilidades nas dependências
	@echo "🔒 Verificando vulnerabilidades..."
	@if command -v safety >/dev/null 2>&1; then \
		uv run safety check; \
	else \
		echo "⚠️  safety não instalado"; \
		echo "Instale com: uv add --dev safety"; \
	fi

# ============================================================================
# DOCUMENTAÇÃO
# ============================================================================

.PHONY: docs
docs: ## Abre documentação no navegador
	@echo "📚 Abrindo documentação..."
	@if command -v open >/dev/null 2>&1; then \
		open http://localhost:8000/docs; \
	elif command -v xdg-open >/dev/null 2>&1; then \
		xdg-open http://localhost:8000/docs; \
	else \
		echo "📖 Acesse: http://localhost:8000/docs"; \
	fi

.PHONY: docs-build
docs-build: ## Gera documentação estática
	@echo "📚 Gerando documentação..."
	@echo "⚠️  Comando não implementado ainda"

# ============================================================================
# LIMPEZA
# ============================================================================

.PHONY: clean
clean: ## Remove arquivos temporários
	@echo "🧹 Limpando arquivos temporários..."
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete
	find . -type d -name "*.egg-info" -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name ".pytest_cache" -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name ".mypy_cache" -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name ".ruff_cache" -exec rm -rf {} + 2>/dev/null || true
	rm -rf htmlcov/
	rm -rf .coverage
	@echo "✅ Limpeza concluída"

.PHONY: clean-all
clean-all: clean docker-clean ## Remove TUDO (containers, volumes, cache)
	@echo "⚠️  Remoção completa concluída"

# ============================================================================
# UTILITÁRIOS
# ============================================================================

.PHONY: version
version: ## Mostra versões de ferramentas
	@echo "📋 Versões:"
	@echo ""
	@python --version 2>/dev/null || echo "Python: não instalado"
	@uv --version 2>/dev/null || echo "UV: não instalado"
	@docker --version 2>/dev/null || echo "Docker: não instalado"
	@docker-compose --version 2>/dev/null || echo "Docker Compose: não instalado"
	@git --version 2>/dev/null || echo "Git: não instalado"

.PHONY: info
info: ## Mostra informações do projeto
	@echo "============================================================================"
	@echo "UAILOOP - Informações do Projeto"
	@echo "============================================================================"
	@echo ""
	@echo "📦 Dependências:"
	@uv tree 2>/dev/null || echo "   Execute 'uv sync' primeiro"
	@echo ""
	@echo "🐳 Containers:"
	@docker-compose ps 2>/dev/null || echo "   Nenhum container rodando"
	@echo ""

.PHONY: update
update: ## Atualiza dependências
	@echo "⬆️  Atualizando dependências..."
	uv sync --upgrade

# ============================================================================
# DEFAULT
# ============================================================================

.DEFAULT_GOAL := help
