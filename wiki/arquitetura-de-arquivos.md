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

## 2. Estrutura do Repositório

O repositório é organizado em três domínios independentes (`core/`, `runtime/` e `clients/`), preparados para evolução modular e futura separação em repositórios dedicados (*multi-repo*):

```text
aukai/
├── core/                        # Núcleo do assistente (agnóstico de container e cliente)
│   ├── assistant/               # Template canônico distribuído (AGENTS.md, soul.md, memory.md, memory/)
│   └── scripts/                 # Script não-destrutivo de inicialização (init-assistant.sh)
├── runtime/                     # Ambiente de execução isolado em container
│   ├── Dockerfile               # Imagem Linux com Antigravity CLI (agy) e usuário não-root
│   ├── .dockerignore            # Exclusões de contexto de build
│   ├── docker-compose.yml       # Orquestração padrão (name: aukai, volume nomeado único aukai-data)
│   ├── docker-compose.tailscale.yml # Overlay opcional de Sidecar Tailscale para acesso remoto privado
│   ├── entrypoint.sh            # Validação de volume, bootstrap, AGENTS.md e sincronização de runtime/skills
│   └── skills/                  # Skills específicas do ambiente de container (injetadas em .agents/skills/)
│       └── tailscale-setup/     # Guia sob demanda de acesso remoto privado com Tailscale (Sidecar)
├── clients/                     # Interfaces de cliente separadas por plataforma
│   └── macos/
│       ├── AukaiApp/            # Código-fonte do app macOS nativo (Swift + SwiftUI + SwiftTerm)
│       │   ├── Sources/AukaiCore/    # Detecção de runtime, Colima/Docker, build, login e cleanup
│       │   ├── Sources/AukaiApp/     # Interface SwiftUI e terminal PTY dedicado (SwiftTerm)
│       │   └── Tests/AukaiCoreTests/ # Testes unitários Swift Testing cobrindo os cenários do app
│       └── build-macos-app.sh   # Empacotamento standalone do dist/Aukai.app
├── tests/                       # Suítes automatizadas (core, container, macOS app e comportamentais)
└── wiki/                        # Documentação completa do projeto
```

---

[← Voltar para a Wiki](Home.md)
