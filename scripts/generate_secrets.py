#!/usr/bin/env python3
"""
UAILOOP - Gerador de Senhas Seguras
====================================

Gera todas as senhas e tokens necessários para o arquivo .env

Uso:
    python scripts/generate_secrets.py

Output:
    Senhas formatadas prontas para copiar para o .env
"""

import secrets
import string
import sys
from typing import Tuple


def generate_password(length: int = 32, include_special: bool = True) -> str:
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
        special_chars = "!@#$%^&*()-_=+[]{}|;:,.<>?"
        alphabet += special_chars

    # Garante que tem pelo menos 1 de cada tipo
    if include_special:
        password = [
            secrets.choice(string.ascii_lowercase),
            secrets.choice(string.ascii_uppercase),
            secrets.choice(string.digits),
            secrets.choice("!@#$%^&*()-_=+"),
        ]
        # Preenche o resto
        password += [secrets.choice(alphabet) for _ in range(length - 4)]
    else:
        password = [secrets.choice(alphabet) for _ in range(length)]

    # Embaralha
    secrets.SystemRandom().shuffle(password)
    return "".join(password)


def generate_token(length: int = 32) -> str:
    """
    Gera token URL-safe (base64).
    Ideal para SECRET_KEY, JWT_SECRET_KEY, etc.

    Args:
        length: Número de bytes (resultado será maior em base64)

    Returns:
        Token URL-safe
    """
    return secrets.token_urlsafe(length)


def generate_uuid() -> str:
    """
    Gera UUID v4

    Returns:
        UUID string
    """
    import uuid

    return str(uuid.uuid4())


def validate_password_strength(password: str) -> Tuple[bool, str]:
    """
    Valida força da senha.

    Args:
        password: Senha a validar

    Returns:
        Tuple (is_valid, message)
    """
    if len(password) < 12:
        return False, "Senha muito curta (mínimo 12 caracteres)"

    has_lower = any(c.islower() for c in password)
    has_upper = any(c.isupper() for c in password)
    has_digit = any(c.isdigit() for c in password)

    if not (has_lower and has_upper and has_digit):
        return False, "Senha deve ter letras maiúsculas, minúsculas e números"

    return True, "Senha forte"


def print_header():
    """Imprime cabeçalho do script"""
    print("=" * 80)
    print("UAILOOP - Gerador de Senhas Seguras")
    print("=" * 80)
    print()


def print_section(title: str):
    """Imprime título de seção"""
    print(f"# {'=' * 76}")
    print(f"# {title}")
    print(f"# {'=' * 76}")


def print_warning():
    """Imprime avisos importantes"""
    print("⚠️  AVISOS IMPORTANTES:")
    print()
    print("1. Gere senhas DIFERENTES para cada ambiente (dev, staging, prod)")
    print("2. NUNCA compartilhe ou commite essas senhas no Git")
    print("3. Armazene em local seguro:")
    print("   - 1Password: https://1password.com/")
    print("   - LastPass: https://www.lastpass.com/")
    print("   - Bitwarden: https://bitwarden.com/")
    print("4. Copie as senhas abaixo para seu arquivo .env")
    print("5. DELETE este output após copiar (não deixe em terminal/arquivo)")
    print()
    print("=" * 80)
    print()


def generate_all_secrets():
    """Gera todos os secrets necessários"""
    print_header()
    print_warning()

    # Security - Tokens URL-safe
    print_section("SECURITY - [COPIAR PARA .env]")
    secret_key = generate_token(32)
    jwt_secret = generate_token(32)

    # Garantir que são diferentes
    while jwt_secret == secret_key:
        jwt_secret = generate_token(32)

    print(f"SECRET_KEY={secret_key}")
    print(f"JWT_SECRET_KEY={jwt_secret}")
    print()

    # Database
    print_section("DATABASE")
    db_password = generate_password(32, include_special=False)
    print(f"POSTGRES_PASSWORD={db_password}")
    print()

    # Redis
    print_section("REDIS")
    redis_password = generate_password(32, include_special=False)
    print(f"REDIS_PASSWORD={redis_password}")
    print()

    # RabbitMQ
    print_section("RABBITMQ")
    rabbitmq_password = generate_password(32, include_special=False)
    print(f"RABBITMQ_PASSWORD={rabbitmq_password}")
    print()

    # Webhooks
    print_section("WEBHOOKS")
    webhook_secret = generate_token(32)
    print(f"PAGARME_WEBHOOK_SECRET={webhook_secret}")
    print()

    # Admin User (opcional)
    print_section("ADMIN USER (opcional)")
    admin_password = generate_password(16)  # Senha mais curta, vai ser trocada
    print(f"ADMIN_INITIAL_PASSWORD={admin_password}")
    print()

    print("=" * 80)
    print("✅ Senhas geradas com sucesso!")
    print("=" * 80)
    print()

    # Estatísticas
    print("📊 Estatísticas:")
    print(f"   - Total de secrets gerados: 7")
    print(f"   - Comprimento médio: ~32 caracteres")
    print(f"   - Entropia: ~256 bits (muito seguro)")
    print()

    # Próximos passos
    print("📋 Próximos passos:")
    print()
    print("1. Copie as senhas acima")
    print("2. Cole no arquivo .env (substituindo as linhas vazias)")
    print("3. Salve o arquivo .env")
    print("4. DELETE este output (Ctrl+L ou clear)")
    print("5. NUNCA compartilhe essas senhas")
    print()
    print("=" * 80)


def generate_single_secret(secret_type: str):
    """
    Gera um único secret baseado no tipo.

    Args:
        secret_type: Tipo de secret a gerar
    """
    secret_type = secret_type.lower()

    if secret_type in ["secret", "token", "jwt"]:
        secret = generate_token(32)
        print(f"{secret}")
    elif secret_type in ["password", "pass", "pwd"]:
        secret = generate_password(32, include_special=False)
        print(f"{secret}")
    elif secret_type == "uuid":
        secret = generate_uuid()
        print(f"{secret}")
    else:
        print(f"❌ Tipo desconhecido: {secret_type}")
        print("   Tipos válidos: secret, token, jwt, password, pass, pwd, uuid")
        sys.exit(1)


def main():
    """Função principal"""
    if len(sys.argv) > 1:
        # Modo: gerar um único secret
        generate_single_secret(sys.argv[1])
    else:
        # Modo: gerar todos os secrets
        generate_all_secrets()


if __name__ == "__main__":
    main()
