# Changelog

Todas as mudanças relevantes deste projeto serão documentadas neste arquivo.

O formato segue [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e este projeto adota [Semantic Versioning](https://semver.org/lang/pt-BR/).

## [0.1.0] - 2026-12-17

### Added
- Estrutura distribuível do assistente pessoal em `assistant/` com `AGENTS.md`, `soul.md`, `memory.md` e subpasta `memory/` (`personal-assistant-core`: `BR-01`, `BR-02`).
- Script POSIX shell não-destrutivo `scripts/init-assistant.sh` com suporte a `--update-rules` para inicializar e atualizar pastas de assistente preservando persona e memórias (`personal-assistant-core`: `BR-02`, `BR-07`).
- Esqueletos canônicos `assistant/soul.md` e `assistant/memory.md` com marcadores `status: skeleton` para detecção determinística de estado inicial (`personal-assistant-core`: `BR-03`, `BR-04`, `BR-05`).
- Wrap declarativo nativo `assistant/AGENTS.md` para Antigravity Desktop e Antigravity CLI cobrindo onboarding mínimo (apenas nome), memória modular centralizada, captura autônoma silenciosa com feedback reativo explícito, persistência entre contextos, proteção contra dados confidenciais e reparo seguro de referências quebradas (`personal-assistant-core`: `BR-01`–`BR-09`).
- Suíte automatizada de verificação `tests/verify-assistant.sh` validando estrutura canônica, limite de 24 KB da regra do Antigravity, contrato comportamental, marcadores de esqueleto e persistência/idempotência (`personal-assistant-core`: `BR-01`, `BR-02`, `BR-03`, `BR-05`, `BR-07`, `BR-08`, `BR-09`).
- Guia prático de uso no `README.md` para Antigravity Desktop e Antigravity CLI (`personal-assistant-core`: `BR-01`, `BR-02`, `BR-07`).
