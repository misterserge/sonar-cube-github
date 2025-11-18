# Кастомный Dockerfile для SonarQube (если нужны дополнительные настройки)
FROM sonarqube:lts-community

# Установка дополнительных плагинов (опционально)
# RUN wget -P /opt/sonarqube/extensions/plugins/ https://github.com/...

# Настройка прав
USER root
RUN chown -R sonarqube:sonarqube /opt/sonarqube
USER sonarqube

EXPOSE 9000

