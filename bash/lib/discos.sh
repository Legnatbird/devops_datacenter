#!/bin/bash

mostrar_discos() {
    echo ""
    echo "=== DISCOS Y FILESYSTEMS CONECTADOS ==="

    if ! command -v df &> /dev/null; then
        echo "Error: el comando 'df' no está disponible." >&2
        pausar
        return
    fi

    echo ""
    printf "%-30s %-20s %-20s %-20s\n" "Filesystem" "Tamaño (bytes)" "Usado (bytes)" "Libre (bytes)"
    printf "%-30s %-20s %-20s %-20s\n" "------------------------------" "--------------------" "--------------------" "--------------------"

    df -B1 --local -x tmpfs -x devtmpfs -x squashfs -x overlay 2>/dev/null | tail -n +2 | while read -r fs size used avail _ mount; do
        printf "%-30s %-20s %-20s %-20s\n" "$mount" "$size" "$used" "$avail"
    done

    pausar
}
