# 🏗 Архитектура проекта

## Структура файлов

```
sonar_cube_github_action/
├── .github/
│   └── workflows/
│       ├── ci.yml              # Базовый workflow для SonarQube
│       └── advanced-ci.yml     # Продвинутый workflow с coverage
│
├── docker-compose.yml          # Базовая конфигурация (dev)
├── docker-compose.prod.yml     # Production конфигурация с Nginx
├── Dockerfile                  # Кастомный образ SonarQube
├── nginx.conf                  # Конфигурация Nginx reverse proxy
│
├── sonar-project.properties    # Настройки проекта SonarQube
├── package.json                # Зависимости Node.js
├── requirements.txt            # Зависимости Python
├── jest.config.js              # Конфигурация Jest
├── pytest.ini                  # Конфигурация Pytest
│
├── example-code.js             # Пример кода JS с проблемами
├── example-code.test.js        # Тесты для JS
├── example-code.py             # Пример кода Python с проблемами
├── test_example_code.py        # Тесты для Python
│
├── deploy.sh                   # Скрипт развертывания
├── Makefile                    # Утилиты для управления
├── env.template                # Шаблон переменных окружения
│
├── README.md                   # Основная документация
├── QUICKSTART.md               # Быстрый старт
├── USAGE.md                    # Примеры использования
├── ARCHITECTURE.md             # Текущий файл
│
├── .gitignore                  # Игнорируемые файлы Git
└── .dockerignore               # Игнорируемые файлы Docker
```

---

## Компоненты системы

### 1. SonarQube Server
**Образ**: `sonarqube:lts-community`
**Порты**: 9000
**Зависимости**: PostgreSQL

Основной компонент для анализа кода. Предоставляет:
- Web интерфейс для просмотра результатов
- REST API для интеграций
- Quality Gates для контроля качества
- Дашборды и метрики

### 2. PostgreSQL Database
**Образ**: `postgres:15-alpine`
**Порты**: 5432 (внутренний)
**Volumes**: `postgresql_data`

Хранит:
- Настройки проектов
- Историю анализов
- Пользователей и права
- Quality Gates и метрики

### 3. Nginx (Production)
**Образ**: `nginx:alpine`
**Порты**: 80, 443

Функции:
- Reverse proxy для SonarQube
- SSL/TLS терминация
- Сжатие gzip
- Кэширование статики

---

## Workflow GitHub Actions

### Базовый (ci.yml)
```
┌─────────────┐
│   Checkout  │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│SonarQube    │
│   Scan      │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│Quality Gate │
│   Check     │
└─────────────┘
```

### Продвинутый (advanced-ci.yml)
```
┌─────────────┐
│   Checkout  │
└──────┬──────┘
       │
       ├──────────┬──────────┐
       ▼          ▼          ▼
┌──────────┐ ┌────────┐ ┌────────┐
│ Node.js  │ │Python  │ │ Other  │
│  Setup   │ │ Setup  │ │ Setup  │
└────┬─────┘ └───┬────┘ └───┬────┘
     │           │           │
     ▼           ▼           ▼
┌──────────┐ ┌────────┐ ┌────────┐
│  Tests + │ │Tests + │ │Tests + │
│ Coverage │ │Coverage│ │Coverage│
└────┬─────┘ └───┬────┘ └───┬────┘
     │           │           │
     └───────────┴───────────┘
                 │
                 ▼
         ┌──────────────┐
         │ SonarQube    │
         │    Scan      │
         └──────┬───────┘
                │
                ▼
         ┌──────────────┐
         │Quality Gate  │
         │   Check      │
         └──────┬───────┘
                │
                ▼
         ┌──────────────┐
         │ PR Comment   │
         └──────────────┘
```

---

## Потоки данных

### 1. Локальная разработка
```
Developer
    │
    ├─► Edit Code
    │
    ├─► Run Tests
    │       │
    │       └─► Generate Coverage
    │
    └─► Run sonar-scanner
            │
            └─► Upload to SonarQube Server
                    │
                    └─► View Results in UI
```

### 2. CI/CD Pipeline
```
Git Push
    │
    └─► Trigger GitHub Actions
            │
            ├─► Run Tests
            │       │
            │       └─► Generate Coverage
            │
            ├─► SonarQube Scan
            │       │
            │       └─► Upload Results
            │
            └─► Quality Gate Check
                    │
                    ├─► Pass ✅
                    │       └─► Merge Allowed
                    │
                    └─► Fail ❌
                            └─► Block Merge
```

