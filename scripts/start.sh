#!/bin/bash
# Demarre Gunicorn (via systemd) puis Nginx
systemctl daemon-reload
systemctl enable helpdesk nginx
systemctl restart helpdesk
systemctl restart nginx
