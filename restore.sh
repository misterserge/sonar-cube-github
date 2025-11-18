#!/bin/bash

# Скрипт для восстановления бэкапа SonarQube

set -e

BACKUP_DIR="backups"

echo "🔄 Восстановление бэкапа SonarQube..."

# Проверка что контейнеры запущены
if ! docker-compose ps | grep -q "Up"; then
    echo "❌ Контейнеры SonarQube не запущены. Запускаем..."
    docker-compose up -d
    sleep 10
fi

# Список доступных бэкапов
echo "📋 Доступные бэкапы:"
ls -lh $BACKUP_DIR/*.sql 2>/dev/null || { echo "❌ Бэкапы не найдены"; exit 1; }

# Выбор последнего бэкапа или указанного пользователем
if [ -z "$1" ]; then
    BACKUP_FILE=$(ls -t $BACKUP_DIR/*.sql | head -1)
    echo ""
    echo "⚠️  Будет восстановлен последний бэкап: $BACKUP_FILE"
    echo "Для восстановления другого бэкапа используйте: $0 <путь_к_файлу>"
else
    BACKUP_FILE=$1
fi

# Подтверждение
read -p "⚠️  ВНИМАНИЕ: Текущие данные будут ЗАМЕНЕНЫ. Продолжить? (yes/no): " -r
if [[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
    echo "❌ Отменено"
    exit 1
fi

# Остановка SonarQube для безопасного восстановления
echo "⏸  Остановка SonarQube..."
docker-compose stop sonarqube

# Восстановление базы данных
echo "📦 Восстановление базы данных из $BACKUP_FILE..."
docker-compose exec -T db psql -U sonar sonar < $BACKUP_FILE

# Перезапуск SonarQube
echo "▶️  Запуск SonarQube..."
docker-compose start sonarqube

# Ожидание запуска
echo "⏳ Ожидание запуска SonarQube..."
sleep 30

echo ""
echo "✅ Восстановление завершено!"
echo "🌐 Откройте http://localhost:9000"

