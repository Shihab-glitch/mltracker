#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

DB=mltracker
CNF="$HOME/.mltracker.cnf"

if [[ ! -f "$CNF" ]]; then
  echo "Missing $CNF" >&2
  exit 1
fi

mariadb --defaults-extra-file="$CNF" -e \
  "DROP DATABASE IF EXISTS \`$DB\`; CREATE DATABASE \`$DB\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

for f in schema/*.sql; do
  echo "Loading $f"
  mariadb --defaults-extra-file="$CNF" "$DB" < "$f"
done

echo "Rebuild complete."
