# Wiki do Aukai

Bem-vindo à documentação completa do **Aukai**, seu assistente de IA pessoal construído como um wrap nativo do ambiente Antigravity.

## Índice

- **[Como o Assistente Funciona](como-funciona.md)** — Arquitetura geral, ciclo de vida da conversa, onboarding automático, captura silenciosa vs. feedback reativo e reparo de referências.
- **[Comunicação ACP (Agent Client Protocol)](comunicacao-acp.md)** — Como funciona a comunicação HTTP + WebSocket (JSON-RPC 2.0 + Markdown) entre interfaces clientes, `aukai-runtime` e `agy acp`.
- **[Capacidades e Limites](capacidades-e-limites.md)** — O que o Aukai entrega hoje, o que ele não faz, privacidade e segurança.
- **[Arquitetura de Arquivos](arquitetura-de-arquivos.md)** — Detalhes de `AGENTS.md`, `soul.md`, `memory.md`, `memory/[assunto].md` e organização multi-repo.
- **[Interfaces Clientes (Agnósticas e Modulares)](interfaces.md)** — Contrato comum de todas as interfaces do Aukai (descoberta de runtime local/remoto, provisionamento automático, controles e implementações por plataforma).
- **[Instalação via Container (Docker / Colima)](container-docker.md)** — Execução isolada via terminal ou modo servidor ACP com volume nomeado persistente (`aukai_aukai-data`), login, atualização e backup.
- **[Instalação via Workspace Local](workspace-local.md)** — Uso direto sem container no Antigravity Desktop e Antigravity CLI.
