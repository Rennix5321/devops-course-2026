# Мониторинг VM

Создайте файл .env с уникальным GRAFANA_ADMIN_PASSWORD и ограничьте к нему доступ.
В каталоге monitoring выполните docker compose config -q и docker compose up -d.
Интерфейсы слушают loopback VM. Для просмотра откройте локальные SSH-пробросы на 9090
и 3000. В Grafana импортируйте dashboard.json с источником prometheus-lab.
После работы выполните docker compose down. Именованные тома сохранятся.
