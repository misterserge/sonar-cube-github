#!/bin/bash

# Скрипт для развертывания SonarQube на VPS

set -e

echo "🚀 Развертывание SonarQube..."

# Проверка Docker
if ! command -v docker &> /dev/null; then
    echo "❌ Docker не установлен. Устанавливаю..."
    curl -fsSL https://get.docker.com -o get-docker.sh
    sudo sh get-docker.sh
    sudo usermod -aG docker $USER
fi

# Проверка Docker Compose
if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose не установлен. Устанавливаю..."
    sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    sudo chmod +x /usr/local/bin/docker-compose
fi

# Настройка системных параметров
echo "⚙️  Настройка системных параметров..."
sudo sysctl -w vm.max_map_count=524288
sudo sysctl -w fs.file-max=131072
echo "vm.max_map_count=524288" | sudo tee -a /etc/sysctl.conf
echo "fs.file-max=131072" | sudo tee -a /etc/sysctl.conf

# Создание .env файла если его нет
if [ ! -f .env ]; then
    echo "📝 Создание .env файла..."
    cp .env.example .env
    echo "⚠️  Не забудьте изменить пароли в .env файле!"
fi

# Запуск контейнеров
echo "🐳 Запуск Docker контейнеров..."
docker-compose down
docker-compose up -d

# Ожидание запуска
echo "⏳ Ожидание запуска SonarQube (это может занять 2-3 минуты)..."
sleep 30

# Проверка статуса
echo "📊 Проверка статуса..."
docker-compose ps

echo ""
echo "✅ Развертывание завершено!"
echo ""
echo "📝 Следующие шаги:"
echo "1. Откройте http://$(curl -s ifconfig.me):9000"
echo "2. Войдите с логином 'admin' и паролем 'admin'"
echo "3. Смените пароль"
echo "4. Создайте новый проект и сгенерируйте токен"
echo "5. Добавьте токен в GitHub Secrets"
echo ""
echo "📋 Полезные команды:"
echo "  docker-compose logs -f sonarqube  # Просмотр логов"
echo "  docker-compose restart            # Перезапуск"
echo "  docker-compose down               # Остановка"

