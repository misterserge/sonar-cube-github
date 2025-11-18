#!/bin/bash

# Скрипт для автоматического бэкапа SonarQube

set -e

BACKUP_DIR="backups"
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="$BACKUP_DIR/sonarqube_backup_$DATE.sql"

# Создать директорию для бэкапов
mkdir -p $BACKUP_DIR

echo "🔄 Начинаем бэкап SonarQube..."

# Проверка что контейнеры запущены
if ! docker-compose ps | grep -q "Up"; then
    echo "❌ Контейнеры SonarQube не запущены"
    exit 1
fi

# Бэкап базы данных
echo "📦 Создание бэкапа базы данных..."
docker-compose exec -T db pg_dump -U sonar sonar > $BACKUP_FILE

# Проверка размера файла
FILESIZE=$(stat -f%z "$BACKUP_FILE" 2>/dev/null || stat -c%s "$BACKUP_FILE" 2>/dev/null)
if [ $FILESIZE -lt 1000 ]; then
    echo "❌ Бэкап слишком маленький, возможно что-то пошло не так"
    exit 1
fi

echo "✅ Бэкап успешно создан: $BACKUP_FILE"
echo "📊 Размер: $(du -h $BACKUP_FILE | cut -f1)"

# Удаление старых бэкапов (старше 30 дней)
echo "🧹 Удаление старых бэкапов (>30 дней)..."
find $BACKUP_DIR -name "sonarqube_backup_*.sql" -mtime +30 -delete

# Показать список бэкапов
echo ""
echo "📋 Доступные бэкапы:"
ls -lh $BACKUP_DIR/*.sql | tail -5

echo ""
echo "✅ Готово!"

