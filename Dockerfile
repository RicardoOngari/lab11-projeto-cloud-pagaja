# ---------------------------------------------------------------
# LAB11 - Projeto Cloud (DevOps) - Fase 4: IaaS com Docker
# Imagem leve com Nginx servindo a one-page do case.
# ---------------------------------------------------------------
FROM nginx:1.27-alpine

LABEL org.opencontainers.image.title="lab11-onepage" \
      org.opencontainers.image.description="One-page do case publicada na AWS EC2 via CI/CD" \
      org.opencontainers.image.authors="Ricardo Ongari e Isabella Macedo"

# Rótulo exibido no rodapé da página (sobrescrito no deploy com o ID/nome da EC2)
ENV INSTANCE_LABEL="web-srv-01"

# Config do Nginx e script que injeta o INSTANCE_LABEL na inicialização
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY scripts/docker-entrypoint.sh /docker-entrypoint.d/40-instance-label.sh
RUN chmod +x /docker-entrypoint.d/40-instance-label.sh

# Conteúdo do site
COPY site/ /usr/share/nginx/html/

EXPOSE 80

# Docker verifica sozinho se o container está saudável (alta disponibilidade)
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1/health || exit 1
