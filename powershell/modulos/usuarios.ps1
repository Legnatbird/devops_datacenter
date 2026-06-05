function Mostrar-Usuarios {
    Write-Host ""
    Write-Host "=== USUARIOS Y ÚLTIMO INGRESO ===" -ForegroundColor Green

    try {
        $usuarios = Get-CimInstance -ClassName Win32_UserAccount -Filter "LocalAccount=True AND Disabled=False" -ErrorAction Stop
    } catch {
        Write-Host "Error al obtener la lista de usuarios." -ForegroundColor Red
        Pausar
        return
    }

    if (-not $usuarios) {
        Write-Host "No se encontraron usuarios locales." -ForegroundColor Yellow
        Pausar
        return
    }

    $resultados = foreach ($usuario in $usuarios) {
        $nombre = $usuario.Name
        $ultimo = "Nunca"
        $caption = "$env:COMPUTERNAME$nombre"

        try {
            $perfil = Get-CimInstance -ClassName Win32_NetworkLoginProfile -Filter "Name='$caption'" -ErrorAction SilentlyContinue
            if ($perfil -and $perfil.LastLogon) {
                $ultimo = [System.Management.ManagementDateTimeConverter]::ToDateTime($perfil.LastLogon)
            }
        } catch { }

        if ($ultimo -eq "Nunca") {
            try {
                $netOutput = net user $nombre 2>$null
                $linea = $netOutput | Where-Object { $_ -match "Last logon|Último inicio" }
                if ($linea) {
                    $ultimo = ($linea -split '\s{2,}')[-1].Trim()
                }
            } catch { }
        }

        [PSCustomObject]@{ Usuario = $nombre; 'Último Ingreso' = $ultimo }
    }

    $resultados | Format-Table -AutoSize
    Pausar
}
