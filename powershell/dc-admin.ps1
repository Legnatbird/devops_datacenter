#Requires -Version 3.0

$ErrorActionPreference = "Stop"

$scriptPath = $PSScriptRoot
. "$scriptPath/modulos/comun.ps1"
. "$scriptPath/modulos/usuarios.ps1"
. "$scriptPath/modulos/discos.ps1"
. "$scriptPath/modulos/archivos.ps1"
. "$scriptPath/modulos/memoria.ps1"
. "$scriptPath/modulos/respaldo.ps1"

do {
    Mostrar-Banner
    Mostrar-Menu
    $opcion = Read-Host "Seleccione una opción [1-6]"

    switch ($opcion) {
        "1" { Mostrar-Usuarios }
        "2" { Mostrar-Discos }
        "3" { Mostrar-ArchivosGrandes }
        "4" { Mostrar-Memoria }
        "5" { Hacer-Respaldo }
        "6" {
            Write-Host ""
            Write-Host "Saliendo de la herramienta. ¡Hasta luego!" -ForegroundColor Cyan
            break
        }
        default {
            Write-Host ""
            Write-Host "Opción no válida. Ingrese un número del 1 al 6." -ForegroundColor Red
            Pausar
        }
    }
} while ($opcion -ne "6")
