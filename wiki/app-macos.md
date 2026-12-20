# App macOS Nativo (`Aukai.app`)

O **Aukai.app** é um aplicativo nativo para macOS (macOS 13+, Apple Silicon e Intel) construído em **Swift + SwiftUI + SwiftTerm**. Ele abre uma janela nativa com **terminal PTY dedicado** conectado diretamente ao container isolado do assistente.

---

## Download ou Compilação Local

### Baixar versão empacotada
- Baixe a release mais recente em: [GitHub Releases (`v1.0.0`)](https://github.com/whitesnowland/aukai/releases/latest)

### Compilar localmente (bundle standalone)
```bash
./clients/macos/build-macos-app.sh
open dist/Aukai.app
```

O bundle gerado em `dist/Aukai.app` é **standalone**: embute a subárvore limpa de `core/` (`assistant/` e `scripts/init-assistant.sh`) e `runtime/` (`Dockerfile`, `.dockerignore`, `docker-compose.yml`, `docker-compose.tailscale.yml`, `entrypoint.sh` e `skills/`) dentro de `Aukai.app/Contents/Resources/runtime/`, podendo ser movido para `/Applications` sem depender do repositório clonado.

---

## O que Acontece na Primeira Execução

1. **Detecção de runtime de container:**
   - Verifica se já existe um runtime compatível com Docker ativo (priorizando **Colima** em `/opt/homebrew/bin`, além de suportar OrbStack e Docker Desktop).
   - Se **nenhum** runtime estiver instalado, instala automaticamente **`colima`**, **`docker`** e **`docker-compose`** via Homebrew e inicia o daemon (`colima start`).
   - Suporta automaticamente tanto o plugin `docker compose` quanto o binário standalone `docker-compose` do Homebrew.
2. **Build automático da imagem:**
   - Verifica se `aukai:latest` existe localmente; caso não exista, executa o build automaticamente exibindo progresso na tela.
3. **Detecção automática de login:**
   - Verifica de forma não-intrusiva se o volume `aukai-data` já possui sessão autenticada do `agy` (sem ler nem armazenar tokens).
   - Se ainda não estiver autenticado, inicia automaticamente `agy login --no-browser` no terminal dedicado e segue para o `agy` assim que o login concluir.
4. **Aberturas seguintes:**
   - Pula instalação e build, entrando diretamente no assistente com persona, memórias e login preservados.

---

## Controles da Janela e Encerramento

- **Indicador de status:** mostra o runtime ativo (ex.: `Pronto (Colima)`).
- **Reiniciar Sessão:** encerra o container atual de forma limpa e inicia uma nova sessão preservando `soul.md` e `memory/`.
- **Atualizar Imagem:** reconstrói `aukai:latest` (`--no-cache`) aplicando novas regras de `AGENTS.md` sem tocar na persona nem nas memórias.
- **Fechar aplicativo (`⌘Q`):** finaliza graciosamente o processo PTY e remove o container da sessão (`--rm` + `docker rm -f`), sem deixar containers órfãos.

---

[← Voltar para a Wiki](Home.md)
