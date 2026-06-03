#!/bin/bash

hacer_respaldo() {
    echo ""
    echo "=== RESPALDO DE DIRECTORIO A USB ==="

    if ! command -v lsblk &> /dev/null; then
        echo "Error: el comando 'lsblk' no está disponible. No se pueden detectar dispositivos USB." >&2
        pausar
        return
    fi

    echo ""
    echo "Buscando dispositivos USB montados..."
    mapfile -t usb_dispositivos < <(
        lsblk -o NAME,TRAN,MOUNTPOINT,SIZE -n 2>/dev/null |
        awk -v OFS='\t' 'tolower($2) ~ /usb/ && $3 != "" {print $3, $1, $4}'
    )

    if [ ${#usb_dispositivos[@]} -eq 0 ]; then
        echo "No se detectaron dispositivos USB montados."
        echo "Asegúrese de que la memoria USB esté conectada y montada."
        pausar
        return
    fi

    echo ""
    echo "Dispositivos USB detectados:"
    echo "----------------------------------------"
    local i=1
    for disp in "${usb_dispositivos[@]}"; do
        local mountpoint=$(echo "$disp" | cut -f1)
        local nombre=$(echo "$disp" | cut -f2)
        local tamano=$(echo "$disp" | cut -f3)
        echo "  $i) $mountpoint  [$nombre, $tamano]"
        ((i++))
    done
    echo ""

    local destino=""
    while true; do
        read -r -p "Ingrese el punto de montaje de la USB de destino: " destino
        if [ -z "$destino" ]; then
            echo "El valor no puede estar vacío."
        elif [ ! -d "$destino" ]; then
            echo "Error: '$destino' no es un directorio accesible."
        elif [ ! -w "$destino" ]; then
            echo "Error: No tiene permisos de escritura en '$destino'."
        else
            break
        fi
    done

    local origen=""
    while true; do
        read -r -p "Ingrese la ruta completa del directorio a respaldar: " origen
        if [ -z "$origen" ]; then
            echo "El valor no puede estar vacío."
        elif [ ! -d "$origen" ]; then
            echo "Error: El directorio '$origen' no existe."
        elif [ ! -r "$origen" ]; then
            echo "Error: No tiene permisos de lectura en '$origen'."
        else
            break
        fi
    done

    local timestamp=$(date '+%Y%m%d_%H%M%S')
    local nombre_dir=$(basename "$origen")
    local carpeta_destino="${destino}/respaldo_${nombre_dir}_${timestamp}"

    echo ""
    echo "Calculando tamaño del origen..."
    local tamano_origen=$(du -sb "$origen" 2>/dev/null | cut -f1)

    local espacio_libre=$(df -B1 --output=avail "$destino" 2>/dev/null | tail -1)

    if [ -z "$espacio_libre" ]; then
        echo "No se pudo determinar el espacio libre en '$destino'."
        read -r -p "¿Desea continuar de todos modos? (s/N): " continuar
        if [[ ! "$continuar" =~ ^[sS] ]]; then
            pausar
            return
        fi
    elif [ -n "$tamano_origen" ] && [ "$tamano_origen" -gt "$espacio_libre" ]; then
        echo "Error: Espacio insuficiente en la USB."
        echo "  Tamaño del origen : $tamano_origen bytes"
        echo "  Espacio libre USB  : $espacio_libre bytes"
        pausar
        return
    fi

    echo "Copiando archivos a '$carpeta_destino'..."
    if ! mkdir -p "$carpeta_destino" 2>/dev/null; then
        echo "Error: No se pudo crear el directorio de destino."
        pausar
        return
    fi

    if command -v rsync &> /dev/null; then
        if ! rsync -a "$origen/" "$carpeta_destino/" 2>/dev/null; then
            echo "Error durante la copia con rsync."
            pausar
            return
        fi
    else
        if ! cp -rp "$origen/"* "$carpeta_destino/" 2>/dev/null; then
            echo "Error durante la copia con cp."
            pausar
            return
        fi
    fi

    echo "Generando catálogo de archivos..."
    local ruta_catalogo="${carpeta_destino}/catalogo.txt"
    {
        printf "%-40s %-80s %s\n" "Nombre" "Ruta" "Última Modificación"
        echo "--------------------------------------------------------------------------------------------------------------------------------------------------------------"
        find "$carpeta_destino" -type f -printf '%f\t%p\t%TY-%Tm-%Td %TH:%TM:%TS\n' 2>/dev/null | sort |
            while IFS=$'\t' read -r nombre ruta fecha; do
                printf "%-40s %-80s %s\n" "$nombre" "$ruta" "$fecha"
            done
    } > "$ruta_catalogo"

    echo ""
    echo "Respaldo completado exitosamente."
    echo "  Destino  : $carpeta_destino"
    echo "  Catálogo : $ruta_catalogo"
    pausar
}
