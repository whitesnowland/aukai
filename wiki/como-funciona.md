# Como o Assistente Funciona

O **Aukai** atua como uma camada declarativa (`AGENTS.md`) sobre o ambiente oficial do Antigravity (Antigravity Desktop e Antigravity CLI), combinando identidade persistente (`soul.md`) e memória modular em arquivos Markdown (`memory.md` + `memory/[assunto].md`).

## Visão Geral da Arquitetura

```mermaid
flowchart LR
    U["Usuário"] --> M["Interface Aukai (Windows / macOS / Mobile / Web / Terminal)"]
    M -->|"ACP (WebSocket) ou PTY"| C["Runtime (aukai-runtime em Container ou Workspace Local)"]
    C --> A["Antigravity CLI (agy / agy acp) ou Desktop + AGENTS.md"]
    A --> S["soul.md (Alma e Persona)"]
    A --> I["memory.md (Índice Centralizador)"]
    I --> T["memory/[assunto].md (Memórias Temáticas)"]
```

> Para entender em detalhes como as interfaces gráficas se comunicam com o runtime, veja **[Comunicação ACP (Agent Client Protocol)](comunicacao-acp.md)**.

---

## Ciclo de Vida de uma Conversa

### 1. Inicialização de Sessão e Persistência
No início de toda conversa — incluindo após limpar o histórico, abrir uma nova conversa na mesma pasta ou recriar o container — o assistente lê obrigatoriamente `soul.md` e `memory.md` antes de formular a primeira resposta. Os arquivos temáticos em `memory/` são consultados sob demanda conforme os assuntos surgem.

### 2. Onboarding Automático Mínimo (`skeleton` → `initialized`)
Na primeira execução, `soul.md` e `memory.md` começam como esqueletos marcados com `status: skeleton` no frontmatter YAML:
- O assistente detecta automaticamente o estado de esqueleto e pergunta **apenas o nome do personagem/persona** (sem questionários longos de configuração).
- Assim que você escolhe o nome, ele grava o nome em `soul.md`, muda ambos os arquivos para `status: initialized` e passa a operar com a persona definida.
- Nas conversas seguintes, o onboarding **nunca** é repetido, salvo se você pedir explicitamente para reconfigurar a persona.

### 3. Captura Autônoma Silenciosa vs. Feedback Reativo
O Aukai distingue dois modos de gravação de memória durante o diálogo:
- **Captura autônoma silenciosa:** quando você menciona naturalmente fatos relevantes (projetos, preferências, rotina, decisões ou metas), o assistente decide sozinho o que salvar, cria ou atualiza `memory/[assunto].md` e sincroniza `memory.md` **sem interromper nem avisar** durante a conversa.
- **Feedback reativo explícito:** quando você pede diretamente para anotar ou lembrar algo (ex.: *"Anota aí que tenho dentista dia 10 de janeiro às 14h"*), o assistente persiste o registro em `memory/` e **confirma explicitamente** na resposta que anotou o pedido.

### 4. Integridade e Reparo Seguro
Caso `soul.md`, `memory.md` ou `memory/` estejam ausentes, ou caso `memory.md` aponte para um arquivo `memory/[assunto].md` removido manualmente:
- O assistente informa claramente o problema encontrado.
- Oferece opções seguras (**recriar** o arquivo ou **remover** a entrada quebrada do índice).
- Nunca inventa dados nem sobrescreve arquivos existentes sem confirmação.

---

[← Voltar para a Wiki](Home.md)
