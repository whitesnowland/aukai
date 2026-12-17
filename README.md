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
├── soul.md                  # Alma, nome e persona do assistente
├── memory.md                # Índice centralizador de referências por assunto
└── memory/                  # Subpasta de memória persistente
    └── [assunto].md         # Arquivos temáticos de memória gerados ao longo do tempo
```
