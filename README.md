# Aukai

Assistente de IA pessoal com identidade própria (`soul.md`) e memória persistente modular em Markdown (`memory.md` + `memory/`), construído como um wrap nativo do ambiente Antigravity.

---

## Repositórios e Versões do Ecossistema

O projeto **Aukai** é organizado em repositórios independentes para permitir a evolução desacoplada do núcleo, do runtime em container e das interfaces clientes:

| Componente | Versão Atual | Papel |
| :--- | :--- | :--- |
| **[`aukai`](https://github.com/whitesnowland/aukai)** *(este repo)* | `docs` | Hub do projeto: documentação central (`wiki/`), governança (**Stoat Framework `v2.0.0`** em `docs/`), roadmap e links de releases. |
| **[`aukai-core`](https://github.com/whitesnowland/aukai-core)** | `v0.1.0` | Núcleo agnóstico do assistente (`AGENTS.md`, `soul.md`, `memory.md`, `memory/`, `init-assistant.sh` e testes). Funciona localmente sem container. |
| **[`aukai-runtime`](https://github.com/whitesnowland/aukai-runtime)** | `v0.4.0` | Ambiente de execução isolado em container Docker (Linux/VPS, Windows/WSL2, macOS) com volume persistente `aukai_aukai-data`, modo terminal, servidor local **ACP** (`127.0.0.1:47821`), endpoint somente leitura `GET /files` confinado ao workspace, execução autônoma (`--dangerously-skip-permissions`) e overlay opcional de Sidecar Tailscale. Consome `aukai-core` via `ARG AUKAI_CORE_REF`. |
| **[`aukai-windows`](https://github.com/whitesnowland/aukai-windows)** | `v0.6.0` | Cliente nativo Windows 10/11 (`Aukai.exe` em **WinUI 3 + .NET 8 + Windows App SDK 1.7**) com onboarding guiado (**WSL** → **Docker Desktop**), reconexão automática, conversa única contínua via ACP (paginada de 10 em 10), renderização completa de texto base Markdown e visualizador lateral somente leitura de arquivos internos, pronto para empacotamento MSIX. |
| **[`aukai-macos`](https://github.com/whitesnowland/aukai-macos)** *(em construção)* | `v1.0.0` | Cliente nativo macOS (`Aukai.app` em Swift + SwiftUI + SwiftTerm), em preparação para alinhamento ao contrato ACP. |

---

## Download — Aplicativos Nativos

> **Em preparação:** As releases empacotadas dos aplicativos nativos para **Windows 10/11** (`Aukai.exe` / MSIX) e **macOS 13+** (`Aukai.app`) serão publicadas assim que as interfaces forem finalizadas. Enquanto isso, é possível executar o Aukai via [`aukai-runtime`](https://github.com/whitesnowland/aukai-runtime) (Docker/Colima) ou [`aukai-core`](https://github.com/whitesnowland/aukai-core) (workspace local).

---

## Documentação (Wiki)

Toda a documentação detalhada está organizada em [`wiki/`](wiki/Home.md):

- **[Como o Assistente Funciona](wiki/como-funciona.md)** — Arquitetura geral, ciclo de vida da conversa, onboarding automático, captura silenciosa vs. feedback reativo e reparo seguro.
- **[Comunicação ACP (Agent Client Protocol)](wiki/comunicacao-acp.md)** — Arquitetura HTTP + WebSocket (JSON-RPC 2.0 + Markdown), descoberta `/health`, login guiado sem captura de tokens e streaming de eventos `session/update`.
- **[Capacidades e Limites](wiki/capacidades-e-limites.md)** — O que o Aukai entrega hoje, limites atuais, privacidade e segurança.
- **[Arquitetura de Arquivos](wiki/arquitetura-de-arquivos.md)** — Papel de `AGENTS.md`, `soul.md`, `memory.md`, `memory/[assunto].md` e organização multi-repo.
- **[Interfaces Clientes](wiki/interfaces.md)** — Contrato modular comum a todas as interfaces do Aukai (descoberta de runtime local/remoto, provisionamento automático e ciclo de vida).
- **[Instalação via Container (Docker / Colima)](wiki/container-docker.md)** — Guia de execução isolada via terminal ou modo servidor ACP com volume persistente (`aukai_aukai-data`), Sidecar Tailscale e backup.
- **[Instalação via Workspace Local](wiki/workspace-local.md)** — Uso direto sem container no Antigravity Desktop e Antigravity CLI.