### 3. Production Deployment
```
VPS Server
    │
    ├─► Docker Compose
    │       │
    │       ├─► PostgreSQL Container
    │       │       └─► Data Volume
    │       │
    │       ├─► SonarQube Container
    │       │       ├─► Data Volume
    │       │       ├─► Extensions Volume
    │       │       └─► Logs Volume
    │       │
    │       └─► Nginx Container (optional)
    │               └─► SSL Certificates
    │
    └─► Firewall
            └─► Allow Port 9000 (or 80/443 with Nginx)
```

---

## Безопасность

### Уровни защиты

1. **Network Level**
   - Firewall правила
   - Только необходимые порты открыты
   - VPN для админ доступа (опционально)

2. **Application Level**
   - Аутентификация пользователей
   - Токены для API
   - Разграничение прав доступа

3. **Transport Level**
   - SSL/TLS шифрование (production)
   - HSTS заголовки
   - Secure cookies

4. **Data Level**
   - Шифрование паролей БД
   - Регулярные бэкапы
   - Volume encryption (опционально)

### Рекомендации

✅ **DO:**
- Использовать сильные пароли
- Менять дефолтные учетные данные
- Регулярно обновлять образы
- Делать бэкапы
- Использовать SSL в production
- Ограничить доступ к админ панели

❌ **DON'T:**
- Оставлять дефолтные пароли
- Хранить токены в коде
- Открывать все порты
- Игнорировать обновления
- Использовать HTTP в production

---

## Масштабирование

### Вертикальное (Single Server)
```yaml
resources:
  sonarqube:
    memory: 4GB → 8GB → 16GB
    cpu: 2 → 4 → 8
```

### Горизонтальное (Multi-Node)
```
┌─────────────┐
│Load Balancer│
└──────┬──────┘
       │
   ────┼────
   │   │   │
   ▼   ▼   ▼
┌────┐┌────┐┌────┐
│SQ 1││SQ 2││SQ 3│  Application Nodes
└──┬─┘└──┬─┘└──┬─┘
   │     │     │
   └─────┼─────┘
         │
    ┌────▼────┐
    │PostgreSQL│    Database
    │ Cluster  │
    └──────────┘
```

### Рекомендации по ресурсам

**Малый проект** (< 100k lines):
- RAM: 2GB
- CPU: 2 cores
- Disk: 10GB

**Средний проект** (100k-500k lines):
- RAM: 4GB
- CPU: 4 cores
- Disk: 20GB

**Большой проект** (> 500k lines):
- RAM: 8GB+
- CPU: 8 cores+
- Disk: 50GB+

---

## Мониторинг

### Метрики для отслеживания

1. **System Metrics**
   - CPU usage
   - Memory usage
   - Disk I/O
   - Network traffic

2. **Application Metrics**
   - Response time
   - Analysis duration
   - Queue size
   - Error rate

3. **Business Metrics**
   - Number of projects
   - Lines of code analyzed
   - Issues found
   - Quality Gate pass rate

### Инструменты

- **Prometheus + Grafana**: Для метрик
- **ELK Stack**: Для логов
- **SonarQube Web API**: Для встроенных метрик
- **Docker stats**: Для контейнеров

---

## Резервное копирование

### Что бэкапить

1. **PostgreSQL Database** (критично)
   ```bash
   docker-compose exec db pg_dump -U sonar sonar > backup.sql
   ```

2. **SonarQube Data** (важно)
   - `/opt/sonarqube/data`
   - `/opt/sonarqube/extensions`

3. **Конфигурация** (полезно)
   - `docker-compose.yml`
   - `.env`
   - `sonar-project.properties`

### Стратегия бэкапов

- **Ежедневно**: Database dump
- **Еженедельно**: Полный бэкап volumes
- **Перед обновлением**: Полный snapshot

### Автоматизация

```bash
# Crontab
0 2 * * * /path/to/backup.sh
```

---

## Troubleshooting

### Частые проблемы

1. **OOM (Out of Memory)**
   - Увеличить heap size
   - Добавить swap
   - Увеличить RAM

2. **Elasticsearch failed**
   - Проверить `vm.max_map_count`
   - Проверить disk space
   - Проверить permissions

3. **Slow analysis**
   - Увеличить CPU
   - Оптимизировать exclusions
   - Включить incremental analysis

4. **Database connection failed**
   - Проверить credentials
   - Проверить сеть
   - Проверить health контейнера

### Логи

```bash
# SonarQube logs
docker-compose logs sonarqube

# Database logs
docker-compose logs db

# System logs
journalctl -u docker
```

