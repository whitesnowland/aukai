# Arquitetura de Arquivos

A persistência do Aukai foi projetada para ser simples, modular e 100% legível por humanos, usando apenas arquivos Markdown (`.md`).

---

## 1. Estrutura da Pasta do Assistente

```text
<pasta-do-assistente>/
├── AGENTS.md                # Wrap comportamental sempre ativo (Antigravity Desktop e CLI)
├── soul.md                  # Alma, nome do personagem/persona e diretrizes de comportamento
├── memory.md                # Índice centralizador de referências por assunto
└── memory/                  # Subpasta de arquivos temáticos de memória
    └── [assunto].md         # Ex.: projetos.md, preferencias.md, compromissos.md (kebab-case)
```

### Papel de cada arquivo

| Arquivo / Pasta | Papel | Comportamento em atualizações |
| :--- | :--- | :--- |
| `AGENTS.md` | Define o comportamento completo do assistente (onboarding, memória, privacidade, reparo). Mantido abaixo do limite de `24 KB` do Antigravity para carregamento integral. | Atualizado automaticamente no container ou via `--update-rules` no workspace local. |
| `soul.md` | Guarda a identidade do assistente. Usa frontmatter `status: skeleton` inicialmente e muda para `status: initialized` após definir `name`. | **Nunca sobrescrito** por atualizações. |
| `memory.md` | Índice centralizador puro (tabela com `Assunto`, `Arquivo`, `Descrição`, `Última Atualização`). Não armazena notas detalhadas diretamente. | **Nunca sobrescrito** por atualizações. |
| `memory/[assunto].md` | Conteúdo detalhado de cada assunto, nomeado em `kebab-case`. Todo arquivo criado aqui é registrado em `memory.md` na mesma operação (zero arquivos órfãos). | **Nunca sobrescrito** por atualizações. |

---

## 2. Organização Multi-Repo do Ecossistema

O ecossistema **Aukai** é dividido em **4 repositórios independentes**, cada um com ciclo de versionamento próprio:

```text
whitesnowland/
├── aukai/                       # Repositório Hub (documentação central, wiki/, Stoat Framework v2.0.0 e releases)
│   ├── README.md
│   ├── wiki/
│   └── docs/                    # Stoat Framework (guides/, templates/, examples/, specs/, plans/)
│
├── aukai-core/                  # Núcleo agnóstico do assistente (funciona local sem container)
│   ├── assistant/               # Template canônico (AGENTS.md, soul.md, memory.md, memory/)
│   ├── scripts/                 # Script não-destrutivo de inicialização (init-assistant.sh)
│   ├── tests/                   # Suíte estática (verify-assistant.sh) e comportamental (behavior/)
│   └── docs/
│
├── aukai-runtime/               # Ambiente de execução isolado em container Docker
│   ├── Dockerfile               # Imagem Linux não-root com agy (consome aukai-core via ARG AUKAI_CORE_REF)
│   ├── .dockerignore
│   ├── docker-compose.yml       # Orquestração padrão (name: aukai, volume aukai-data)
│   ├── docker-compose.tailscale.yml # Overlay opcional de Sidecar Tailscale
│   ├── entrypoint.sh            # Validação de volume, bootstrap, AGENTS.md e sync de skills/
│   ├── skills/                  # Skills de ambiente (ex.: tailscale-setup/SKILL.md)
│   ├── tests/                   # Suíte de container (verify-container.sh)
│   └── docs/
│
└── aukai-macos/                 # Cliente nativo macOS (em construção — base v1.0.0 Swift + SwiftUI + SwiftTerm)
    ├── AukaiApp/                # Pacote SwiftPM (AukaiCore, AukaiApp, AukaiCoreTests)
    ├── build-macos-app.sh       # Empacotamento standalone do Aukai.app
    ├── tests/                   # Suíte do app macOS (verify-macos-app.sh)
    └── docs/
```

---

[← Voltar para a Wiki](Home.md)
