#!/bin/bash
# Installe les dependances, recupere les secrets et configure systemd + Nginx
set -e
cd /opt/helpdesk

# 1. Paquets systeme (deja presents si le User Data les a installes)
dnf install -y python3 python3-pip nginx

# 2. Environnement virtuel Python et dependances
python3 -m venv venv
./venv/bin/pip install --upgrade pip -q
./venv/bin/pip install -r requirements.txt -q

# 3. Secrets lus dans SSM Parameter Store (jamais dans le depot Git)
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 60")
REGION=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/placement/region)
mkdir -p /etc/helpdesk
DB_URL=$(aws ssm get-parameter --region "$REGION" --name /helpdesk/DATABASE_URL --with-decryption --query Parameter.Value --output text)
SECRET=$(aws ssm get-parameter --region "$REGION" --name /helpdesk/SECRET_KEY --with-decryption --query Parameter.Value --output text)
printf 'DATABASE_URL=%s\nSECRET_KEY=%s\n' "$DB_URL" "$SECRET" > /etc/helpdesk/helpdesk.env
chmod 600 /etc/helpdesk/helpdesk.env

# 4. Service systemd et configuration Nginx
cp deploy/helpdesk.service /etc/systemd/system/helpdesk.service
cp deploy/nginx-helpdesk.conf /etc/nginx/conf.d/helpdesk.conf
chown -R ec2-user:ec2-user /opt/helpdesk
nginx -t

# 5. Creation des tables si elles n'existent pas encore (sans effet sinon)
set -a; . /etc/helpdesk/helpdesk.env; set +a
sudo -E -u ec2-user ./venv/bin/python init_db.py
