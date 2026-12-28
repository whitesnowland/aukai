# Instalação via Container (Docker / Colima)

Você pode executar o Aukai em um container Linux isolado via terminal — localmente (macOS com Colima/Docker ou Linux) ou em uma VPS — sem expor portas de rede e com persistência garantida em um volume nomeado único (`aukai-data`).

---

## Pré-requisitos

- **Docker Engine** + **Docker Compose** (plugin `docker compose` ou binário `docker-compose` via Homebrew + Colima no macOS).

---

## Passo a Passo

### 1. Build da imagem

Na raiz do repositório **`aukai-runtime`**:

```bash
docker compose build
```

### 2. Autenticação inicial do Antigravity CLI (apenas na primeira vez)

```bash
docker compose run --rm aukai agy login --no-browser
```

Abra o link exibido no navegador, conclua o login Google e cole o código de autorização diretamente no terminal. O estado de sessão fica salvo no volume nomeado `aukai-data`.

### 3. Iniciar o assistente no terminal

```bash
docker compose run --rm aukai
```

### 4. (Opcional) Iniciar em Modo Servidor ACP (para Interfaces Clientes)

Para conectar uma interface nativa (como o cliente Windows em WinUI 3) ao container sem usar terminal PTY:

```bash
# Sobe o servidor HTTP + WebSocket ACP preso exclusivamente em 127.0.0.1:47821
docker compose -f docker-compose.yml -f docker-compose.server.yml up -d --build

# Confirma saúde e status oficial de login (agy login --status)
curl http://127.0.0.1:47821/health
```

> Detalhes dos endpoints e do protocolo JSON-RPC 2.0 estão documentados em **[Comunicação ACP](comunicacao-acp.md)**.

> Se você utiliza o binário standalone `docker-compose` instalado via Homebrew, substitua `docker compose` por `docker-compose` nos comandos acima.

---

## Persistência, Atualização e Backup

- **Volume nomeado único (`aukai-data`):** montado em `/home/aukai`, persiste `/home/aukai/assistant/` (`AGENTS.md`, `soul.md`, `memory.md` e `memory/`) e o estado de login do `agy`.
- **Atualização automática de `AGENTS.md` e skills de ambiente:** a cada subida do container, o `entrypoint.sh` valida permissões/integridade do volume, cria esqueletos se o volume estiver vazio, atualiza `AGENTS.md` e sincroniza as skills gerenciadas de `skills/` em `.agents/skills/` preservando integralmente `soul.md`, `memory.md`, `memory/` e quaisquer skills customizadas criadas pelo usuário.
- **Execução segura:** o container roda como usuário não-root `aukai` (`uid=1000`), sem portas expostas.

```bash
# Atualizar a imagem preservando persona e memórias no volume aukai-data
docker compose build --no-cache

# Backup dos arquivos do assistente para o diretório atual
docker run --rm -v aukai_aukai-data:/home/aukai:ro -v "$PWD":/backup debian:bookworm-slim \
  tar czf /backup/aukai-backup.tar.gz -C /home/aukai assistant
```

---

## Acesso Remoto Privado com Tailscale (Sidecar Opcional)

Se o container do Aukai estiver rodando em uma **VPS Linux**, em um computador **Windows (Docker Desktop/WSL2)** ou em outro servidor, você pode conectá-lo à sua rede privada **Tailscale** sem expor portas públicas usando o overlay oficial `docker-compose.tailscale.yml`:

```bash
# 1. Subir o sidecar Tailscale (abre link de login nos logs ou aceita TS_AUTHKEY no ambiente)
docker compose -f docker-compose.yml -f docker-compose.tailscale.yml up -d tailscale
docker compose -f docker-compose.yml -f docker-compose.tailscale.yml logs -f tailscale

# 2. Executar o assistente compartilhando a rede privada do sidecar
docker compose -f docker-compose.yml -f docker-compose.tailscale.yml run --rm aukai
```

- O sidecar oficial (`tailscale/tailscale:stable`) roda com `TS_USERSPACE=true` por padrão (portável em Windows, Linux/VPS e macOS sem `--privileged`), persiste seu estado no volume `aukai-tailscale-state` e registra o dispositivo como `aukai` na sua Tailnet (personalizável via `AUKAI_TAILSCALE_HOSTNAME`).
- **Skill guiada embutida (`tailscale-setup`):** o próprio assistente no container já recebe automaticamente a skill `.agents/skills/tailscale-setup/SKILL.md`. Basta perguntar no chat como configurar acesso remoto ou Tailscale para receber o passo a passo adaptado ao seu sistema operacional.

---

[← Voltar para a Wiki](Home.md)
