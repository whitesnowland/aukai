# Modular Repository Restructure (Multi-Repo Ready)

- **Slug:** `repo-restructure`
- **Status:** `done`
- **Depends On:** `docs/specs/macos-native-app.md`
- **Date:** `2026-12-20`
- **Owner:** `whitesnowlandme@gmail.com`

---

## 1. Context and Objective

Reorganizar a estrutura de pastas do repositório **Aukai** em três domínios claramente desacoplados — **`core/`** (núcleo agnóstico do assistente), **`runtime/`** (execução isolada em container) e **`clients/`** (interfaces clientes, iniciando por `clients/macos/`) — antes de implementar novas features como guia de Tailscale, fluxo de login amigável e interface própria de conversa.

Essa separação facilita a manutenção independente de cada camada, prepara o projeto para rodar o container em qualquer host (macOS, Linux, VPS ou Windows/WSL2 conectado via Tailscale) enquanto clientes distintos se conectam a ele, e deixa cada módulo pronto para extração futura em repositórios separados (*multi-repo*) sem refatorações disruptivas.

## 2. Scope

### In Scope
- Reorganização das pastas raiz do projeto para a estrutura modular canônica:
  ```text
  aukai/
  ├── core/                      # Núcleo agnóstico do assistente (Markdown, regras e inicialização)
  │   ├── assistant/             # AGENTS.md, soul.md, memory.md, memory/ (e futuros guias/skills)
  │   └── scripts/               # init-assistant.sh
  ├── runtime/                   # Camada de execução isolada em container (macOS, Linux, VPS, Windows/WSL2)
  │   ├── Dockerfile
  │   ├── .dockerignore
  │   ├── docker-compose.yml
  │   └── entrypoint.sh
  ├── clients/                   # Interfaces clientes desacopladas (prontas para multi-repo)
  │   └── macos/                 # App macOS nativo (AukaiApp SwiftPM + build-macos-app.sh)
  ├── tests/                     # Suítes automatizadas e comportamentais apontando para os novos caminhos
  ├── docs/                      # Framework, especificações e quebras técnicas
  ├── wiki/                      # Documentação do produto atualizada com os novos caminhos
  ├── README.md
  └── CHANGELOG.md
  ```
- Atualização de todos os caminhos internos nos scripts (`init-assistant.sh`, `entrypoint.sh`, `Dockerfile`, `docker-compose.yml`, `build-macos-app.sh`), no código Swift (`AukaiCore`) e em todas as suítes de testes (`verify-assistant.sh`, `verify-container.sh`, `verify-macos-app.sh` e `tests/behavior/`).
- Preservação do nome de projeto Docker Compose (`name: aukai`) para garantir continuidade do volume nomeado `aukai_aukai-data` após mover `docker-compose.yml` para `runtime/`.
- Atualização da documentação (`README.md`, `wiki/` e `CHANGELOG.md`) refletindo a nova arquitetura de pastas e comandos.

### Out of Scope (Non-Goals)
- Criação física de novos repositórios no GitHub (*multi-repo* real) ou publicação de imagens no GHCR nesta especificação (esta spec prepara o desacoplamento estrutural dentro do repositório atual).
- Alteração comportamental do assistente (`AGENTS.md`, `soul.md`, `memory.md`), da interface macOS ou do fluxo de login.
- Inclusão ou publicação dos arquivos exploratórios de ícones (`icons/`).

## 3. Business Rules and Edge Cases

- **`[BR-01]` Separação em Três Domínios (`core/`, `runtime/`, `clients/`):** Todo artefato do núcleo do assistente deve residir em `core/`, todo artefato de containerização deve residir em `runtime/` e toda interface cliente deve residir em `clients/<plataforma>/`.
- **`[BR-02]` Zero Regressão Funcional:** Todas as funcionalidades entregues nas versões `v0.1.0`, `v0.2.0` e `v1.0.0` (workspace local, container Docker/Colima, app macOS standalone `dist/Aukai.app` e suítes de testes) devem continuar funcionando integralmente após a movimentação dos arquivos.
- **`[BR-03]` Fronteira Limpa para Multi-Repo Futuro:** O cliente em `clients/macos/` deve referenciar `core/` e `runtime/` exclusivamente na etapa de empacotamento standalone (`build-macos-app.sh`), sem acoplamento de código-fonte interno que impeça extração futura para um repositório próprio (`aukai-macos`).
- **`[BR-04]` Continuidade do Volume Persistente (`aukai-data`):** Ao mover `docker-compose.yml` para `runtime/`, o arquivo deve declarar explicitamente o nome do projeto (`name: aukai`) e o contexto de build correto para que instalações existentes continuem montando o mesmo volume `aukai_aukai-data` sem perda de persona ou memórias.
- **`[BR-05]` Documentação Sincronizada:** `README.md`, todas as páginas impactadas em `wiki/` (especialmente `arquitetura-de-arquivos.md`, `app-macos.md`, `container-docker.md` e `workspace-local.md`) e `CHANGELOG.md` devem refletir exatamente os novos caminhos e comandos executáveis.
- **`[BR-06]` Higiene de Workspace:** Artefatos de build (`dist/`, `clients/macos/AukaiApp/.build/`) devem permanecer ignorados em `.gitignore`, e arquivos locais exploratórios (como `icons/`) não devem ser alterados nem adicionados ao versionamento.

