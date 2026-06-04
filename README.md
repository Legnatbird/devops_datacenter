# Herramientas de Administración de Data Center

Proyecto que implementa dos herramientas — una en **Bash** (Linux) y otra en **PowerShell** (Windows) — para facilitar las labores diarias del administrador de un data center. Un lanzador unificado (`dc-admin.sh`) detecta el sistema operativo y ejecuta la herramienta adecuada automáticamente.

---

## Estructura del proyecto

```
devops_datacenter/
├── README.md
├── .gitignore
├── dc-admin.sh                  # <-- Lanzador unificado (detecta SO y delega)
├── powershell/                  # Herramienta Windows (PowerShell)
│   ├── dc-admin.ps1             #   Script principal (menú interactivo)
│   └── modulos/
│       ├── comun.ps1            #   Banner, menú, pausa
│       ├── usuarios.ps1         #   Opción 1: Usuarios y último login (WMI/CIM)
│       ├── discos.ps1           #   Opción 2: Discos conectados (Win32_LogicalDisk)
│       ├── archivos.ps1         #   Opción 3: Top 10 archivos más grandes
│       ├── memoria.ps1          #   Opción 4: RAM libre y swap (Win32_OperatingSystem)
│       └── respaldo.ps1         #   Opción 5: Backup a USB + catálogo CSV
└── bash/                        # Herramienta Linux (Bash)
    ├── dc-admin.sh              #   Script principal (menú interactivo)
    └── lib/
        ├── comun.sh             #   Banner, menú, pausa
        ├── usuarios.sh          #   Opción 1: /etc/passwd + last / lastlog
        ├── discos.sh            #   Opción 2: df -B1 --local
        ├── archivos.sh          #   Opción 3: find -printf + sort -rn
        ├── memoria.sh           #   Opción 4: free -b
        └── respaldo.sh          #   Opción 5: rsync/cp + catálogo TXT
```

---

## Arquitectura

Cada herramienta usa exclusivamente comandos y APIs nativos de su plataforma:

| Plataforma | Herramienta | APIs / Comandos |
|---|---|---|
| **Windows** | `powershell/dc-admin.ps1` | `Get-CimInstance` (Win32_UserAccount, Win32_LogicalDisk, Win32_OperatingSystem, Win32_PageFileUsage), `net user`, `Copy-Item`, `Export-Csv` |
| **Linux** | `bash/dc-admin.sh` | `df`, `find`, `free`, `lsblk`, `last`, `lastlog`, `du`, `rsync`, `awk` |

El lanzador `dc-admin.sh` detecta el SO mediante `uname -s` y redirige automáticamente a la herramienta correcta. Soporta entornos WSL, Git Bash, MSYS2 y Cygwin.

---

## Ejecución

### Método recomendado: lanzador unificado

El lanzador `dc-admin.sh` detecta automáticamente el sistema operativo y ejecuta la herramienta correspondiente (Bash en Linux, PowerShell en Windows).

**Linux / macOS:**
```bash
chmod +x dc-admin.sh bash/dc-admin.sh
./dc-admin.sh
```

**Windows (Git Bash, recomendado):**

