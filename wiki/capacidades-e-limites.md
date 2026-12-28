# Capacidades e Limites

Esta página resume o que o ecossistema **Aukai** entrega atualmente e quais limites são mantidos intencionalmente.

---

## O que o Aukai Pode Fazer

- **Manter identidade persistente (`soul.md`):** preserva nome do personagem/persona, tom de voz e diretrizes de interação entre conversas e sessões.
- **Organizar memória de longo prazo em Markdown:** cria e atualiza arquivos temáticos em `memory/[assunto].md` (`kebab-case`) indexados por `memory.md`, mantendo os arquivos limpos e legíveis por humanos.
- **Retomar contexto automaticamente:** ao limpar a conversa, abrir um novo contexto ou recriar o container, carrega `soul.md` e `memory.md` sem perder o histórico salvo.
- **Capturar memórias sem atrito:** salva informações relevantes silenciosamente e confirma de forma reativa quando você pede explicitamente para anotar algo.
- **Gerenciar memórias por linguagem natural:** permite consultar, corrigir ou remover qualquer registro da memória ou da persona apenas conversando.
- **Executar em modo terminal ou servidor ACP:** roda via workspace local (`aukai-core`), terminal em container (`aukai-runtime`) ou servidor local HTTP + WebSocket ACP (`127.0.0.1:47821`) atendendo múltiplas sessões simultâneas de [interfaces clientes](interfaces.md).

---

## O que o Aukai Não Faz (Limites Atuais)

- **Não armazena informações confidenciais:** senhas, tokens de acesso, chaves de API, chaves privadas e segredos equivalentes **nunca** são gravados em `soul.md`, `memory.md` ou `memory/*.md`.
- **Não intercepta nem armazena credenciais OAuth:** a autenticação (`agy login --no-browser` / `agy login --status`) ocorre exclusivamente pelo binário oficial do `agy` — nem o servidor ACP nem as interfaces clientes leem, armazenam ou registram tokens.
- **Não usa Antigravity SDK:** opera exclusivamente sobre o Antigravity CLI (`agy` / `agy acp`) e Antigravity Desktop.
- **Não utiliza bancos de dados externos, vector stores ou nuvem própria:** toda persistência é local em arquivos `.md`.
- **Não expõe portas públicas na internet:** o modo terminal não abre portas, e o modo servidor ACP vincula-se estritamente a `127.0.0.1` no host (com acesso remoto privado apenas via rede privada opcional como Tailscale).
- **Não é multiusuário** nem sincroniza automaticamente entre máquinas diferentes.

---

[← Voltar para a Wiki](Home.md)
