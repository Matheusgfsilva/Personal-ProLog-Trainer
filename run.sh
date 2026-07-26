#!/usr/bin/env bash
# =========================================================================
# Atalhos para o Sistema Especialista de Treinamento Físico.
#
#   ./run.sh              inicia o questionário interativo
#   ./run.sh web [PORTA]  sobe a interface web e abre o navegador
#   ./run.sh repl         abre o REPL com o sistema carregado
#   ./run.sh demo NOME    gera o programa de um perfil de exemplo
#   ./run.sh test         roda a suíte de testes
#   ./run.sh export ARQ   exporta o programa de exemplo para um arquivo
# =========================================================================
set -euo pipefail

RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MAIN="$RAIZ/src/main.pl"
TESTES="$RAIZ/tests/test_sistema.pl"

if ! command -v swipl >/dev/null 2>&1; then
    echo "SWI-Prolog não encontrado. Instale com:  brew install swi-prolog" >&2
    exit 1
fi

comando="${1:-iniciar}"

case "$comando" in
    iniciar)
        exec swipl -g iniciar -g halt "$MAIN"
        ;;
    web)
        porta="${2:-8080}"
        # O toplevel do Prolog é mantido de propósito: ele segura o processo
        # no ar e ainda permite consultar o sistema enquanto o site roda.
        # Encerre com  ?- parar_servidor.  ou Ctrl+D.
        exec swipl -g "main:web($porta)" "$MAIN"
        ;;
    repl)
        exec swipl "$MAIN"
        ;;
    demo)
        perfil="${2:-intermediario}"
        exec swipl -g "demo($perfil)" -g halt "$MAIN"
        ;;
    test|testes)
        exec swipl -g run_tests -g halt "$TESTES"
        ;;
    export|exportar)
        arquivo="${2:-programa.txt}"
        perfil="${3:-intermediario}"
        exec swipl -g "main:perfil_exemplo($perfil, P), usuario:definir_perfil(P), main:exportar('$arquivo')" \
                   -g halt "$MAIN"
        ;;
    *)
        echo "Uso: ./run.sh [iniciar|web PORTA|repl|demo NOME|test|export ARQUIVO]" >&2
        exit 1
        ;;
esac
