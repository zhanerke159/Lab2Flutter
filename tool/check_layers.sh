#!/usr/bin/env bash
# R10: package:http можно импортировать только в lib/core/api/ и в *_repository.dart.
# Скрипт молчит, если всё в порядке, и печатает нарушителей (код выхода 1).
violations=$(grep -rl "package:http" lib/ \
  | grep -vE '^lib/core/api/|_repository\.dart$' || true)

if [ -n "$violations" ]; then
  echo "$violations"
  exit 1
fi
