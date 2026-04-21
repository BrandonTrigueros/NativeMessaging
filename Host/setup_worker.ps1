# Script para crear la tarea programada que ejecuta blocker_worker.py
$TaskName = "HostsBlockerWorker"
$PythonPath = "C:\Users\brand\AppData\Local\Python\pythoncore-3.14-64\python.exe"
$ScriptPath = "C:\TestNativeMessaging\Host\blocker_worker.py"

Write-Host "Configurando Tarea Programada para Hosts Blocker..." -ForegroundColor Cyan

# Eliminar tarea si existe
if (Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue) {
    Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
    Write-Host "Tarea anterior eliminada" -ForegroundColor Yellow
}

# Crear accion
$Action = New-ScheduledTaskAction -Execute $PythonPath -Argument "-u `"$ScriptPath`""

# Crear trigger (cada 1 minuto)
$Trigger = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes 1)

# Configurar para ejecutar como SYSTEM con privilegios maximos
$Principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest

# Configuracion adicional
$Settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable

# Registrar tarea
Register-ScheduledTask -TaskName $TaskName -Action $Action -Trigger $Trigger -Principal $Principal -Settings $Settings -Description "Procesa la cola de bloqueo de dominios cada minuto" | Out-Null

Write-Host "OK: Tarea creada exitosamente" -ForegroundColor Green
Write-Host "  Nombre: $TaskName" -ForegroundColor Gray
Write-Host "  Frecuencia: Cada 1 minuto" -ForegroundColor Gray

# Ejecutar una vez para probar
Write-Host "Ejecutando primera vez..." -ForegroundColor Yellow
Start-ScheduledTask -TaskName $TaskName
Start-Sleep -Seconds 3

# Verificar log
$LogPath = "C:\Windows\Temp\hosts_blocker.log"
if (Test-Path $LogPath) {
    Write-Host "OK: Log creado correctamente" -ForegroundColor Green
    Get-Content $LogPath -Tail 5
}

Write-Host "CONFIGURACION COMPLETA" -ForegroundColor Green
Write-Host "La tarea procesara la cola cada minuto automaticamente" -ForegroundColor White
