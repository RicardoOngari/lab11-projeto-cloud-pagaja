# LAB11 – Projeto Cloud (DevOps) · One-page na AWS com CI/CD

**Dupla:** Ricardo Ongari · Isabella Macedo  **Turma:** A  **Case:** 4 – PagaJá (Fintech / Meios de Pagamento)

One-page publicada em uma **Amazon EC2**, com código no **GitHub**, pipeline **CI/CD no GitHub Actions** e implantação em container **Docker**.

## Arquitetura

```
 git push (main)
      │
      ▼
 GitHub Actions ──► CI: htmlhint → docker build → container de teste → smoke test
      │
      ▼
 CI: docker save → artefato image.tar.gz
      │
      ▼
 CD: scp para a EC2 ──► docker load → docker run (porta 80, restart automático)
      │
      ▼
 Verificação pós-deploy: GET http://<IP-EC2>/health
```

| Arquivo | Função |
|---|---|
| `site/index.html` | One-page do case |
| `Dockerfile` | Imagem Nginx Alpine + healthcheck (Fase 4) |
| `nginx.conf` | Servidor web + endpoint `/health` |
| `scripts/docker-entrypoint.sh` | Coloca o nome da EC2 (`web-srv-01`) no `INSTANCE_LABEL` do rodapé |
| `scripts/ec2-user-data.sh` | Fase 1: instala Docker na EC2 e publica a página |
| `.github/workflows/ci-cd.yml` | Pipeline CI/CD (Fase 3) |

---

## Passo a passo

### Fase 1 · EC2
1. Console AWS → EC2 → **Launch instance**
   - Nome: `web-srv-01` · AMI: **Amazon Linux 2023** · Tipo: **t2.micro / t3.micro**
   - Key pair: **vockey** (o `labsuser.pem` fica em AWS Details no Learner Lab)
   - Security group: liberar **SSH (22)** e **HTTP (80)** de `0.0.0.0/0`
   - Advanced details → **User data**: cole o conteúdo de `scripts/ec2-user-data.sh`
2. Copie o **IP público** da instância.

📸 **Evidência:** navegador em `http://<IP>` mostrando a página e o rodapé "Servido por web-srv-01".

### Fase 2 · GitHub
```bash
git init && git add . && git commit -m "LAB11: one-page + Docker + CI/CD"
git branch -M main
git remote add origin https://github.com/<usuario>/lab11-projeto-cloud.git
git push -u origin main
```
📸 **Evidência:** página do repositório (arquivos, commits) + link no relatório.

### Fase 3 · GitHub Actions
No repositório: **Settings → Secrets and variables → Actions → New repository secret**

| Secret | Valor |
|---|---|
| `EC2_HOST` | IP público da EC2 |
| `EC2_SSH_KEY` | conteúdo inteiro do `labsuser.pem` (Learner Lab → AWS Details → Download PEM) |

Depois: aba **Actions → CI/CD → Run workflow** (ou faça um push).
Para mostrar o CD no vídeo, altere um texto no `site/index.html`, dê push e mostre a página atualizada.

📸 **Evidências:** grafo do pipeline (`ci → deploy`) com tudo verde + lista do histórico de execuções.

### Fase 4 · Docker (IaaS)
📸 **Evidências:** o `Dockerfile` + o passo "Build da imagem Docker" e o "docker load" no log do Actions + `docker ps` na EC2 mostrando o container `onepage` (healthy).

Teste local (opcional):
```bash
docker build -t lab11-onepage .
docker run -p 8080:80 -e INSTANCE_LABEL=local lab11-onepage
# http://localhost:8080
```

---

## Relação com os pilares de arquitetura (AWS Well-Architected)
- **Excelência operacional:** deploy 100% automatizado, rastreável por commit (imagem com tag = SHA do commit).
- **Confiabilidade:** CI bloqueia deploy quebrado; `--restart unless-stopped` + `HEALTHCHECK`; verificação pós-deploy.
- **Segurança:** credenciais só em GitHub Secrets; cabeçalhos de segurança no Nginx; IMDSv2 para ler metadados.
- **Eficiência de performance:** imagem Alpine leve, gzip ativado.
- **Otimização de custos:** instância do free tier; a mesma imagem escala horizontalmente (ALB + Auto Scaling Group) só quando o acesso aumenta.
- **Escalabilidade (cenário Black Friday):** com um `INSTANCE_LABEL` diferente em cada instância, atrás de um balanceador cada recarga mostra qual EC2 respondeu.

## Roteiro do vídeo (≈5 min)
1. **Identificação** – dupla, RA, case PagaJá (Fintech).
2. **Arquitetura** – diagrama acima: GitHub → Actions (build/teste da imagem) → EC2.
3. **Demonstração CI/CD** – editar o HTML → push → pipeline rodando → página atualizada no IP da EC2 com o rodapé "web-srv-01".
