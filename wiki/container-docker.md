# Instalação via Container (Docker / Colima)

Você pode executar o Aukai em um container Linux isolado via terminal — localmente (macOS com Colima/Docker ou Linux) ou em uma VPS — sem expor portas de rede e com persistência garantida em um volume nomeado único (`aukai-data`).

---

## Pré-requisitos

- **Docker Engine** + **Docker Compose** (plugin `docker compose` ou binário `docker-compose` via Homebrew + Colima no macOS).

---

## Passo a Passo

### 1. Build da imagem

```bash
docker compose -f runtime/docker-compose.yml build
```

### 2. Autenticação inicial do Antigravity CLI (apenas na primeira vez)

```bash
docker compose -f runtime/docker-compose.yml run --rm aukai agy login --no-browser
```

Abra o link exibido no navegador, conclua o login Google e cole o código de autorização diretamente no terminal. O estado de sessão fica salvo no volume nomeado `aukai-data`.

### 3. Iniciar o assistente no terminal

```bash
docker compose -f runtime/docker-compose.yml run --rm aukai
```

> Se você utiliza o binário standalone `docker-compose` instalado via Homebrew, substitua `docker compose` por `docker-compose` nos comandos acima.

---

## Persistência, Atualização e Backup

- **Volume nomeado único (`aukai-data`):** montado em `/home/aukai`, persiste `/home/aukai/assistant/` (`AGENTS.md`, `soul.md`, `memory.md` e `memory/`) e o estado de login do `agy`.
- **Atualização automática de `AGENTS.md`:** a cada subida do container, o `runtime/entrypoint.sh` valida permissões/integridade do volume, cria esqueletos se o volume estiver vazio e atualiza `AGENTS.md` com a versão da imagem preservando integralmente `soul.md`, `memory.md` e `memory/`.
- **Execução segura:** o container roda como usuário não-root `aukai` (`uid=1000`), sem portas expostas.

```bash
# Atualizar a imagem preservando persona e memórias no volume aukai-data
docker compose -f runtime/docker-compose.yml build --no-cache

# Backup dos arquivos do assistente para o diretório atual
docker run --rm -v aukai-data:/home/aukai:ro -v "$PWD":/backup debian:bookworm-slim \
  tar czf /backup/aukai-backup.tar.gz -C /home/aukai assistant
```

---

[← Voltar para a Wiki](Home.md)