## 4. Non-Functional Requirements and Constraints

- **Clareza e Descoberta:** Qualquer desenvolvedor ou colaborador deve identificar imediatamente onde fica o núcleo (`core/`), o runtime de container (`runtime/`) e cada interface (`clients/`).
- **Portabilidade de Build:** O `Dockerfile` e o `docker-compose.yml` dentro de `runtime/` devem construir corretamente tanto a partir da raiz do repositório quanto dentro do bundle standalone `dist/Aukai.app/Contents/Resources/runtime/`.
- **Sem Breaking Changes Silenciosas:** Nenhum script ou teste deve falhar silenciosamente por caminho relativo antigo (`assistant/`, `docker/`, `macos/`, `scripts/`).

## 5. Acceptance Criteria (BDD / Gherkin)

- **Scenario 1 (Estrutura modular canônica presente e limpa):**
  - **Given** a reestruturação foi aplicada ao repositório
  - **When** a árvore raiz do repositório é inspecionada
  - **Then** existem os diretórios `core/` (`assistant/`, `scripts/`), `runtime/` (`Dockerfile`, `.dockerignore`, `docker-compose.yml`, `entrypoint.sh`) e `clients/macos/` (`AukaiApp/`, `build-macos-app.sh`), sem diretórios legados duplicados na raiz (`assistant/`, `docker/`, `macos/`, `scripts/`).

- **Scenario 2 (Regressão zero nas suítes automatizadas):**
  - **Given** todos os arquivos foram movidos e os caminhos atualizados
  - **When** são executadas `./tests/verify-assistant.sh`, `./tests/verify-container.sh` e `./tests/verify-macos-app.sh`
  - **Then** todas as 3 suítes passam com 100% de aprovação (exit code `0`), incluindo testes unitários Swift (`AukaiCoreTests`), testes reais de container e geração do bundle standalone `dist/Aukai.app`.

- **Scenario 3 (Build e persistência do container a partir de `runtime/`):**
  - **Given** `docker-compose.yml` reside em `runtime/` com `name: aukai`
  - **When** o usuário executa build e execução do container via `runtime/docker-compose.yml` (ou a partir do `dist/Aukai.app` empacotado)
  - **Then** a imagem `aukai:latest` é construída com sucesso e utiliza o volume persistente `aukai_aukai-data` preservando `soul.md` e `memory/`.

- **Scenario 4 (Documentação consistente com os novos caminhos):**
  - **Given** a reestruturação foi concluída
  - **When** os comandos documentados em `README.md` e `wiki/*.md` são verificados contra a árvore do repositório
  - **Then** todos os caminhos e comandos referenciados existem exatamente nas novas localizações (`core/`, `runtime/`, `clients/macos/`).

## 6. Decisions and References

- **Decisões Registradas:**
  - Adotar primeiro a reestruturação modular dentro do repositório atual (`core/`, `runtime/`, `clients/macos/`) por ser mais simples agora e deixar o projeto 100% pronto para extração *multi-repo* quando a segunda interface (ex.: Web/VPS via Tailscale) for iniciada.
  - Manter `icons/` fora do escopo desta reestruturação e fora do versionamento.
- **Referências:** [`docs/specs/personal-assistant-core.md`](personal-assistant-core.md) · [`docs/specs/docker-runtime.md`](docker-runtime.md) · [`docs/specs/macos-native-app.md`](macos-native-app.md) · [`docs/guides/framework.md`](../guides/framework.md).
