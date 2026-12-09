# Конфигурация учебного сервера

VirtualBox, 4096 МБ памяти, 4 виртуальных CPU, диск 25 ГиБ. Стенд выделен в копию devops-pr5-pr8.
Первый адаптер NAT обеспечивает исходящий доступ. Второй Host-only, адрес 192.168.56.103.
Управление через Host-only по SSH 2222 пользователем devops с ключом Ed25519.
Параметры SSH заданы в /etc/ssh/sshd_config.d/00-lab-hardening.conf.
Root и пароли отключены, MaxAuthTries 3. UFW запрещает входящие по умолчанию,
разрешает исходящие, ограничивает 2222 и разрешает 80/443.
Этапы настройки зафиксированы выводом проверок.

## 8. Веб-сервер

Пакет nginx, конфигурация /etc/nginx/sites-available/devops-site. Каталог /var/www/devops-site,
владелец devops, права каталогов 755, файлов 644. Сертификат /etc/ssl/certs/devops.crt,
SAN DNS:devops.local, срок 365 дней. Закрытый ключ /etc/ssl/private/devops.key, root, 600.
Снимок 04-nginx-https фиксирует конфигурацию HTTPS.
