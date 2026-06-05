function Mostrar-Discos {
    Write-Host ""
    Write-Host "=== DISCOS Y FILESYSTEMS CONECTADOS ===" -ForegroundColor Green

    $discos = Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DriveType=3" |
        Select-Object DeviceID,
            @{ N = 'Tamaño (bytes)'; E = { $_.Size } },
            @{ N = 'Usado (bytes)';  E = { $_.Size - $_.FreeSpace } },
            @{ N = 'Libre (bytes)';  E = { $_.FreeSpace } }

    $discosRed = Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DriveType=4" |
        Select-Object DeviceID,
            @{ N = 'Tamaño (bytes)'; E = { $_.Size } },
            @{ N = 'Usado (bytes)';  E = { $_.Size - $_.FreeSpace } },
            @{ N = 'Libre (bytes)';  E = { $_.FreeSpace } }

    Write-Host "--- Discos locales ---" -ForegroundColor Cyan
    if (-not $discos) {
        Write-Host "  No se encontraron discos locales." -ForegroundColor Yellow
    } else {
        $discos | Format-Table -AutoSize
    }

    Write-Host "--- Discos de red ---" -ForegroundColor Cyan
    if (-not $discosRed) {
        Write-Host "  No se encontraron discos de red." -ForegroundColor Yellow
    } else {
        $discosRed | Format-Table -AutoSize
    }

    Pausar
}
