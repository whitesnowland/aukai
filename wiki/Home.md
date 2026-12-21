# Wiki do Aukai

Bem-vindo à documentação completa do **Aukai**, seu assistente de IA pessoal construído como um wrap nativo do ambiente Antigravity.

## Índice

- **[Como o Assistente Funciona](como-funciona.md)** — Arquitetura geral, ciclo de vida da conversa, onboarding automático, captura silenciosa vs. feedback reativo e reparo de referências.
- **[Capacidades e Limites](capacidades-e-limites.md)** — O que o Aukai pode fazer, o que ele não faz na versão `1.0.0`, privacidade e segurança.
- **[Arquitetura de Arquivos](arquitetura-de-arquivos.md)** — Detalhes de `AGENTS.md`, `soul.md`, `memory.md`, `memory/[assunto].md` e organização multi-repo.
- **[Interfaces Clientes (Agnósticas e Modulares)](interfaces.md)** — Contrato comum de todas as interfaces do Aukai (descoberta de runtime local/Tailscale, provisionamento automático, controles e implementações por plataforma).
- **[Instalação via Container (Docker / Colima)](container-docker.md)** — Execução isolada via terminal com volume nomeado persistente (`aukai-data`), login, atualização e backup.
- **[Instalação via Workspace Local](workspace-local.md)** — Uso direto sem container no Antigravity Desktop e Antigravity CLI.
