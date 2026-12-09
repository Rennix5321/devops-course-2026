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
exit "$fail"
