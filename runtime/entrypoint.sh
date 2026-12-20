#!/usr/bin/env sh
set -eu

AUKAI_DATA_DIR="${AUKAI_DATA_DIR:-/home/aukai/assistant}"
AUKAI_INIT_SCRIPT="${AUKAI_INIT_SCRIPT:-/opt/aukai/scripts/init-assistant.sh}"

fail() {
  printf 'Erro (aukai-entrypoint): %s\n' "$1" >&2
  exit 1
}

validate_environment() {
  if [ ! -x "$AUKAI_INIT_SCRIPT" ]; then
    fail "script de inicializacao nao encontrado ou sem permissao de execucao: $AUKAI_INIT_SCRIPT"
  fi

  if [ -e "$AUKAI_DATA_DIR" ] && [ ! -d "$AUKAI_DATA_DIR" ]; then
    fail "caminho do volume nao e um diretorio: $AUKAI_DATA_DIR"
  fi

  if ! mkdir -p "$AUKAI_DATA_DIR" 2>/dev/null; then
    fail "nao foi possivel criar o diretorio do assistente (verifique permissoes do volume): $AUKAI_DATA_DIR"
  fi

  probe_file="$AUKAI_DATA_DIR/.aukai-write-check.$$"
  if ! (: > "$probe_file") 2>/dev/null; then
    fail "diretorio do volume nao possui permissao de escrita: $AUKAI_DATA_DIR"
  fi
  rm -f "$probe_file"

  if [ -e "$AUKAI_DATA_DIR/memory" ] && [ ! -d "$AUKAI_DATA_DIR/memory" ]; then
    fail "conflito estrutural: '$AUKAI_DATA_DIR/memory' existe como arquivo, mas deve ser um diretorio"
  fi
}

main() {
  validate_environment

  "$AUKAI_INIT_SCRIPT" --update-rules "$AUKAI_DATA_DIR" >/dev/null

  cd "$AUKAI_DATA_DIR"

  if [ $# -eq 0 ]; then
    exec agy
  fi

  exec "$@"
}

main "$@"