Ejecutar desde **Git Bash** (incluido con [Git for Windows](https://git-scm.com/download/win)). Soporta también WSL, MSYS2 y Cygwin.

```bash
./dc-admin.sh
```

El lanzador invoca PowerShell con `-ExecutionPolicy Bypass` automáticamente, no requiere configuración adicional.

### Ejecución directa por plataforma

**Windows (PowerShell):**
```powershell
cd .\powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\dc-admin.ps1
```

> Si usas Git Bash para ejecutar el `.ps1` directamente (sin el lanzador), debes usar:  
> `pwsh -ExecutionPolicy Bypass -File .\powershell\dc-admin.ps1`

**Linux (Bash):**
```bash
chmod +x bash/dc-admin.sh
./bash/dc-admin.sh
```

---

## Menú principal

Ambas herramientas presentan el mismo menú interactivo:

```
============================================
   HERRAMIENTA DE ADMINISTRACIÓN DE DC
   Fecha: 2026-06-11   Hora: 14:30:00
   Plataforma: Windows (PowerShell)
============================================

1. Usuarios y su último ingreso
2. Discos y filesystems conectados
3. Los 10 archivos más grandes de un disco
4. Memoria libre y swap en uso
5. Respaldo de directorio a USB
6. Salir

Seleccione una opción [1-6]:
```

---

## Opción 1 — Usuarios y su último ingreso

Muestra todos los usuarios creados en el sistema junto con la fecha y hora de su último inicio de sesión.

| Detalle | PowerShell (Windows) | Bash (Linux) |
|---|---|---|
| Fuente | `Win32_UserAccount` (CIM) + `Win32_NetworkLoginProfile` / `net user` | `/etc/passwd` (UID >= 1000) + `last -R` + `lastlog` |
| Filtros | Solo cuentas locales habilitadas | Excluye shells de sistema (`nologin`, `false`) |
| Formato | Tabla: **Usuario** \| **Último Ingreso** | Igual |

---

## Opción 2 — Discos y filesystems conectados

Lista todos los discos conectados con su tamaño y espacio libre en **bytes**.

| Detalle | PowerShell (Windows) | Bash (Linux) |
|---|---|---|
| Fuente | `Win32_LogicalDisk` (CIM), DriveType 3 y 4 | `df -B1 --local` excluyendo tmpfs, devtmpfs, squashfs, overlay |
| Columnas | Dispositivo, Tamaño (bytes), Usado (bytes), Libre (bytes) | Filesystem (punto de montaje), Tamaño, Usado, Libre (bytes) |

---

## Opción 3 — Los 10 archivos más grandes

Solicita una ruta y muestra los 10 archivos de mayor tamaño (búsqueda recursiva).

| Detalle | PowerShell (Windows) | Bash (Linux) |
|---|---|---|
| Comando | `Get-ChildItem -Recurse -File` ordenado por `Length` | `find -type f -printf '%s\t%p\n'` con `sort -rn \| head -10` |
| Columnas | **Tamaño (bytes)** \| **Ruta completa** | Igual |

---

## Opción 4 — Memoria libre y swap

Muestra la RAM libre y el swap en uso en **bytes** y **porcentaje**.

| Detalle | PowerShell (Windows) | Bash (Linux) |
|---|---|---|
| RAM | `Win32_OperatingSystem` (TotalVisibleMemorySize, FreePhysicalMemory × 1KB) | `free -b` (columna `free`) |
| Swap | `Win32_PageFileUsage` (AllocatedBaseSize, CurrentUsage × 1MB) | `free -b` (fila Swap) |

---

## Opción 5 — Respaldo de directorio a USB

Copia de seguridad de un directorio hacia una memoria USB con catálogo de archivos.

| Paso | PowerShell (Windows) | Bash (Linux) |
|---|---|---|
| Detectar USB | `Win32_LogicalDisk` (DriveType=2) | `lsblk` filtrando `TRAN=usb` |
| Copia | `Copy-Item -Recurse -Force` | `rsync -a` (fallback `cp -rp`) |
| Catálogo | `catalogo.csv` (`Export-Csv`, UTF8) | `catalogo.txt` (`find -printf`, tabulado) |
| Validación | Espacio libre con CIM | Comparación con `du` y `df` |

---

## Requisitos del sistema

### Windows

| Requisito | Mínimo |
|---|---|
| PowerShell | 3.0+ (recomendado 5.1+) |
| SO | Windows 7 / Server 2008 R2+ |

### Linux

| Requisito | Mínimo |
|---|---|
| Bash | 4.0+ |
| Utilidades | `df`, `find`, `free`, `lsblk`, `du`, `awk`, `sed`, `grep`, `cut` |
| Opcional | `rsync` (recomendado para respaldos), `realpath` |

---

## Manejo de errores

- Rutas inválidas: se notifica y se regresa al menú.
- Dispositivos no detectados: mensaje informativo con sugerencias.
- Permisos insuficientes: se captura el error y se notifica.
- Espacio insuficiente en USB: se muestra comparativa y se cancela.
- Comandos no disponibles: verificación de dependencias antes de ejecutar.

---

## Notas

- En Linux, la opción 2 excluye sistemas de archivos virtuales (`tmpfs`, `devtmpfs`, `squashfs`, `overlay`).
- En la opción 3, los errores de acceso por permisos se suprimen para no interrumpir la búsqueda.
- El catálogo de respaldo en PowerShell usa CSV con codificación UTF-8.
- El lanzador `dc-admin.sh` soporta WSL, Git Bash, MSYS2 y Cygwin en Windows.
