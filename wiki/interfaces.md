# Interfaces Clientes (Agnósticas e Modulares)

O **Aukai** foi projetado para que qualquer interface cliente — seja desktop (macOS, Windows, Linux), mobile (iOS, Android) ou web — compartilhe o **mesmo modelo funcional e contrato de operação**, desacoplado do núcleo (`aukai-core`) e do ambiente de execução (`aukai-runtime`).

---

## Princípio de Design

Independentemente da plataforma ou tecnologia da interface, **todas as interfaces do Aukai possuem as mesmas responsabilidades e capacidades**:

1. **Zero configuração manual para o usuário final:**
   - O usuário apenas abre o aplicativo/interface e começa a usar o assistente.
2. **Descoberta automática de `aukai-runtime`:**
   - Ao iniciar, a interface procura um `aukai-runtime` já disponível — seja rodando **localmente na própria máquina** ou acessível na **rede privada (Tailscale)**.
   - Se encontrar um runtime ativo, conecta-se diretamente a ele.
   - Se **nenhum** runtime estiver disponível (em plataformas que suportam execução local), a própria interface provisiona e inicia o runtime automaticamente.
3. **Autenticação segura e transparente:**
   - A interface **nunca** intercepta, captura ou armazena tokens OAuth ou credenciais do usuário; toda autenticação ocorre diretamente pelo fluxo oficial do `agy` no runtime.
4. **Ciclo de vida limpo da sessão:**
   - Indicador claro do estado da conexão/runtime.
   - Controles consistentes para **reiniciar sessão** e **atualizar o assistente/runtime** sem tocar em `soul.md`, `memory.md` ou `memory/`.
   - Encerramento gracioso sem deixar processos ou containers órfãos.
5. **Persistência desacoplada da interface:**
   - Toda identidade (`soul.md`) e memória (`memory.md` + `memory/`) vive no `aukai-runtime` (ou no workspace local), nunca presa a uma interface específica. Trocar de dispositivo ou interface preserva 100% do histórico e da persona.

---

## Arquitetura de Conexão

```mermaid
flowchart LR
    I["Qualquer Interface Aukai\n(macOS, Mobile, Web, CLI)"] --> D{"Runtime disponível?\n(Local ou Tailscale)"}
    D -- Sim --> R["Conecta ao aukai-runtime existente"]
    D -- Não --> P["Provisiona aukai-runtime local"]
    P --> R
    R --> C["aukai-core (AGENTS.md + soul.md + memory/)"]
```

> Veja o contrato técnico completo da ponte HTTP + WebSocket em **[Comunicação ACP](comunicacao-acp.md)**.

---

## Implementações de Interface

Cada plataforma mantém seu próprio repositório dedicado para evoluir de forma independente seguindo este mesmo contrato:

| Interface | Repositório / Pasta | Versão / Status |
| :--- | :--- | :--- |
| **Windows Nativo (`Aukai.exe`)** | [`whitesnowland/aukai-windows`](https://github.com/whitesnowland/aukai-windows) | `v0.5.0` *(WinUI 3 + .NET 8 + Windows App SDK 1.7, onboarding guiado WSL/Docker, conversa contínua ACP e renderização completa de Markdown com tabelas, syntax highlighting e links seguros, pronto para MSIX/Store)* |
| **macOS Nativo (`Aukai.app`)** | [`whitesnowland/aukai-macos`](https://github.com/whitesnowland/aukai-macos) | `1.0.0` *(base Swift + SwiftUI + SwiftTerm; evolução ACP em preparação)* |
| **Futuras interfaces (Web, iOS, Android, etc.)** | `whitesnowland/aukai-*` | Planejado *(mesmo contrato modular sobre `aukai-runtime`)* |

---

[← Voltar para a Wiki](Home.md)
