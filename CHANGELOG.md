# Changelog

Todas as mudanças relevantes deste projeto serão documentadas neste arquivo.

O formato segue [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e este projeto adota [Semantic Versioning](https://semver.org/lang/pt-BR/).

## [Unreleased]

### Added
- Documentação completa da comunicação ACP em [`wiki/comunicacao-acp.md`](wiki/comunicacao-acp.md) cobrindo endpoints HTTP (`/health`, `/auth/login/*`), transporte WebSocket JSON-RPC 2.0 sobre `agy acp --stdio`, streaming `session/update` e isolamento local em `127.0.0.1`.

### Changed
- Atualização de `README.md`, `wiki/interfaces.md` e `wiki/comunicacao-acp.md` para refletir `aukai-runtime v0.4.0` (endpoint somente leitura `GET /files` confinado ao workspace) e `aukai-windows v0.6.0` (visualizador lateral somente leitura para referências a arquivos internos).
- Atualização de `README.md` e `wiki/interfaces.md` para refletir `aukai-windows v0.5.0` (renderização completa de texto base Markdown no chat com tabelas responsivas, destaque de sintaxe, botão **Copiar** e links seguros).
- Atualização de `README.md` e `wiki/interfaces.md` para refletir `aukai-windows v0.4.0` (reconexão automática, retomada silenciosa da última conversa ACP e paginação sob demanda em lotes de 10 mensagens).
- Atualização de `README.md` e `wiki/interfaces.md` para refletir `aukai-windows v0.3.2` (correção da renderização do avatar circular `a_` no cabeçalho WinUI 3).
- Atualização de `README.md` e `wiki/interfaces.md` para refletir `aukai-windows v0.3.1` (correção do fluxo entre **Reiniciar computador** e **Criar novo assistente** no Desktop Onboarding).
- Atualização de `README.md` e `wiki/interfaces.md` para refletir `aukai-windows v0.3.0` com fluxo de **Desktop Onboarding** (verificação local sem conexão automática e instalação guiada de WSL e Docker Desktop).
- Atualização de `README.md` e `wiki/` (`Home.md`, `como-funciona.md`, `interfaces.md`, `container-docker.md`, `capacidades-e-limites.md`) refletindo as versões atuais do ecossistema (`aukai-core v0.1.0`, `aukai-runtime v0.3.0` com servidor ACP e modo YOLO, `aukai-windows v0.2.0` em WinUI 3 e `aukai-macos v1.0.0`).
- Migração para arquitetura **multi-repo**: este repositório (`whitesnowland/aukai`) passa a atuar exclusivamente como hub centralizador de documentação (`README.md`, `wiki/`), governança (**Stoat Framework `v2.0.0`** em `docs/`, incluindo `docs/guides/` e `docs/templates/`) e histórico de releases, extraindo o código para os repositórios independentes `aukai-core`, `aukai-runtime` e `aukai-macos`.

### Fixed
- Correção do nome do volume no comando de backup em [`wiki/container-docker.md`](wiki/container-docker.md) (`aukai-data` → `aukai_aukai-data`).
- Substituição da página específica de macOS na wiki por [`wiki/interfaces.md`](wiki/interfaces.md), definindo um contrato agnóstico e modular comum a todas as interfaces clientes do Aukai.

### Added
- Overlay opcional de Sidecar Tailscale (`runtime/docker-compose.tailscale.yml`) usando `tailscale/tailscale:stable` com `TS_USERSPACE=true`, volume de estado `aukai-tailscale-state`, zero portas públicas e `network_mode: service:tailscale` para o serviço `aukai` (`tailscale-runtime-skill`: `BR-01`, `BR-03`, `BR-05`).
- Camada de skills de ambiente em `runtime/skills/` e primeira skill oficial `runtime/skills/tailscale-setup/SKILL.md` com descoberta nativa sob demanda do Antigravity (`.agents/skills/tailscale-setup/SKILL.md`), sincronizada automaticamente pelo `runtime/entrypoint.sh` preservando `soul.md`, `memory/` e skills customizadas do usuário (`tailscale-runtime-skill`: `BR-01`, `BR-02`, `BR-04`).
- Inclusão do overlay Tailscale e de `runtime/skills/` no bundle standalone `dist/Aukai.app` via `clients/macos/build-macos-app.sh` e cobertura automatizada em `tests/verify-assistant.sh`, `tests/verify-container.sh` e `tests/verify-macos-app.sh` (`tailscale-runtime-skill`: `BR-06`).

### Changed
- Reestruturação modular do repositório em três domínios desacoplados prontos para futura extração *multi-repo*: `core/` (`assistant/`, `scripts/init-assistant.sh`), `runtime/` (`Dockerfile`, `.dockerignore`, `docker-compose.yml`, `entrypoint.sh`) e `clients/macos/` (`AukaiApp/`, `build-macos-app.sh`) (`repo-restructure`: `BR-01`, `BR-03`, `BR-06`).
- `runtime/docker-compose.yml` passa a declarar explicitamente `name: aukai` e `build: { context: .., dockerfile: runtime/Dockerfile }`, preservando o nome do volume persistente `aukai_aukai-data` sem migração de dados (`repo-restructure`: `BR-02`, `BR-04`).
- `clients/macos/build-macos-app.sh` e `RuntimeManager` atualizados para empacotar e resolver a nova árvore limpa dentro de `dist/Aukai.app/Contents/Resources/runtime/` (`repo-restructure`: `BR-02`, `BR-03`).
- Suítes de verificação (`tests/verify-assistant.sh`, `tests/verify-container.sh`, `tests/verify-macos-app.sh`, `tests/behavior/lib/harness.sh`), `README.md` e `wiki/` atualizados para os novos caminhos (`repo-restructure`: `BR-02`, `BR-05`).

## [1.0.0] - 2026-12-18

### Added
- Aplicativo macOS nativo em Swift + SwiftUI + SwiftTerm (`macos/AukaiApp/`) com janela de terminal PTY dedicado conectado diretamente ao container do assistente (`macos-native-app`: `BR-04`, `BR-06`, `BR-07`).
- Biblioteca `AukaiCore` com detecção prioritária de runtime Docker existente (OrbStack, Colima, Docker Desktop), instalação automática open-source de Colima + Docker CLI via Homebrew sob demanda, build automático de `aukai:latest`, detecção automática de login `agy` sem interceptação de tokens e encerramento limpo de sessão (`macos-native-app`: `BR-01`–`BR-08`).
- Empacotamento standalone via `scripts/build-macos-app.sh` gerando `dist/Aukai.app` com artefatos de runtime embutidos em `Contents/Resources/runtime/` (`macos-native-app`: `BR-05`).
- Testes unitários Swift Testing (`AukaiCoreTests`, 6 cenários BDD) e suíte `tests/verify-macos-app.sh` validando compilação, testes e integridade do bundle standalone (`macos-native-app`: `BR-01`–`BR-08`).
- Guia do App macOS Nativo no `README.md` (`macos-native-app`: `BR-01`, `BR-02`, `BR-04`, `BR-05`).

## [0.2.0] - 2026-12-17

### Added
- Runtime em container Docker (`Dockerfile`, `.dockerignore` e `docker-compose.yml`) com usuário não-root `aukai`, Antigravity CLI (`agy`) pré-instalado em `/usr/local/bin`, zero portas de rede expostas e volume nomeado único `aukai-data` (`docker-runtime`: `BR-01`, `BR-02`, `BR-03`, `BR-06`).
- Entrypoint de inicialização `docker/entrypoint.sh` com validação de permissão/integridade do volume, bootstrap automático em volume vazio e atualização automática de `AGENTS.md` preservando `soul.md`, `memory.md` e `memory/` (`docker-runtime`: `BR-02`, `BR-03`, `BR-04`, `BR-05`).
- Suíte automatizada de verificação `tests/verify-container.sh` validando contrato estático, cenários de entrypoint e execução real em container/volume nomeado (`docker-runtime`: `BR-01`–`BR-06`).
- Guia de execução com Docker (build, login, uso diário via terminal, atualização e backup) no `README.md` (`docker-runtime`: `BR-01`, `BR-02`, `BR-03`, `BR-04`).

## [0.1.0] - 2026-12-17

### Added
- Estrutura distribuível do assistente pessoal em `assistant/` com `AGENTS.md`, `soul.md`, `memory.md` e subpasta `memory/` (`personal-assistant-core`: `BR-01`, `BR-02`).
- Script POSIX shell não-destrutivo `scripts/init-assistant.sh` com suporte a `--update-rules` para inicializar e atualizar pastas de assistente preservando persona e memórias (`personal-assistant-core`: `BR-02`, `BR-07`).
- Esqueletos canônicos `assistant/soul.md` e `assistant/memory.md` com marcadores `status: skeleton` para detecção determinística de estado inicial (`personal-assistant-core`: `BR-03`, `BR-04`, `BR-05`).
- Wrap declarativo nativo `assistant/AGENTS.md` para Antigravity Desktop e Antigravity CLI cobrindo onboarding mínimo (apenas nome), memória modular centralizada, captura autônoma silenciosa com feedback reativo explícito, persistência entre contextos, proteção contra dados confidenciais e reparo seguro de referências quebradas (`personal-assistant-core`: `BR-01`–`BR-09`).
- Suíte automatizada de verificação `tests/verify-assistant.sh` validando estrutura canônica, limite de 24 KB da regra do Antigravity, contrato comportamental, marcadores de esqueleto e persistência/idempotência (`personal-assistant-core`: `BR-01`, `BR-02`, `BR-03`, `BR-05`, `BR-07`, `BR-08`, `BR-09`).
- Guia prático de uso no `README.md` para Antigravity Desktop e Antigravity CLI (`personal-assistant-core`: `BR-01`, `BR-02`, `BR-07`).
