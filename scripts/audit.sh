#!/usr/bin/env bash
set -uo pipefail
fail=0
check() {
  if [[ "$2" == "$3" ]]; then printf '[OK] %s
' "$1"
  else printf '[FAIL] %s (expected %s, got %s)
' "$1" "$2" "$3"; fail=1
  fi
}
ssh_config=$(sudo sshd -T)
field() { awk -v key="$1" '$1 == key {print $2}' <<<"$ssh_config"; }
check 'Root login' no "$(field permitrootlogin)"
check 'Password authentication' no "$(field passwordauthentication)"
check 'SSH port' 2222 "$(field port)"
check 'MaxAuthTries' 3 "$(field maxauthtries)"
ufw=$(LC_ALL=C sudo ufw status verbose)
check 'UFW active' active "$(awk '/^Status:/{print $2}' <<<"$ufw")"
check 'Default incoming policy' deny "$(awk '/^Default:/{print $2}' <<<"$ufw")"
awk -F: '$3>=1000 && $3<65534 {print $1, $3}' /etc/passwd
check 'Nginx service' active "$(systemctl is-active nginx)"
sudo nginx -t >/dev/null 2>&1; check 'Nginx configuration' 0 "$?"
openssl x509 -in /etc/ssl/certs/devops.crt -checkend "${MIN_CERT_SECONDS:-2592000}" -noout >/dev/null
check 'TLS certificate validity' 0 "$?"
check 'No world-writable web files' '' "$(find /var/www/devops-site -type f -perm -o+w)"
check 'TLS key mode' 600 "$(sudo stat -c %a /etc/ssl/private/devops.key)"
exit "$fail"
