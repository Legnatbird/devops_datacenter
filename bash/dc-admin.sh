#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$SCRIPT_DIR/lib/comun.sh"
source "$SCRIPT_DIR/lib/usuarios.sh"
source "$SCRIPT_DIR/lib/discos.sh"
source "$SCRIPT_DIR/lib/archivos.sh"
source "$SCRIPT_DIR/lib/memoria.sh"
source "$SCRIPT_DIR/lib/respaldo.sh"

opcion=""
while true; do
    mostrar_banner
    mostrar_menu
    read -r -p "Seleccione una opción [1-6]: " opcion

    case "$opcion" in
        1) mostrar_usuarios ;;
        2) mostrar_discos ;;
        3) mostrar_archivos_grandes ;;
        4) mostrar_memoria ;;
        5) hacer_respaldo ;;
        6)
            echo ""
            echo "Saliendo de la herramienta. ¡Hasta luego!"
            exit 0
            ;;
        *)
            echo ""
            echo "Opción no válida. Ingrese un número del 1 al 6."
            pausar
            ;;
    esac
done
