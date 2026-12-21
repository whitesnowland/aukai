# Aukai

Assistente de IA pessoal com identidade própria (`soul.md`) e memória persistente modular em Markdown (`memory.md` + `memory/`), construído como um wrap nativo do ambiente Antigravity.

---

## Repositórios do Ecossistema

O projeto **Aukai** é organizado em **4 repositórios independentes** para permitir a evolução desacoplada do núcleo, do runtime em container e das interfaces clientes:

| Repositório | Papel |
| :--- | :--- |
| **[`aukai`](https://github.com/whitesnowland/aukai)** *(este repo)* | Hub do projeto: documentação central (`wiki/`), governança (**Stoat Framework** em `docs/` e `template/`), roadmap e links de releases. |
| **[`aukai-core`](https://github.com/whitesnowland/aukai-core)** | Núcleo agnóstico do assistente (`AGENTS.md`, `soul.md`, `memory.md`, `memory/`, `init-assistant.sh` e testes). Funciona localmente sem container. |
| **[`aukai-runtime`](https://github.com/whitesnowland/aukai-runtime)** | Ambiente de execução isolado em container Docker (Linux/VPS, Windows/WSL2, macOS) com volume persistente `aukai-data`, overlay opcional de Sidecar Tailscale e skills de ambiente. Consome `aukai-core` via `ARG AUKAI_CORE_REF`. |
| **[`aukai-macos`](https://github.com/whitesnowland/aukai-macos)** *(em construção)* | Cliente nativo macOS (`Aukai.app` em Swift + SwiftUI + SwiftTerm), primeiro de futuros clientes (`aukai-web`, `aukai-ios`, etc.). |

---

## Download — App macOS Nativo (`Aukai.app`)

Baixe a versão mais recente do aplicativo nativo para **macOS 13+** (Apple Silicon e Intel):

- **[Baixar Aukai para macOS (última release)](https://github.com/whitesnowland/aukai/releases/latest)**

Na primeira abertura, o `Aukai.app` detecta seu runtime de container (ou instala o **Colima** automaticamente via Homebrew), constrói a imagem do assistente e inicia o terminal dedicado com login e onboarding automáticos.

---

## Documentação (Wiki)

Toda a documentação detalhada está organizada em [`wiki/`](wiki/Home.md):

- **[Como o Assistente Funciona](wiki/como-funciona.md)** — Arquitetura geral, ciclo de vida da conversa, onboarding automático, captura silenciosa vs. feedback reativo e reparo seguro.
- **[Capacidades e Limites](wiki/capacidades-e-limites.md)** — O que o Aukai pode fazer, o que ele não faz na `v1.0.0`, privacidade e segurança.
- **[Arquitetura de Arquivos](wiki/arquitetura-de-arquivos.md)** — Papel de `AGENTS.md`, `soul.md`, `memory.md`, `memory/[assunto].md` e organização multi-repo.
- **[Interfaces Clientes](wiki/interfaces.md)** — Contrato modular comum a todas as interfaces do Aukai (descoberta de runtime local/Tailscale, provisionamento automático e ciclo de vida).
- **[Instalação via Container (Docker / Colima)](wiki/container-docker.md)** — Guia de execução isolada via terminal com volume persistente (`aukai-data`), Sidecar Tailscale e backup.
- **[Instalação via Workspace Local](wiki/workspace-local.md)** — Uso direto sem container no Antigravity Desktop e Antigravity CLI.
