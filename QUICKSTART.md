# 🚀 Быстрый старт

## Развертывание на VPS за 5 минут

### 1. Подключение к VPS
```bash
ssh root@your-vps-ip
```

### 2. Клонирование репозитория
```bash
git clone https://github.com/your-username/sonar_cube_github_action.git
cd sonar_cube_github_action
```

### 3. Запуск
```bash
./deploy.sh
```

Готово! SonarQube доступен на `http://your-vps-ip:9000`

---

## Настройка GitHub Actions за 3 шага

### 1. Войдите в SonarQube
- URL: `http://your-vps-ip:9000`
- Login: `admin`
- Password: `admin` (смените при первом входе)

### 2. Создайте токен
1. User > My Account > Security
2. Generate Token
3. Name: `github-actions`
4. Type: Global Analysis Token
5. Скопируйте токен

### 3. Добавьте секреты в GitHub
Settings > Secrets and variables > Actions > New repository secret

**SONAR_TOKEN**: `ваш_токен_из_шага_2`

**SONAR_HOST_URL**: `http://your-vps-ip:9000`

---

## Проверка работы

1. Сделайте коммит и push в ветку `main`
2. Перейдите в Actions в GitHub
3. Дождитесь завершения workflow
4. Откройте SonarQube и посмотрите результаты анализа

---

## Production настройки (опционально)

### С доменом и SSL
```bash
# 1. Настройте DNS: sonar.yourdomain.com -> your-vps-ip

# 2. Запустите с Nginx и Let's Encrypt
cp docker-compose.prod.yml docker-compose.yml

# 3. Получите SSL сертификат
sudo apt install certbot
sudo certbot certonly --standalone -d sonar.yourdomain.com

# 4. Скопируйте сертификаты
mkdir ssl
sudo cp /etc/letsencrypt/live/sonar.yourdomain.com/fullchain.pem ssl/cert.pem
sudo cp /etc/letsencrypt/live/sonar.yourdomain.com/privkey.pem ssl/key.pem

# 5. Запустите
docker-compose up -d
```

Теперь доступ: `https://sonar.yourdomain.com`

---

## Troubleshooting

### SonarQube не запускается
```bash
# Проверить логи
docker-compose logs -f sonarqube

# Проверить системные лимиты
sysctl vm.max_map_count  # должно быть >= 262144
```

### GitHub Action падает с ошибкой 401
- Проверьте, что токен правильный
- Убедитесь, что SonarQube доступен из интернета
- Проверьте firewall: `sudo ufw allow 9000`

### Quality Gate не работает
- Убедитесь, что в SonarQube создан проект
- Проверьте, что Quality Gate назначен проекту

