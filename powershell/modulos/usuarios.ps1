function Mostrar-Usuarios {
    Write-Host ""
    Write-Host "=== USUARIOS Y ÚLTIMO INGRESO ===" -ForegroundColor Green

    $nombres = @()

    foreach ($fuente in @('net user', 'net user /domain')) {
        try {
            $raw = Invoke-Expression "$fuente 2>&1" | Out-String
            $lineas = $raw -split '\r?\n'
            $capturar = $false
            foreach ($ln in $lineas) {
                if ($ln -match '^-{3,}') { $capturar = $true; continue }
                if ($ln -match 'completado|successfully|Se ha completado|error|denegado|Acceso') { break }
                if ($capturar -and $ln.Trim()) {
                    $nombres += (-split $ln.Trim())
                }
            }
        } catch { }
    }

    if ($env:USERNAME -and $env:USERNAME -notin $nombres) {
        $nombres += $env:USERNAME
    }

    $excluir = @('DefaultAccount', 'WDAGUtilityAccount')
    $nombres = ($nombres | Where-Object { $_ -notin $excluir } | Select-Object -Unique)

    if ($nombres.Count -eq 0) {
        Write-Host "No se encontraron usuarios." -ForegroundColor Yellow
        Pausar
        return
    }

    $resultados = foreach ($nombre in $nombres) {
        $ultimo = "Nunca"

        try {
            $perfil = Get-CimInstance -ClassName Win32_NetworkLoginProfile -ErrorAction SilentlyContinue |
                Where-Object { $_.Name -like "*\$nombre" }
            if ($perfil -and $perfil.LastLogon) {
                $ultimo = [System.Management.ManagementDateTimeConverter]::ToDateTime($perfil.LastLogon)
            }
        } catch { }

        if ($ultimo -eq "Nunca") {
            try {
                $userOutput = net user $nombre 2>$null | Out-String
                if ($userOutput -match '(Last logon|Último inicio)\s+(.+)') {
                    $ultimo = $matches[2].Trim()
                }
            } catch { }
        }

        [PSCustomObject]@{ Usuario = $nombre; 'Último Ingreso' = $ultimo }
    }

    $resultados | Sort-Object Usuario | Format-Table -AutoSize
    Pausar
}
