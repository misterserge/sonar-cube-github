# 📖 Примеры использования

## Локальный анализ без Docker

### JavaScript/Node.js
```bash
# Установка SonarScanner
npm install -g sonarqube-scanner

# Запуск анализа
sonar-scanner \
  -Dsonar.projectKey=my-project \
  -Dsonar.sources=. \
  -Dsonar.host.url=http://localhost:9000 \
  -Dsonar.token=your-token-here

# Или через npm скрипт
npm run sonar
```

### Python
```bash
# Установка SonarScanner
wget https://binaries.sonarsource.com/Distribution/sonar-scanner-cli/sonar-scanner-cli-5.0.1.3006-linux.zip
unzip sonar-scanner-cli-5.0.1.3006-linux.zip
export PATH=$PATH:$(pwd)/sonar-scanner-5.0.1.3006-linux/bin

# Запуск с coverage
pytest --cov=. --cov-report=xml
sonar-scanner \
  -Dsonar.projectKey=my-python-project \
  -Dsonar.sources=. \
  -Dsonar.python.coverage.reportPaths=coverage.xml \
  -Dsonar.host.url=http://localhost:9000 \
  -Dsonar.token=your-token-here
```

---

## Docker команды

### Базовое развертывание
```bash
# Запуск
docker-compose up -d

# Остановка
docker-compose down

# Перезапуск
docker-compose restart

# Логи
docker-compose logs -f sonarqube

# Статус
docker-compose ps
```

### Production с Nginx
```bash
# Создать .env файл
cp env.template .env
nano .env  # Изменить пароли

# Запуск с production конфигурацией
docker-compose -f docker-compose.prod.yml up -d

# Проверка
curl -I https://sonar.yourdomain.com
```

### Обслуживание
```bash
# Бэкап данных
docker-compose exec db pg_dump -U sonar sonar > backup.sql

# Восстановление
docker-compose exec -T db psql -U sonar sonar < backup.sql

# Очистка старых данных
docker-compose down -v  # ВНИМАНИЕ: удалит все данные!

# Обновление образов
docker-compose pull
docker-compose up -d
```

---

## GitHub Actions примеры

### Простой workflow
```yaml
name: SonarQube
on: [push]
jobs:
  sonar:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: sonarsource/sonarqube-scan-action@master
        env:
          SONAR_TOKEN: ${{ secrets.SONAR_TOKEN }}
          SONAR_HOST_URL: ${{ secrets.SONAR_HOST_URL }}
```

### С условиями и матрицей
```yaml
name: Multi-Version Test
on: [push]
jobs:
  test:
    strategy:
      matrix:
        node: [16, 18, 20]
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: ${{ matrix.node }}
      - run: npm test
      
  sonar:
    needs: test
    if: github.ref == 'refs/heads/main'
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: sonarsource/sonarqube-scan-action@master
        env:
          SONAR_TOKEN: ${{ secrets.SONAR_TOKEN }}
          SONAR_HOST_URL: ${{ secrets.SONAR_HOST_URL }}
```

---

## Настройка Quality Gates

### Через UI
1. Quality Gates > Create
2. Добавить условия:
   - Coverage: > 80%
   - Duplicated Lines: < 3%
   - Maintainability Rating: A
   - Reliability Rating: A
   - Security Rating: A
3. Set as Default или назначить проекту

### Через API
```bash
# Создать Quality Gate
curl -u admin:admin -X POST \
  "http://localhost:9000/api/qualitygates/create?name=MyGate"

# Добавить условие
curl -u admin:admin -X POST \
  "http://localhost:9000/api/qualitygates/create_condition" \
  -d "gateId=1" \
  -d "metric=coverage" \
  -d "op=LT" \
  -d "error=80"
```

---

## Интеграция с различными языками

### Java/Maven
```xml
<!-- pom.xml -->
<properties>
    <sonar.host.url>http://localhost:9000</sonar.host.url>
</properties>
```
```bash
mvn clean verify sonar:sonar \
  -Dsonar.token=your-token
```

### TypeScript
```json
// sonar-project.properties или через args
{
  "sonar.typescript.lcov.reportPaths": "coverage/lcov.info",
  "sonar.sources": "src",
  "sonar.tests": "src",
  "sonar.test.inclusions": "**/*.spec.ts,**/*.test.ts"
}
```

### Go
```bash
go test -coverprofile=coverage.out ./...
sonar-scanner \
  -Dsonar.projectKey=my-go-project \
  -Dsonar.sources=. \
  -Dsonar.go.coverage.reportPaths=coverage.out
```

### PHP
```bash
phpunit --coverage-clover coverage.xml
sonar-scanner \
  -Dsonar.projectKey=my-php-project \
  -Dsonar.sources=src \
  -Dsonar.php.coverage.reportPaths=coverage.xml
```

---

## Мониторинг и алерты

### Webhook для Slack
1. SonarQube > Administration > Webhooks
2. Create:
   - Name: Slack
   - URL: https://hooks.slack.com/services/YOUR/WEBHOOK/URL
   - Secret: (optional)

### Email уведомления
1. Administration > Configuration > Email
2. Настроить SMTP
3. User > Notifications > Включить нужные события

---

## Отладка проблем

### SonarQube не запускается
```bash
# Проверка логов
docker logs sonarqube

# Проверка Elasticsearch требований
sysctl vm.max_map_count

# Проверка портов
netstat -tulpn | grep 9000
```

### Анализ падает
```bash
# Увеличить память для анализа
export SONAR_SCANNER_OPTS="-Xmx2048m"

# Детальные логи
sonar-scanner -X

# Проверить размер проекта
du -sh .
```

### Quality Gate не работает
```bash
# Проверить статус через API
curl -u token: \
  "http://localhost:9000/api/qualitygates/project_status?projectKey=my-project"

# Проверить вебхуки
curl -u admin:admin \
  "http://localhost:9000/api/webhooks/deliveries?componentKey=my-project"
```

