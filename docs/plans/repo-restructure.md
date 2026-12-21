# Implementation Plan: Modular Repository Restructure (Multi-Repo Ready)

- **Slug:** `repo-restructure`
- **Spec:** `docs/specs/repo-restructure.md`
- **Status:** `verified`
- **Date:** `2026-12-20`
- **Owner:** `whitesnowlandme@gmail.com`

---

## 1. Engineering Overview

Reorganizar o repositório **Aukai** em três diretórios de domínio desacoplados — `core/`, `runtime/` e `clients/macos/` — preservando integralmente todos os contratos das versões `v0.1.0`, `v0.2.0` e `v1.0.0`, o volume persistente `aukai_aukai-data` e a prontidão para extração futura em repositórios separados (*multi-repo*).

### File Movement Map
- `assistant/` → `core/assistant/`
- `scripts/init-assistant.sh` → `core/scripts/init-assistant.sh`
- `Dockerfile` → `runtime/Dockerfile`
- `.dockerignore` → `runtime/.dockerignore`
- `docker-compose.yml` → `runtime/docker-compose.yml` (com `name: aukai` e `context: ..` + `dockerfile: runtime/Dockerfile`)
- `docker/entrypoint.sh` → `runtime/entrypoint.sh`
- `macos/AukaiApp/` → `clients/macos/AukaiApp/`
- `scripts/build-macos-app.sh` → `clients/macos/build-macos-app.sh`

### Critical Docker Context Detail (`BR-02`, `BR-04`)
- No repositório, `runtime/docker-compose.yml` usa `name: aukai` e `build: { context: .., dockerfile: runtime/Dockerfile }`, enquanto `runtime/Dockerfile` copia `core/assistant/`, `core/scripts/init-assistant.sh` e `runtime/entrypoint.sh`.
- No bundle standalone `dist/Aukai.app/Contents/Resources/runtime/`, `clients/macos/build-macos-app.sh` espelha essa mesma subárvore limpa (`core/assistant/`, `core/scripts/init-assistant.sh`, `runtime/Dockerfile`, `runtime/entrypoint.sh`, `runtime/docker-compose.yml`, `.dockerignore` na raiz do contexto), mantendo o `Dockerfile` 100% idêntico nos dois ambientes!

## 2. Layer Stack

| Layer | Tasks | Responsibility | Depends On |
| :--- | :--- | :--- | :--- |
| `Docs` | `TASK-04` | Atualizar `README`, `wiki/` e `CHANGELOG.md` | `TASK-03` |
| `Tests` | `TASK-03` | Atualizar suítes `tests/` e validar regressão zero | `TASK-02` |
| `Service` | `TASK-02` | Atualizar caminhos em `runtime/`, `core/` e `clients/macos/` | `TASK-01` |
| `Infra` | `TASK-01` | Mover arquivos para `core/`, `runtime/`, `clients/macos/` e atualizar `.gitignore` | `None` |

## 3. Implementation Flow

```mermaid
flowchart LR
    T1["TASK-01 (Infra)"] --> T2["TASK-02 (Service)"]
    T2 --> T3["TASK-03 (Tests)"]
    T3 --> T4["TASK-04 (Docs)"]
```

## 4. Tasks

### TASK-01 — Move Files to `core/`, `runtime/`, `clients/macos/`, and Update `.gitignore`

- **Task ID:** `TASK-01`
- **Layer:** `Infra`
- **Status:** `verified`
- **Depends On:** `None`
- **Spec Reference:** `BR-01`, `BR-03`, `BR-06`, `Scenario 1` em `docs/specs/repo-restructure.md`

**Technical Design:**
- Mover com `git mv` preservando histórico:
  - `assistant/` → `core/assistant/`
  - `scripts/init-assistant.sh` → `core/scripts/init-assistant.sh`
  - `Dockerfile`, `.dockerignore`, `docker-compose.yml`, `docker/entrypoint.sh` → `runtime/`
  - `macos/AukaiApp/` → `clients/macos/AukaiApp/`
  - `scripts/build-macos-app.sh` → `clients/macos/build-macos-app.sh`
- Remover diretórios vazios legados (`docker/`, `macos/`, `scripts/`).
- Atualizar `.gitignore` para `clients/macos/AukaiApp/.build/` e `clients/macos/AukaiApp/.swiftpm/`.

**Definition of Done (DoD):**
- [x] Estrutura raiz contém `core/`, `runtime/` e `clients/macos/` sem pastas legadas duplicadas.
- [x] `.gitignore` atualizado para o novo caminho de build do cliente macOS.

**Review Notes:**
- *(Vazio até ser revisado.)*

---

### TASK-02 — Update Internal Paths in `core/`, `runtime/`, and `clients/macos/`

- **Task ID:** `TASK-02`
- **Layer:** `Service`
- **Status:** `verified`
- **Depends On:** `TASK-01`
- **Spec Reference:** `BR-02`, `BR-03`, `BR-04`, `Scenario 3` em `docs/specs/repo-restructure.md`

