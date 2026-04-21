# Script maestro para configurar Hosts Blocker completamente

Write-Host "`nCONFIGURACION HOSTS BLOCKER" -ForegroundColor Cyan

# 1. Registrar Native Messaging Host
Write-Host "`n[1/4] Registrando Native Messaging Host..." -ForegroundColor Yellow
$regPath = "HKCU:\Software\Microsoft\Edge\NativeMessagingHosts\com.test.echo"
$jsonPath = "C:\TestNativeMessaging\Host\test_host.json"

Remove-Item -Path $regPath -Force -Recurse -ErrorAction SilentlyContinue
New-Item -Path $regPath -Force | Out-Null
Set-ItemProperty -Path $regPath -Name "(default)" -Value $jsonPath
Write-Host "  OK: Native Host registrado" -ForegroundColor Green

# 2. Configurar permisos
Write-Host "`n[2/4] Configurando permisos..." -ForegroundColor Yellow
icacls "C:\TestNativeMessaging" /grant "Everyone:(OI)(CI)F" /T | Out-Null
Write-Host "  OK: Permisos configurados" -ForegroundColor Green

# 3. Crear base de datos
Write-Host "`n[3/4] Inicializando base de datos..." -ForegroundColor Yellow
& "C:\Users\brand\AppData\Local\Python\pythoncore-3.14-64\python.exe" -c "import sys; sys.path.append(r'C:\TestNativeMessaging\Host'); import database; print('OK')"
Write-Host "  OK: Base de datos creada" -ForegroundColor Green

# 4. Configurar tarea programada (requiere Admin)
Write-Host "`n[4/4] Configurando tarea programada..." -ForegroundColor Yellow
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if ($isAdmin) {
    Write-Host "  Ejecutando setup_worker.ps1..." -ForegroundColor Gray
    & "$PSScriptRoot\setup_worker.ps1"
} else {
    Write-Host "  Abriendo PowerShell como Administrador..." -ForegroundColor Gray
    Start-Process powershell -Verb RunAs -ArgumentList "-NoExit", "-Command", "cd '$PSScriptRoot'; .\setup_worker.ps1"
    Write-Host "  OK: Script de tarea lanzado en otra ventana" -ForegroundColor Green
}

Write-Host "`nCONFIGURACION COMPLETADA" -ForegroundColor Green

Write-Host "`nPROXIMOS PASOS:" -ForegroundColor Cyan
Write-Host "1. Cierra Edge completamente" -ForegroundColor White
Write-Host "2. Abre Edge y ve a: edge://extensions" -ForegroundColor White
Write-Host "3. Recarga la extension" -ForegroundColor White
Write-Host "4. Haz clic en el icono y prueba bloquear un sitio" -ForegroundColor White
