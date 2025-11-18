#!/bin/bash

# Скрипт для проверки здоровья SonarQube

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

SONAR_URL="${SONAR_HOST_URL:-http://localhost:9000}"

echo "🏥 Проверка здоровья SonarQube..."
echo "URL: $SONAR_URL"
echo ""

# Функция для проверки
check_status() {
    local name=$1
    local command=$2
    
    if eval "$command" > /dev/null 2>&1; then
        echo -e "${GREEN}✅${NC} $name"
        return 0
    else
        echo -e "${RED}❌${NC} $name"
        return 1
    fi
}

# Счетчик ошибок
ERRORS=0

# 1. Проверка Docker контейнеров
echo "📦 Docker контейнеры:"
if docker-compose ps | grep -q "Up"; then
    check_status "SonarQube контейнер запущен" "docker-compose ps | grep sonarqube | grep -q Up" || ((ERRORS++))
    check_status "PostgreSQL контейнер запущен" "docker-compose ps | grep db | grep -q Up" || ((ERRORS++))
else
    echo -e "${RED}❌${NC} Контейнеры не запущены"
    ((ERRORS+=2))
fi
echo ""

# 2. Проверка портов
echo "🔌 Порты:"
check_status "Порт 9000 открыт" "nc -z localhost 9000" || ((ERRORS++))
echo ""

# 3. Проверка доступности SonarQube
echo "🌐 Web доступность:"
check_status "SonarQube отвечает" "curl -s -o /dev/null -w '%{http_code}' $SONAR_URL | grep -q 200" || ((ERRORS++))
echo ""

# 4. Проверка API
echo "🔧 API проверки:"
if curl -s "$SONAR_URL/api/system/status" > /dev/null 2>&1; then
    STATUS=$(curl -s "$SONAR_URL/api/system/status" | grep -o '"status":"[^"]*"' | cut -d'"' -f4)
    if [ "$STATUS" = "UP" ]; then
        echo -e "${GREEN}✅${NC} System status: UP"
    else
        echo -e "${YELLOW}⚠️${NC} System status: $STATUS"
        ((ERRORS++))
    fi
    
    # Версия
    VERSION=$(curl -s "$SONAR_URL/api/system/status" | grep -o '"version":"[^"]*"' | cut -d'"' -f4)
    echo -e "${GREEN}ℹ️${NC}  Version: $VERSION"
else
    echo -e "${RED}❌${NC} API недоступен"
    ((ERRORS++))
fi
echo ""

# 5. Проверка базы данных
echo "💾 База данных:"
if docker-compose exec -T db psql -U sonar -d sonar -c "SELECT 1;" > /dev/null 2>&1; then
    echo -e "${GREEN}✅${NC} PostgreSQL доступна"
    
    # Размер БД
    DB_SIZE=$(docker-compose exec -T db psql -U sonar -d sonar -t -c "SELECT pg_size_pretty(pg_database_size('sonar'));" 2>/dev/null | xargs)
    echo -e "${GREEN}ℹ️${NC}  Размер БД: $DB_SIZE"
else
    echo -e "${RED}❌${NC} PostgreSQL недоступна"
    ((ERRORS++))
fi
echo ""

# 6. Проверка ресурсов
echo "💻 Ресурсы:"
if command -v docker &> /dev/null; then
    # CPU
    CPU=$(docker stats --no-stream --format "{{.CPUPerc}}" sonarqube 2>/dev/null | head -1)
    echo -e "${GREEN}ℹ️${NC}  CPU: $CPU"
    
    # Memory
    MEM=$(docker stats --no-stream --format "{{.MemUsage}}" sonarqube 2>/dev/null | head -1)
    echo -e "${GREEN}ℹ️${NC}  Memory: $MEM"
fi
echo ""

# 7. Проверка дискового пространства
echo "💿 Дисковое пространство:"
DISK=$(df -h . | awk 'NR==2 {print $5}' | sed 's/%//')
if [ "$DISK" -lt 90 ]; then
    echo -e "${GREEN}✅${NC} Свободное место: $(df -h . | awk 'NR==2 {print $4}')"
else
    echo -e "${YELLOW}⚠️${NC} Мало свободного места: $DISK% используется"
    ((ERRORS++))
fi
echo ""

# 8. Проверка логов на ошибки
echo "📋 Проверка логов:"
if docker-compose logs --tail=50 sonarqube 2>/dev/null | grep -qi "error"; then
    echo -e "${YELLOW}⚠️${NC} Найдены ошибки в логах"
    echo -e "${YELLOW}   Запустите: docker-compose logs sonarqube${NC}"
    ((ERRORS++))
else
    echo -e "${GREEN}✅${NC} Критических ошибок не найдено"
fi
echo ""

# Итоговый результат
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [ $ERRORS -eq 0 ]; then
    echo -e "${GREEN}✅ Все проверки пройдены!${NC}"
    echo ""
    echo "🌐 SonarQube доступен: $SONAR_URL"
    echo "👤 Логин: admin"
    echo "🔑 Пароль: admin (смените при первом входе)"
    exit 0
else
    echo -e "${RED}❌ Обнаружено проблем: $ERRORS${NC}"
    echo ""
    echo "Для диагностики:"
    echo "  docker-compose logs sonarqube"
    echo "  docker-compose logs db"
    echo "  docker-compose ps"
    exit 1
fi

