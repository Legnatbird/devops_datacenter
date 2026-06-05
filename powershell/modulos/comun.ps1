function Mostrar-Banner {
    Clear-Host
    $fecha = Get-Date -Format 'yyyy-MM-dd'
    $hora  = Get-Date -Format 'HH:mm:ss'
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host "   HERRAMIENTA DE ADMINISTRACIÓN DE DC      " -ForegroundColor Yellow
    Write-Host "   Fecha: $fecha   Hora: $hora" -ForegroundColor Yellow
    Write-Host "   Plataforma: Windows (PowerShell)" -ForegroundColor DarkGray
    Write-Host "============================================" -ForegroundColor Cyan
}

function Mostrar-Menu {
    Write-Host ""
    Write-Host "1. Usuarios y su último ingreso"
    Write-Host "2. Discos y filesystems conectados"
    Write-Host "3. Los 10 archivos más grandes de un disco"
    Write-Host "4. Memoria libre y swap en uso"
    Write-Host "5. Respaldo de directorio a USB"
    Write-Host "6. Salir"
    Write-Host ""
}

function Pausar {
    Write-Host ""
    Write-Host "Presione Enter para continuar..." -ForegroundColor DarkGray
    Read-Host | Out-Null
}
