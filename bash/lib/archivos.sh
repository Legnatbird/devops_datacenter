#!/bin/bash

mostrar_archivos_grandes() {
    echo ""
    echo "=== LOS 10 ARCHIVOS MÁS GRANDES ==="

    if ! command -v find &> /dev/null; then
        echo "Error: el comando 'find' no está disponible." >&2
        pausar
        return
    fi

    read -r -p "Ingrese la ruta del disco o filesystem a analizar: " ruta

    if [ -z "$ruta" ]; then
        echo "Error: Debe ingresar una ruta válida."
        pausar
        return
    fi

    ruta=$(realpath "$ruta" 2>/dev/null || echo "$ruta")

    if [ ! -d "$ruta" ]; then
        echo "Error: La ruta '$ruta' no existe o no es un directorio."
        pausar
        return
    fi

    echo ""
    echo "Buscando archivos en '$ruta' (esto puede tardar)..."

    resultados=$(find "$ruta" -type f -printf '%s\t%p\n' 2>/dev/null | sort -rn | head -10)

    if [ -z "$resultados" ]; then
        echo "No se encontraron archivos en '$ruta'."
    else
        echo ""
        printf "%-20s %s\n" "Tamaño (bytes)" "Ruta completa"
        printf "%-20s %s\n" "--------------------" "----------------------------------------"
        echo "$resultados" | while IFS=$'\t' read -r tamano archivo; do
            printf "%-20s %s\n" "$tamano" "$archivo"
        done
    fi

    pausar
}
