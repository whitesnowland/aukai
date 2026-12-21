# Capacidades e Limites (`v1.0.0`)

Esta página resume o que o Aukai entrega hoje e quais limites são mantidos intencionalmente nesta versão.

---

## O que o Aukai Pode Fazer

- **Manter identidade persistente (`soul.md`):** preserva nome do personagem/persona, tom de voz e diretrizes de interação entre conversas e sessões.
- **Organizar memória de longo prazo em Markdown:** cria e atualiza arquivos temáticos em `memory/[assunto].md` (`kebab-case`) indexados por `memory.md`, mantendo os arquivos limpos e legíveis por humanos.
- **Retomar contexto automaticamente:** ao limpar a conversa, abrir um novo contexto ou recriar o container, carrega `soul.md` e `memory.md` sem perder o histórico salvo.
- **Capturar memórias sem atrito:** salva informações relevantes silenciosamente e confirma de forma reativa quando você pede explicitamente para anotar algo.
- **Gerenciar memórias por linguagem natural:** permite consultar, corrigir ou remover qualquer registro da memória ou da persona apenas conversando.
- **Executar de forma isolada ou local:** roda via qualquer [interface cliente do Aukai](interfaces.md), container Docker/Colima (`aukai-runtime`) com volume persistente (`aukai-data`) ou workspace local (`aukai-core`) no Antigravity Desktop/CLI.

---

## O que o Aukai Não Faz (Limites Atuais)

- **Não armazena informações confidenciais:** senhas, tokens de acesso, chaves de API, chaves privadas e segredos equivalentes **nunca** são gravados em `soul.md`, `memory.md` ou `memory/*.md`.
- **Não intercepta nem armazena credenciais OAuth:** a autenticação (`agy login --no-browser`) ocorre diretamente no processo oficial do `agy` dentro do terminal dedicado — o app macOS nunca lê, captura ou faz proxy de tokens.
- **Não usa Antigravity SDK:** opera exclusivamente como wrap declarativo nativo sobre o Antigravity CLI/Desktop.
- **Não utiliza bancos de dados externos, vector stores ou nuvem própria:** toda persistência é local em arquivos `.md`.
- **Não expõe portas web ou API HTTP:** o container funciona estritamente via terminal, sem abrir portas de rede.
- **Não possui interface gráfica de chat própria nem acesso remoto na `v1.0.0`:** o `Aukai.app` abre um terminal PTY nativo dedicado conectado ao container; evoluções de interface/ACP ficam para versões futuras.
- **Não é multiusuário** nem sincroniza automaticamente entre máquinas diferentes.

---

[← Voltar para a Wiki](Home.md)
