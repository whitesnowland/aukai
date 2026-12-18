# Changelog

Todas as mudanças relevantes deste projeto serão documentadas neste arquivo.

O formato segue [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e este projeto adota [Semantic Versioning](https://semver.org/lang/pt-BR/).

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
