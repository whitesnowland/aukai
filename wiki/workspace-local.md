# Instalação via Workspace Local (Antigravity Desktop e CLI)

Se preferir rodar o Aukai diretamente na sua máquina sem container, você pode inicializar uma pasta local e abri-la no **Antigravity Desktop** ou no **Antigravity CLI (`agy`)**.

---

## Passo a Passo

### 1. Inicialize a pasta do assistente

Na raiz do repositório **`aukai-core`**:

```bash
./scripts/init-assistant.sh ~/meu-assistente
```

O script é **não-destrutivo**: cria a estrutura canônica (`AGENTS.md`, `soul.md`, `memory.md` e `memory/`) sem sobrescrever arquivos já existentes.

### 2. Abra no Antigravity Desktop ou Antigravity CLI

- **Antigravity Desktop:** abra `~/meu-assistente` como projeto/workspace e inicie uma conversa.
- **Antigravity CLI:**
  ```bash
  cd ~/meu-assistente
  agy
  ```

Na primeira interação, o assistente detectará os arquivos-esqueleto (`status: skeleton`) e perguntará apenas o **nome do personagem/persona**.

### 3. Retome em um novo contexto

Ao limpar a conversa ou abrir uma nova sessão, basta abrir novamente a pasta `~/meu-assistente`. O assistente recarregará `soul.md` e `memory.md` automaticamente, mantendo a persona e todo o histórico acumulado sem repetir o onboarding.

### 4. Atualize apenas as regras no futuro

Para atualizar `AGENTS.md` com melhorias de versões futuras do Aukai preservando `soul.md`, `memory.md` e `memory/`:

```bash
./scripts/init-assistant.sh --update-rules ~/meu-assistente
```

---

[← Voltar para a Wiki](Home.md)
