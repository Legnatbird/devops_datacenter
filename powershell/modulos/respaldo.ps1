function Hacer-Respaldo {
    Write-Host ""
    Write-Host "=== RESPALDO DE DIRECTORIO A USB ===" -ForegroundColor Green

    $dispositivosUSB = Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DriveType=2" |
        Select-Object DeviceID, VolumeName,
            @{ N = 'Tamaño (bytes)'; E = { $_.Size } },
            @{ N = 'Libre (bytes)';   E = { $_.FreeSpace } }

    if (-not $dispositivosUSB) {
        Write-Host "No se detectaron dispositivos USB montados." -ForegroundColor Red
        Write-Host "Asegúrese de que la memoria USB esté conectada y tenga una letra de unidad asignada." -ForegroundColor Yellow
        Pausar
        return
    }

    Write-Host ""
    Write-Host "Dispositivos USB detectados:" -ForegroundColor Cyan
    $dispositivosUSB | Format-Table -AutoSize

    Write-Host ""
    $letra = Read-Host "Ingrese la letra de la unidad USB (ej: E)"
    $letra = $letra.TrimEnd(':')
    $rutaUSB = "${letra}:"

    if (-not (Test-Path "${rutaUSB}\")) {
        Write-Host "Error: La unidad '${rutaUSB}\' no está accesible." -ForegroundColor Red
        Pausar
        return
    }

    $origen = Read-Host "Ingrese la ruta completa del directorio a respaldar"
    if ([string]::IsNullOrWhiteSpace($origen)) {
        Write-Host "Error: Debe ingresar una ruta de origen." -ForegroundColor Red
        Pausar
        return
    }

    if (-not (Test-Path -LiteralPath $origen -PathType Container)) {
        Write-Host "Error: El directorio '$origen' no existe." -ForegroundColor Red
        Pausar
        return
    }

    $timestamp = Get-Date -Format 'yyyyMMdd_HHmmss'
    $nombreCarpeta = "respaldo_$(Split-Path $origen -Leaf)_${timestamp}"
    $destino = Join-Path $rutaUSB $nombreCarpeta

    Write-Host "Calculando tamaño del origen..." -ForegroundColor Yellow
    $tamanoOrigen = (Get-ChildItem -LiteralPath $origen -Recurse -File -ErrorAction SilentlyContinue |
        Measure-Object Length -Sum).Sum

    $infoUSB = Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DeviceID='${rutaUSB}'"
    $espacioLibreUSB = $infoUSB.FreeSpace

    if ($tamanoOrigen -gt $espacioLibreUSB) {
        Write-Host "Error: Espacio insuficiente en la USB." -ForegroundColor Red
        Write-Host "  Tamaño del origen : $tamanoOrigen bytes"
        Write-Host "  Espacio libre USB  : $espacioLibreUSB bytes"
        Pausar
        return
    }

    Write-Host "Copiando archivos a '$destino'..." -ForegroundColor Yellow
    try {
        New-Item -ItemType Directory -Path $destino -Force | Out-Null
        Copy-Item -LiteralPath "$origen\*" -Destination $destino -Recurse -Force -ErrorAction Stop
    } catch {
        Write-Host "Error durante la copia: $_" -ForegroundColor Red
        Pausar
        return
    }

    Write-Host "Generando catálogo de archivos..." -ForegroundColor Yellow
    $rutaCatalogo = Join-Path $destino "catalogo.csv"
    Get-ChildItem -LiteralPath $destino -Recurse -File -ErrorAction SilentlyContinue |
        Select-Object Name,
            @{ N = 'Ruta';                E = { $_.FullName } },
            @{ N = 'ÚltimaModificación';  E = { $_.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss') } } |
        Export-Csv -LiteralPath $rutaCatalogo -NoTypeInformation -Encoding UTF8

    Write-Host ""
    Write-Host "Respaldo completado exitosamente." -ForegroundColor Green
    Write-Host "  Destino  : $destino"
    Write-Host "  Catálogo : $rutaCatalogo"
    Pausar
}
