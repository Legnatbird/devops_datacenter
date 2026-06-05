#!/usr/bin/env bash
#
# dc-admin.sh — Lanzador unificado de las herramientas de administración de DC
# Detecta el sistema operativo y ejecuta la herramienta adecuada:
#   - Linux   → bash/dc-admin.sh
#   - Windows → powershell/dc-admin.ps1 (con PowerShell)
#

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

detectar_so() {
    local kernel
    kernel="$(uname -s 2>/dev/null || echo "")"

    case "$kernel" in
        Linux|linux)
            echo "linux"
            ;;
        MINGW*|MSYS*|CYGWIN*)
            echo "windows"
            ;;
        *)
            if [[ -n "$WINDIR" ]] || [[ -d "/mnt/c/Windows" ]]; then
                echo "windows"
            elif [ -f /proc/version ] && grep -qi microsoft /proc/version 2>/dev/null; then
                echo "linux"
            else
                echo "desconocido"
            fi
            ;;
    esac
}

so="$(detectar_so)"

case "$so" in
    linux)
        echo "[dc-admin] Sistema detectado: Linux → ejecutando herramienta Bash"
        exec bash "$SCRIPT_DIR/bash/dc-admin.sh"
        ;;
    windows)
        echo "[dc-admin] Sistema detectado: Windows → ejecutando herramienta PowerShell"
        if command -v pwsh &> /dev/null; then
            exec pwsh -NoProfile -ExecutionPolicy Bypass -File "$SCRIPT_DIR/powershell/dc-admin.ps1"
        elif command -v powershell &> /dev/null; then
            exec powershell -NoProfile -ExecutionPolicy Bypass -File "$SCRIPT_DIR/powershell/dc-admin.ps1"
        else
            echo "Error: no se encontró PowerShell (pwsh o powershell) en el PATH." >&2
            echo "Instale PowerShell 5.1+ desde https://aka.ms/PSWindows" >&2
            exit 1
        fi
        ;;
    *)
        echo "[dc-admin] Sistema no identificado. Probando con Bash..." >&2
        exec bash "$SCRIPT_DIR/bash/dc-admin.sh"
        ;;
esac
