# Script para registrar el Native Messaging Host en Edge
$regPath = "HKCU:\Software\Microsoft\Edge\NativeMessagingHosts\com.test.echo"
$jsonPath = "C:\TestNativeMessaging\Host\test_host.json"

Write-Host "Eliminando registro anterior..." -ForegroundColor Yellow
if (Test-Path $regPath) {
    Remove-Item -Path $regPath -Force -Recurse
}

Write-Host "Creando nuevo registro..." -ForegroundColor Yellow
New-Item -Path $regPath -Force | Out-Null
Set-ItemProperty -Path $regPath -Name "(default)" -Value $jsonPath

Write-Host "Configurando permisos..." -ForegroundColor Yellow
icacls "C:\TestNativeMessaging" /grant "Everyone:(OI)(CI)F" /T | Out-Null

Write-Host "`nRegistro completado!" -ForegroundColor Green
Write-Host "Ruta JSON: $jsonPath" -ForegroundColor Cyan

Write-Host "`nAhora:" -ForegroundColor Yellow
Write-Host "1. Cierra Edge completamente (Ctrl+Shift+Esc y finaliza todos los procesos Edge)" -ForegroundColor White
Write-Host "2. Abre Edge de nuevo" -ForegroundColor White
Write-Host "3. Ve a edge://extensions" -ForegroundColor White
Write-Host "4. Recarga la extension" -ForegroundColor White
