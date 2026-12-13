#!/bin/bash
# Arrete le service HelpDesk s'il existe deja (premier deploiement : rien a arreter)
systemctl stop helpdesk || true
