"""Створює server/users.json з демонстраційними обліковими записами.

Файл users.json навмисно НЕ зберігається у git-репозиторії (містить bcrypt-хеші
паролів), тому перед першим запуском сервера його потрібно згенерувати цим
скриптом.

Демонстраційні облікові записи (лише для локального стенду):
    alice / secret    (роль: user)
    admin / admin123  (роль: admin)
"""
import json
import os

import bcrypt

USERS_PATH = os.path.join(os.path.dirname(__file__), "..", "users.json")


def make_hash(password: str) -> str:
    return bcrypt.hashpw(password.encode(), bcrypt.gensalt(rounds=12)).decode()


def main():
    users = {
        "alice": {"pwd": make_hash("secret"), "role": "user", "totp_secret": None},
        "admin": {"pwd": make_hash("admin123"), "role": "admin", "totp_secret": None},
    }
    path = os.path.abspath(USERS_PATH)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(users, f, ensure_ascii=False, indent=2)
    print(f"Створено {path} з обліковими записами: {', '.join(users)}")


if __name__ == "__main__":
    main()
