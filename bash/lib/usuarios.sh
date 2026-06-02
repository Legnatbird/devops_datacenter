#!/bin/bash

mostrar_usuarios() {
    echo ""
    echo "=== USUARIOS Y ÚLTIMO INGRESO ==="
    printf "%-25s %s\n" "Usuario" "Último Ingreso"
    printf "%-25s %s\n" "-------------------------" "------------------------------"

    while IFS=: read -r usuario _ uid _ _ _ shell; do
        if [ "$uid" -lt 1000 ] && [ "$uid" -ne 0 ]; then
            continue
        fi
        if [ "$shell" = "/sbin/nologin" ] || [ "$shell" = "/bin/false" ] || [ "$shell" = "/usr/sbin/nologin" ]; then
            continue
        fi

        entrada=$(lastlog -u "$usuario" 2>/dev/null | tail -1)
        if echo "$entrada" | grep -q "Never logged in"; then
            ultimo="Nunca"
        elif [ -z "$entrada" ]; then
            ultimo="Nunca"
        else
            ultimo=$(echo "$entrada" | awk '{for(i=3;i<=NF;i++) printf "%s ", $i; print ""}' | sed 's/ *$//')
            if [ -z "$ultimo" ]; then
                ultimo="Nunca"
            fi
        fi

        printf "%-25s %s\n" "$usuario" "$ultimo"
    done < /etc/passwd

    pausar
}