**Technical Design:**
- `core/scripts/init-assistant.sh`: resolver `TEMPLATE_DIR="$CORE_ROOT/assistant"` (`SCRIPT_DIR/..`).
- `runtime/Dockerfile`: copiar `core/assistant/`, `core/scripts/init-assistant.sh` e `runtime/entrypoint.sh`.
- `runtime/docker-compose.yml`: declarar `name: aukai` e `build: { context: .., dockerfile: runtime/Dockerfile }`, mantendo volume nomeado único `aukai-data:/home/aukai` e zero `ports:`.
- `clients/macos/build-macos-app.sh`: compilar `clients/macos/AukaiApp` e empacotar em `dist/Aukai.app/Contents/Resources/runtime/` o contexto limpo (`core/assistant/`, `core/scripts/init-assistant.sh`, `runtime/Dockerfile`, `runtime/entrypoint.sh`, `runtime/docker-compose.yml`, `.dockerignore`), onde `docker-compose.yml` no bundle aponta `context: .` e `dockerfile: runtime/Dockerfile` (ou `runtime/docker-compose.yml` usa `context: ..` idêntico ao repo!).
- `clients/macos/AukaiApp/Sources/AukaiCore/RuntimeManager.swift`: resolver `docker-compose.yml` em `Contents/Resources/runtime/runtime/docker-compose.yml` (ou `Contents/Resources/runtime/docker-compose.yml`) e fallback para `<repo>/runtime/docker-compose.yml`.

**Definition of Done (DoD):**
- [x] `core/scripts/init-assistant.sh` funciona a partir da nova localização.
- [x] `runtime/docker-compose.yml` válido (`config --quiet`), com `name: aukai` e build funcional.
- [x] `clients/macos/build-macos-app.sh` compila e empacota `dist/Aukai.app` standalone funcional.

**Review Notes:**
- *(Vazio até ser revisado.)*

---

### TASK-03 — Update Verification Suites (`tests/`) and Validate Zero Regression

- **Task ID:** `TASK-03`
- **Layer:** `Tests`
- **Status:** `verified`
- **Depends On:** `TASK-02`
- **Spec Reference:** `BR-02`, `BR-04`, `Scenario 2`, `Scenario 3` em `docs/specs/repo-restructure.md`

**Technical Design:**
- Atualizar caminhos em `tests/verify-assistant.sh`, `tests/verify-container.sh`, `tests/verify-macos-app.sh` e `tests/behavior/lib/harness.sh` para `core/`, `runtime/` e `clients/macos/`.
- Executar as 3 suítes automatizadas completas (`verify-assistant.sh`, `verify-container.sh`, `verify-macos-app.sh`) garantindo 100% de aprovação.

**Definition of Done (DoD):**
- [x] `./tests/verify-assistant.sh` passa 100%.
- [x] `./tests/verify-container.sh` passa 100% (incluindo testes reais de container no Colima).
- [x] `./tests/verify-macos-app.sh` passa 100% (incluindo `swift test` e bundle standalone `dist/Aukai.app`).

**Review Notes:**
- *(Vazio até ser revisado.)*

---

### TASK-04 — Update `README.md`, `wiki/`, and `CHANGELOG.md`

- **Task ID:** `TASK-04`
- **Layer:** `Docs`
- **Status:** `verified`
- **Depends On:** `TASK-03`
- **Spec Reference:** `BR-05`, `Scenario 4` em `docs/specs/repo-restructure.md`

**Technical Design:**
- Atualizar caminhos e comandos em `README.md` e nas páginas impactadas de `wiki/` (`arquitetura-de-arquivos.md`, `app-macos.md`, `container-docker.md`, `workspace-local.md`).
- Atualizar `CHANGELOG.md` registrando a reestruturação modular (`[Unreleased]` ou `1.1.0` conforme release).

**Definition of Done (DoD):**
- [x] Todos os comandos e caminhos em `README.md` e `wiki/*.md` correspondem exatamente à nova árvore (`core/`, `runtime/`, `clients/macos/`).
- [x] `CHANGELOG.md` atualizado com a entrega de `repo-restructure`.

**Review Notes:**
- *(Vazio até ser revisado.)*

---

## 5. Verification Plan

- **Prerequisites / Environment:** `None` (além dos pré-requisitos globais do ambiente Docker/Colima e Swift Toolchain).

```bash
./tests/verify-assistant.sh
./tests/verify-container.sh
./tests/verify-macos-app.sh
```

## 6. Verification

> Auditoria independente inspecionando código, camadas, testes e cenários BDD. Tasks mudam para `verified` na aprovação; a spec transiciona para `done` na aprovação (ou `rejected` na falha).

- [x] Todos os cenários BDD em `docs/specs/repo-restructure.md` passaram.
- [x] Nenhum comportamento não intencional ou violação da spec foi introduzido.
- [x] Plano de verificação executado e aprovado.
- [x] `CHANGELOG.md` e documentação relevante atualizados.
- **Auditor Notes:** Todas as 3 suítes (`verify-assistant.sh` 34/34, `verify-container.sh` 28/28, `verify-macos-app.sh` 16/16) aprovadas com regressão zero; merge autorizado pelo proprietário.
