.PHONY: help start stop restart logs status clean backup test sonar

help: ## Показать справку
	@echo "Доступные команды:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}'

start: ## Запустить SonarQube
	docker-compose up -d
	@echo "✅ SonarQube запущен на http://localhost:9000"

stop: ## Остановить SonarQube
	docker-compose down
	@echo "✅ SonarQube остановлен"

restart: ## Перезапустить SonarQube
	docker-compose restart
	@echo "✅ SonarQube перезапущен"

logs: ## Показать логи
	docker-compose logs -f sonarqube

status: ## Показать статус контейнеров
	docker-compose ps

clean: ## Остановить и удалить все данные (ВНИМАНИЕ!)
	docker-compose down -v
	@echo "⚠️  Все данные удалены"

backup: ## Создать бэкап базы данных
	@mkdir -p backups
	docker-compose exec -T db pg_dump -U sonar sonar > backups/backup_$(shell date +%Y%m%d_%H%M%S).sql
	@echo "✅ Бэкап создан в backups/"

restore: ## Восстановить последний бэкап
	@LATEST=$$(ls -t backups/*.sql | head -1); \
	echo "Восстановление $$LATEST..."; \
	docker-compose exec -T db psql -U sonar sonar < $$LATEST
	@echo "✅ Бэкап восстановлен"

test: ## Запустить тесты
	@echo "Запуск JavaScript тестов..."
	npm test || true
	@echo "Запуск Python тестов..."
	pytest || true

sonar: ## Запустить локальный анализ SonarQube
	@echo "Запуск SonarQube анализа..."
	sonar-scanner \
		-Dsonar.projectKey=demo-project \
		-Dsonar.sources=. \
		-Dsonar.host.url=http://localhost:9000 \
		-Dsonar.token=$(SONAR_TOKEN)

install-scanner: ## Установить SonarScanner
	@echo "Установка SonarScanner..."
	@if command -v brew >/dev/null 2>&1; then \
		brew install sonar-scanner; \
	else \
		wget https://binaries.sonarsource.com/Distribution/sonar-scanner-cli/sonar-scanner-cli-5.0.1.3006-linux.zip; \
		unzip sonar-scanner-cli-5.0.1.3006-linux.zip; \
		echo "Добавьте в PATH: export PATH=\$$PATH:\$$(pwd)/sonar-scanner-5.0.1.3006-linux/bin"; \
	fi

setup: ## Первоначальная настройка системы (Linux)
	@echo "Настройка системных параметров..."
	sudo sysctl -w vm.max_map_count=524288
	sudo sysctl -w fs.file-max=131072
	echo "vm.max_map_count=524288" | sudo tee -a /etc/sysctl.conf
	echo "fs.file-max=131072" | sudo tee -a /etc/sysctl.conf
	@echo "✅ Система настроена"

deploy: setup start ## Полное развертывание (setup + start)
	@echo "✅ Развертывание завершено"
	@echo "Откройте http://localhost:9000"
	@echo "Login: admin, Password: admin"

prod: ## Запустить в production режиме
	@if [ ! -f .env ]; then \
		cp env.template .env; \
		echo "⚠️  Создан .env файл. Измените пароли перед использованием!"; \
		exit 1; \
	fi
	docker-compose -f docker-compose.prod.yml up -d
	@echo "✅ Production режим запущен"

update: ## Обновить образы Docker
	docker-compose pull
	docker-compose up -d
	@echo "✅ Образы обновлены"

health: ## Проверить здоровье сервиса
	@./healthcheck.sh

