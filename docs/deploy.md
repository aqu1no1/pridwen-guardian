# Deploy na VPS

O deploy é manual, pelo workflow `.github/workflows/deploy.yml`.

```text
botão → CI → imagens → smoke test → GHCR → VPS baixa → candidato → troca
visitante → Cloudflare → túnel (cloudflared) → 127.0.0.1:3100 → web (Nginx) → api
```

## Como funciona

1. O workflow valida a ref escolhida com a mesma CI dos PRs.
2. Gera as imagens `api` e `web` com o SHA do commit na tag, testa e envia para o GHCR.
3. Envia por SSH só um acesso temporário ao registro e `scripts/deploy-podman.sh`. A VPS baixa as imagens e confere os digests.
4. O script sobe um pod candidato, sem porta exposta, e espera o Nginx alcançar a API.
5. Só então troca o pod ativo, com alguns segundos de queda. Se o novo falhar, o anterior volta.

O PostgreSQL e o modelo ainda não fazem parte do deploy, porque a API não os usa. Eles entram com as issues 09 e 10 do [Roadmap](roadmap.md), junto com migrações e backup.

## Preparar a VPS (uma vez)

Exemplo para Debian/Ubuntu:

```bash
sudo apt install podman uidmap
sudo adduser --disabled-password --gecos "" deploy
sudo loginctl enable-linger deploy
sudo -u deploy XDG_RUNTIME_DIR=/run/user/$(id -u deploy) systemctl --user enable podman-restart.service
```

O usuário `deploy` não precisa de `sudo`. O último comando faz os containers voltarem depois de um reboot.

Crie uma chave só para o deploy e coloque a parte pública em `/home/deploy/.ssh/authorized_keys`:

```bash
ssh-keygen -t ed25519 -N "" -C pridwen-deploy -f ~/.ssh/pridwen_deploy
```

Instale o `cloudflared` pelo [repositório oficial](https://pkg.cloudflare.com/) e crie um túnel no painel da Cloudflare. O token do túnel funciona como senha: não o coloque no repositório nem em issues.

## Configurar o GitHub (uma vez)

Em *Settings → Environments*, crie `production` e limite os deploys à branch `main`.

| Nome | Tipo | Obrigatório | Valor |
| --- | --- | --- | --- |
| `DEPLOY_HOST` | secret | sim | IP ou domínio da VPS |
| `DEPLOY_USER` | secret | sim | `deploy` |
| `DEPLOY_PORT` | secret | não | Porta do SSH; padrão 22 |
| `DEPLOY_SSH_KEY` | secret | sim | Conteúdo da chave privada `pridwen_deploy` |
| `DEPLOY_KNOWN_HOSTS` | secret | sim | Saída de `ssh-keyscan -p PORTA HOST`, conferida com a chave da VPS |
| `APP_PORT` | variable | não | Porta local na VPS; padrão 3100 |

## Publicar

*Actions → Deploy → Run workflow*, a partir da `main`, com a ref desejada.

No primeiro deploy, confira na VPS antes de abrir ao público:

```bash
curl -i http://127.0.0.1:3100/health
```

Depois, adicione no túnel o endereço público apontando para `http://localhost:3100` e ligue *Always Use HTTPS* no domínio. A Cloudflare cria o registro DNS e cuida do certificado.

## Voltar uma versão

Rode o workflow com o SHA ou a tag anterior no campo `ref`.

## Investigar

Na VPS, como `deploy`:

```bash
podman pod ps
podman ps -a
podman logs --tail 100 NOME_DO_CONTAINER
```
