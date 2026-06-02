#!/bin/bash

mostrar_memoria() {
    echo ""
    echo "=== MEMORIA LIBRE Y SWAP EN USO ==="

    if command -v free &> /dev/null; then
        echo ""
        echo "--- Memoria RAM ---"
        free -b 2>/dev/null | awk 'NR==2 {
            total=$2; used=$3; free=$4;
            if (total > 0) pct = (used/total)*100; else pct = 0;
            printf "%-20s %s\n", "Total (bytes)", total;
            printf "%-20s %s\n", "Usado (bytes)", used;
            printf "%-20s %s\n", "Libre (bytes)", free;
            printf "%-20s %.2f\n", "% Uso", pct;
        }'

        echo ""
        echo "--- Memoria Swap ---"
        free -b 2>/dev/null | awk 'NR==3 {
            total=$2; used=$3; free=$4;
            if (total > 0) pct = (used/total)*100; else pct = 0;
            printf "%-20s %s\n", "Total (bytes)", total;
            printf "%-20s %s\n", "Usado (bytes)", used;
            printf "%-20s %s\n", "Libre (bytes)", free;
            printf "%-20s %.2f\n", "% Uso", pct;
        }'
    else
        echo "Error: el comando 'free' no está disponible."
    fi

    pausar
}
