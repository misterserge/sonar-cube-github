# 🤝 Contributing

Спасибо за интерес к улучшению этого проекта!

## Как внести вклад

### 1. Fork и Clone
```bash
# Fork через GitHub UI, затем:
git clone https://github.com/YOUR_USERNAME/sonar_cube_github_action.git
cd sonar_cube_github_action
```

### 2. Создайте ветку
```bash
git checkout -b feature/your-feature-name
# или
git checkout -b fix/your-bugfix-name
```

### 3. Внесите изменения
- Следуйте существующему стилю кода
- Добавьте комментарии где необходимо
- Обновите документацию если нужно

### 4. Тестирование
```bash
# Проверьте что все работает
docker-compose up -d
docker-compose logs -f

# Запустите тесты
make test
```

### 5. Commit
```bash
git add .
git commit -m "feat: добавлена новая функция"
# или
git commit -m "fix: исправлена ошибка в workflow"
```

Используйте [Conventional Commits](https://www.conventionalcommits.org/):
- `feat:` - новая функция
- `fix:` - исправление бага
- `docs:` - изменения в документации
- `style:` - форматирование, отступы
- `refactor:` - рефакторинг кода
- `test:` - добавление тестов
- `chore:` - обновление зависимостей, настройки

### 6. Push и Pull Request
```bash
git push origin feature/your-feature-name
```

Затем создайте Pull Request через GitHub UI.

## Что можно улучшить

### Документация
- [ ] Добавить примеры для других языков (Java, C#, Go)
- [ ] Добавить видео-туториалы
- [ ] Перевести на другие языки
- [ ] Добавить диаграммы и схемы

### Код
- [ ] Добавить больше примеров кода с проблемами
- [ ] Создать тесты для примеров
- [ ] Добавить E2E тесты для workflow
- [ ] Оптимизировать Docker образы

### CI/CD
- [ ] Добавить примеры для GitLab CI
- [ ] Добавить примеры для Jenkins
- [ ] Добавить примеры для CircleCI
- [ ] Создать Terraform модули для облаков

### Инфраструктура
- [ ] Добавить Kubernetes манифесты
- [ ] Добавить Helm charts
- [ ] Добавить Ansible playbooks
- [ ] Создать мониторинг стэк (Prometheus + Grafana)

### Безопасность
- [ ] Добавить сканирование контейнеров
- [ ] Настроить SAST/DAST
- [ ] Добавить примеры secrets management
- [ ] Улучшить hardening инструкции

## Стиль кода

### Shell скрипты
```bash
#!/bin/bash
set -e  # остановка при ошибке

# Используйте описательные имена
BACKUP_DIR="backups"

# Добавляйте комментарии
# Создать директорию для бэкапов
mkdir -p "$BACKUP_DIR"

# Используйте echo для логирования
echo "✅ Готово"
```

### YAML (workflows)
```yaml
# Используйте отступы в 2 пробела
name: Example Workflow

on:
  push:
    branches:
      - main

# Добавляйте комментарии для сложных частей
jobs:
  example:
    runs-on: ubuntu-latest
    steps:
      - name: Описательное имя шага
        uses: actions/checkout@v4
```

### Markdown (документация)
- Используйте заголовки правильной вложенности
- Добавляйте emoji для визуальной навигации
- Форматируйте код в блоках с указанием языка
- Добавляйте ссылки на дополнительные ресурсы

## Процесс Review

Ваш Pull Request будет проверен на:

1. **Качество кода**
   - Читаемость
   - Соответствие стилю
   - Отсутствие дублирования

2. **Функциональность**
   - Работает ли изменение
   - Нет ли регрессий
   - Покрыто ли тестами

3. **Документация**
   - Обновлена ли документация
   - Добавлены ли примеры
   - Понятны ли изменения

4. **Безопасность**
   - Нет ли уязвимостей
   - Не утекают ли секреты
   - Безопасны ли зависимости

## Вопросы?

Если у вас есть вопросы:
- Создайте [Issue](https://github.com/your-username/sonar_cube_github_action/issues)
- Напишите в [Discussions](https://github.com/your-username/sonar_cube_github_action/discussions)
- Свяжитесь с мейнтейнерами

## Код поведения

Мы придерживаемся [Contributor Covenant](https://www.contributor-covenant.org/):
- Будьте уважительны
- Будьте конструктивны
- Помогайте другим
- Делитесь знаниями

Спасибо за вклад! 🎉

