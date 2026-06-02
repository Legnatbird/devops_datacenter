function Mostrar-ArchivosGrandes {
    Write-Host ""
    Write-Host "=== LOS 10 ARCHIVOS MÁS GRANDES ===" -ForegroundColor Green

    $ruta = Read-Host "Ingrese la ruta del disco o filesystem a analizar"

    if ([string]::IsNullOrWhiteSpace($ruta)) {
        Write-Host "Error: Debe ingresar una ruta válida." -ForegroundColor Red
        Pausar
        return
    }

    if (-not (Test-Path -LiteralPath $ruta)) {
        Write-Host "Error: La ruta '$ruta' no existe." -ForegroundColor Red
        Pausar
        return
    }

    Write-Host "Buscando archivos en '$ruta' (esto puede tardar)..." -ForegroundColor Yellow

    $archivos = Get-ChildItem -LiteralPath $ruta -File -Recurse -ErrorAction SilentlyContinue |
        Sort-Object Length -Descending |
        Select-Object -First 10 |
        Select-Object @{ N = 'Tamaño (bytes)'; E = { $_.Length } },
            @{ N = 'Ruta completa'; E = { $_.FullName } }

    if (-not $archivos) {
        Write-Host "No se encontraron archivos en '$ruta'." -ForegroundColor Yellow
    } else {
        $archivos | Format-Table -AutoSize -Wrap
    }

    Pausar
}
