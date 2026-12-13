#!/bin/bash
# User Data du Launch Template LT-HELPDESK (aucun secret ici)
dnf update -y
dnf install -y ruby wget python3 python3-pip nginx

# Agent CodeDeploy depuis le bucket AWS de la region de l'instance
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 60")
REGION=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/placement/region)
cd /tmp
wget https://aws-codedeploy-$REGION.s3.$REGION.amazonaws.com/latest/install
chmod +x ./install
./install auto
systemctl enable --now codedeploy-agent
systemctl status codedeploy-agent --no-pager
# L'application elle-meme est installee par CodeDeploy (appspec.yml)
