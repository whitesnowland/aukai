# Aukai

Assistente de IA pessoal com identidade própria (`soul.md`) e memória persistente modular em Markdown (`memory.md` + `memory/`), construído como um wrap nativo do ambiente Antigravity.

---

## Download — App macOS Nativo (`Aukai.app`)

Baixe a versão mais recente do aplicativo nativo para **macOS 13+** (Apple Silicon e Intel):

- **[Baixar Aukai para macOS (última release)](https://github.com/whitesnowland/aukai/releases/latest)**

> Prefere compilar localmente? Execute `./clients/macos/build-macos-app.sh` e abra `dist/Aukai.app`. Consulte detalhes na página [App macOS Nativo (`Aukai.app`)](wiki/app-macos.md).

Na primeira abertura, o `Aukai.app` detecta seu runtime de container (ou instala o **Colima** automaticamente via Homebrew), constrói a imagem do assistente e inicia o terminal dedicado com login e onboarding automáticos.

---

## Documentação (Wiki)

Toda a documentação detalhada está organizada em [`wiki/`](wiki/Home.md):

- **[Como o Assistente Funciona](wiki/como-funciona.md)** — Arquitetura geral, ciclo de vida da conversa, onboarding automático, captura silenciosa vs. feedback reativo e reparo seguro.
- **[Capacidades e Limites](wiki/capacidades-e-limites.md)** — O que o Aukai pode fazer, o que ele não faz na `v1.0.0`, privacidade e segurança.
- **[Arquitetura de Arquivos](wiki/arquitetura-de-arquivos.md)** — Papel de `AGENTS.md`, `soul.md`, `memory.md`, `memory/[assunto].md` e estrutura do repositório.
- **[App macOS Nativo (`Aukai.app`)](wiki/app-macos.md)** — Primeira execução, controles da janela, build standalone e persistência.
- **[Instalação via Container (Docker / Colima)](wiki/container-docker.md)** — Guia de execução isolada via terminal com volume persistente (`aukai-data`) e backup.
- **[Instalação via Workspace Local](wiki/workspace-local.md)** — Uso direto sem container no Antigravity Desktop e Antigravity CLI.
