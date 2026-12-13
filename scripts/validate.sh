#!/bin/bash
# Le deploiement n'est valide que si /health repond HTTP 200 via Nginx
for i in {1..10}; do
  curl -fsS http://127.0.0.1/health && exit 0
  sleep 3
done
exit 1
