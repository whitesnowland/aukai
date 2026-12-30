# Comunicação ACP (Agent Client Protocol)

Para permitir que interfaces clientes nativas (Windows, macOS, mobile ou web) conversem com o **Aukai** rodando dentro do `aukai-runtime` sem depender de um terminal PTY acoplado, o runtime oferece um **modo servidor ACP** leve sobre **HTTP + WebSocket**.

---

## 1. Arquitetura em Camadas

O transporte combina **JSON-RPC 2.0** (envelope do protocolo ACP) com **Markdown** (conteúdo textual gerado pelo assistente dentro dos eventos de resposta):

```mermaid
flowchart LR
    UI["Interface Nativa\n(Windows / macOS / Web / Mobile)"] <-->|"HTTP (/health, /files, /auth/login/*)\nWebSocket (/acp — JSON-RPC 2.0)"| SRV["aukai-runtime\n(aukai-server em 127.0.0.1:47821)"]
    SRV <-->|"stdio (1 linha JSON por mensagem)"| AGY["agy acp --stdio\n(--dangerously-skip-permissions)"]
    AGY <--> FILES["/home/aukai/assistant/\n(AGENTS.md, soul.md, memory.md, memory/)"]
```

- **Papel do `aukai-runtime`:** atuar como ponte transparente entre WebSocket e o processo oficial `agy acp --stdio`, sem reimplementar lógica de agente nem usar o Antigravity SDK.
- **Papel da interface cliente:** descobrir o runtime, conduzir o login oficial quando necessário, abrir uma sessão WebSocket `/acp`, interpretar os eventos JSON-RPC do ACP e renderizar o conteúdo na tela com componentes nativos da plataforma.

---

## 2. Endpoints HTTP de Descoberta e Login Oficial

O modo servidor vincula-se localmente apenas a **`127.0.0.1:47821`** (configurável via `AUKAI_PORT`, nunca `0.0.0.0` no host):

| Método e Rota | Função |
| :--- | :--- |
| `GET /health` | Retorna identificação (`service: "aukai-runtime"`), `status: "ok"`, `version`, `protocol: "acp"`, `acp_path: "/acp"`, `files_path: "/files"`, `authenticated` (`true` \| `false`) e `active_sessions`. |
| `GET /files?path=<caminho>` | Leitura segura somente leitura de arquivos textuais UTF-8 confinados a `/home/aukai/assistant` (limite `1 MiB`, bloqueio `403` para travessias/symlinks externos e rejeição `415` para binários). |
| `POST /auth/login/start` | Inicia o fluxo oficial `agy login --no-browser` no container e devolve a URL oficial de login para a interface abrir no navegador padrão do usuário. |
| `POST /auth/login/code` | Encaminha o código de autorização informado pelo usuário diretamente ao `stdin` do processo oficial `agy` em andamento e confirma via `agy login --status`. |
| `GET /auth/login/status` | Consulta se há login pendente e o estado atual de autenticação. |
| `POST /auth/login/cancel` | Cancela de forma limpa um fluxo de login em andamento. |

> **Conformidade e privacidade:** o estado `authenticated` é obtido exclusivamente pelo código de saída de `agy login --status` (`0` = autenticado). O servidor e as interfaces **nunca** armazenam, registram em log nem expõem códigos de autorização ou tokens OAuth.

---

## 3. Ciclo de Vida de uma Conversa sobre WebSocket (`ws://.../acp`)

Cada interface conectada em `ws://127.0.0.1:47821/acp` recebe um processo isolado `agy acp --stdio --dangerously-skip-permissions` executando em `/home/aukai/assistant`:

### Passo 1 — Handshake (`initialize`)
A interface anuncia seu nome, versão e versão do protocolo:
```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "method": "initialize",
  "params": {
    "protocolVersion": 1,
    "clientInfo": { "name": "aukai-windows", "version": "0.2.0" }
  }
}
```

### Passo 2 — Criação da Sessão (`session/new`)
A interface abre uma sessão no diretório do assistente e recebe um `sessionId`:
```json
{
  "jsonrpc": "2.0",
  "id": 2,
  "method": "session/new",
  "params": {
    "cwd": "/home/aukai/assistant",
    "mcpServers": []
  }
}
```

### Passo 3 — Envio de Mensagem (`session/prompt`)
A interface envia o texto do usuário (o protocolo ACP também prevê blocos de mídia/recursos quando suportados pela interface):
```json
{
  "jsonrpc": "2.0",
  "id": 3,
  "method": "session/prompt",
  "params": {
    "sessionId": "<session-id>",
    "prompt": [{ "type": "text", "text": "Olá, Kael! Quais projetos estão ativos?" }]
  }
}
```

### Passo 4 — Streaming de Resposta (`session/update`)
Enquanto o assistente processa e escreve a resposta, o `agy acp` emite notificações JSON-RPC `session/update` diferenciadas pelo campo `params.update.sessionUpdate`:

| Tipo (`sessionUpdate`) | Significado | Uso pela Interface |
| :--- | :--- | :--- |
| `agent_message_chunk` | Trecho incremental de texto em **Markdown** da resposta visível ao usuário. | Concatenado em tempo real e renderizado como texto formatado no chat. |
| `agent_thought_chunk` | Raciocínio interno do modelo. | Filtrado/ignorado pela interface para não vazar na resposta visível. |
| `tool_call` / `tool_call_update` | Eventos estruturados de ferramentas executadas pelo agente (leitura/edição de memória, comandos, status). | Opcional: pode ser exibido como indicador discreto de atividade ou ignorado em clientes minimalistas. |
| `plan` | Lista estruturada de etapas planejadas pelo agente. | Opcional: renderização de progresso quando suportada pela interface. |
| `available_commands_update` | Comandos `/` disponíveis na sessão. | Opcional: autocompletar/atalhos na interface. |

Exemplo de notificação `agent_message_chunk`:
```json
{
  "jsonrpc": "2.0",
  "method": "session/update",
  "params": {
    "update": {
      "sessionUpdate": "agent_message_chunk",
      "content": { "type": "text", "text": "Olá! Consultei sua memória de **projetos**..." }
    }
  }
}
```

### Passo 5 — Encerramento do Turno e Cancelamento
- Ao concluir a resposta, o agente responde ao `id` de `session/prompt` com `{ "stopReason": "end_turn" }`.
- O cliente pode interromper um turno em andamento enviando a notificação `session/cancel`.
- Ao desconectar o WebSocket, o `aukai-runtime` encerra imediatamente o processo `agy acp` daquela sessão sem afetar outros clientes conectados simultaneamente (`active_sessions` é atualizado automaticamente).

---

## 4. Tratamento de Erros e Isolamento

- **Não autenticado:** tentar abrir `/acp` antes do login retorna erro JSON-RPC `-32001` e fecha a conexão com código `4401`, sem derrubar o servidor.
- **JSON malformado:** mensagens inválidas retornam erro JSON-RPC `-32700` preservando a sessão ativa.
- **Limites de frame:** cada mensagem WebSocket e linha ACP respeita limite máximo de `4 MiB`, evitando consumo ilimitado de memória.
- **Encerramento gracioso:** sinais `SIGTERM` / `SIGINT` fecham conexões WebSocket e encerram processos filhos preservando `soul.md`, `memory.md` e `memory/`.

---

[← Voltar para a Wiki](Home.md)
