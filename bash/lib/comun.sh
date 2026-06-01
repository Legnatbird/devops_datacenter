#!/bin/bash

mostrar_banner() {
    clear
    echo "============================================"
    echo "   HERRAMIENTA DE ADMINISTRACIÓN DE DC      "
    printf "   Fecha: %s   Hora: %s\n" "$(date '+%Y-%m-%d')" "$(date '+%H:%M:%S')"
    echo "============================================"
}

mostrar_menu() {
    echo ""
    echo "1. Usuarios y su último ingreso"
    echo "2. Discos y filesystems conectados"
    echo "3. Los 10 archivos más grandes de un disco"
    echo "4. Memoria libre y swap en uso"
    echo "5. Respaldo de directorio a USB"
    echo "6. Salir"
    echo ""
}

pausar() {
    echo ""
    read -r -p "Presione Enter para continuar..."
}

seleccionar_ruta() {
    local mensaje="$1"
    local valor=""
    while true; do
        read -r -p "$mensaje: " valor
        if [ -z "$valor" ]; then
            echo "El valor no puede estar vacío." >&2
        else
            echo "$valor"
            return 0
        fi
    done
}
