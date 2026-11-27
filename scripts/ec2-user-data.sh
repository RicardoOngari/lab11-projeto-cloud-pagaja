#!/bin/bash
# ---------------------------------------------------------------
# User data da EC2 (Amazon Linux 2023) - Fase 1
# Instala Docker e Git, baixa o repositório e publica a one-page
# na porta 80. Depois disso, o pipeline (Fase 3) faz os deploys.
# ---------------------------------------------------------------
REPO=https://github.com/RicardoOngari/lab11-projeto-cloud-pagaja.git

dnf update -y
dnf install -y docker git
systemctl enable --now docker
usermod -aG docker ec2-user

cd /home/ec2-user
for i in $(seq 1 60); do git clone "$REPO" app && break; sleep 30; done
cd app
docker build -t lab11-onepage:fase1 .
docker run -d --name onepage --restart unless-stopped \
  -p 80:80 -e INSTANCE_LABEL=web-srv-01 lab11-onepage:fase1
