function Mostrar-Memoria {
    Write-Host ""
    Write-Host "=== MEMORIA LIBRE Y SWAP EN USO ===" -ForegroundColor Green

    $os = Get-CimInstance -ClassName Win32_OperatingSystem
    $totalRAM = $os.TotalVisibleMemorySize * 1KB
    $freeRAM  = $os.FreePhysicalMemory * 1KB
    $usedRAM  = $totalRAM - $freeRAM
    $pctRAM   = if ($totalRAM -gt 0) { [math]::Round(($usedRAM / $totalRAM) * 100, 2) } else { 0 }

    $swapList = Get-CimInstance -ClassName Win32_PageFileUsage
    $totalSwap = 0
    $usedSwap  = 0
    $freeSwap  = 0
    $pctSwap   = 0

    if ($swapList) {
        $totalSwap = ($swapList.AllocatedBaseSize | Measure-Object -Sum).Sum * 1MB
        $usedSwap  = ($swapList.CurrentUsage | Measure-Object -Sum).Sum * 1MB
        $freeSwap  = $totalSwap - $usedSwap
        $pctSwap   = if ($totalSwap -gt 0) { [math]::Round(($usedSwap / $totalSwap) * 100, 2) } else { 0 }
    }

    Write-Host "--- Memoria RAM ---" -ForegroundColor Cyan
    [PSCustomObject]@{
        'Total (bytes)' = $totalRAM
        'Usado (bytes)' = $usedRAM
        'Libre (bytes)' = $freeRAM
        '% Uso'         = $pctRAM
    } | Format-Table -AutoSize

    Write-Host "--- Memoria Swap ---" -ForegroundColor Cyan
    if ($totalSwap -eq 0) {
        Write-Host "  No se detectó archivo de paginación (swap)." -ForegroundColor Yellow
    } else {
        [PSCustomObject]@{
            'Total (bytes)' = $totalSwap
            'Usado (bytes)' = $usedSwap
            'Libre (bytes)' = $freeSwap
            '% Uso'         = $pctSwap
        } | Format-Table -AutoSize
    }

    Pausar
}
