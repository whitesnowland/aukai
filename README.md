# Aukai

Assistente de IA pessoal projetado como um **wrap nativo do ambiente Antigravity** (Antigravity Desktop e Antigravity CLI), capaz de manter identidade própria e memória persistente em arquivos Markdown (`.md`) ao longo de uma conversa contínua e entre diferentes sessões.

---

## Conceitos Principais

O funcionamento do Aukai gira em torno de uma estrutura simples de arquivos Markdown e de um fluxo automático de personalização:

1. **`soul.md` (Alma e Persona)**
   Define a identidade do assistente: nome do personagem/persona, personalidade, tom de voz, valores e preferências de comunicação.
2. **`memory.md` (Índice Centralizador de Memória)**
   Fica na raiz do assistente e atua como o mapa central da memória. Conforme a conversa evolui, informações relevantes sobre o usuário são organizadas em múltiplos arquivos `.md` temáticos dentro da subpasta `memory/`, e o `memory.md` mantém as referências centralizadas para cada assunto.
3. **Onboarding Automático de Persona**
   O projeto parte de arquivos-esqueleto para `soul.md` e `memory.md`. Ao ler esses esqueletos pela primeira vez, o assistente inicia automaticamente uma instrução interativa perguntando o nome do personagem/persona para configurar a base inicial do assistente.
4. **Memória Contínua e Persistência entre Contextos**
   Durante a conversa, o assistente identifica informações relevantes compartilhadas pelo usuário e as registra ou atualiza silenciosamente nos arquivos `.md` adequados (confirmando explicitamente quando o usuário pedir para anotar algo). Ao limpar a conversa ou iniciar um novo contexto indicando a pasta do assistente, ele recarrega `soul.md` e `memory.md` para retomar sua identidade e memória.

---

## Estrutura do Assistente

```text
<pasta-do-assistente>/
├── AGENTS.md                # Wrap nativo carregado pelo Antigravity Desktop e CLI
├── soul.md                  # Alma, nome e persona do assistente
├── memory.md                # Índice centralizador de referências por assunto
└── memory/                  # Subpasta de memória persistente
    └── [assunto].md         # Arquivos temáticos de memória gerados ao longo do tempo
```

---

## Como Usar

### 1. Inicialize a pasta do seu assistente

```bash
./scripts/init-assistant.sh ~/meu-assistente
```

O script cria a estrutura canônica (`AGENTS.md`, `soul.md`, `memory.md` e `memory/`) sem sobrescrever arquivos já existentes.

### 2. Abra no Antigravity Desktop ou Antigravity CLI

- **Antigravity Desktop:** abra `~/meu-assistente` como workspace e inicie uma conversa.
- **Antigravity CLI:**
  ```bash
  cd ~/meu-assistente
  agy
  ```

Na primeira interação, o assistente detectará os esqueletos iniciais e perguntará apenas o **nome do personagem/persona**.

### 3. Retome em um novo contexto

Ao limpar a conversa ou abrir uma nova sessão, basta abrir novamente a pasta `~/meu-assistente` (ou indicá-la ao iniciar a conversa). O assistente recarregará `soul.md` e `memory.md` automaticamente, mantendo a persona e o histórico acumulado sem repetir o onboarding.

### 4. Atualize apenas as regras no futuro

Para atualizar `AGENTS.md` com melhorias futuras do Aukai preservando sua persona (`soul.md`) e memórias (`memory.md` e `memory/`):

```bash
./scripts/init-assistant.sh --update-rules ~/meu-assistente
```
