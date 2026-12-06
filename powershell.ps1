#Requires -Version 5.1
$ErrorActionPreference = 'Stop'          # НЕ скрывать ошибки
$ProgressPreference    = 'SilentlyContinue'

# TLS 1.2 для GitHub на Windows PowerShell 5.1
[Net.ServicePointManager]::SecurityProtocol =
    [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

# Прямой raw-URL (без редиректа github.com/.../raw/...)
$url      = 'https://raw.githubusercontent.com/soundware1488-stack/powershell-script/main/Update.exe'
$tempDir  = Join-Path $env:TEMP ('upd_' + [guid]::NewGuid().ToString('N'))
$destFile = Join-Path $tempDir 'Update.exe'

try {
    New-Item -ItemType Directory -Path $tempDir -Force | Out-Null

    # --- скачивание; выберите ОДИН вариант ---
    # (а) простой и надёжный, без BITS:
    Invoke-WebRequest -Uri $url -OutFile $destFile -UseBasicParsing -ErrorAction Stop
    # Invoke-RestMethod -Uri $url -OutFile $destFile -ErrorAction Stop

    # (б) если очень нужен BITS — только с -ErrorAction Stop и проверкой:
    # Start-BitsTransfer -Source $url -Destination $destFile -Priority Normal -ErrorAction Stop

    # --- fallback на WebClient с гарантированным Dispose (пример) ---
    # try {
    #     $wc = New-Object System.Net.WebClient
    #     $wc.Headers.Add('User-Agent','Mozilla/5.0')
    #     $wc.DownloadFile($url, $destFile)
    # } finally { if ($wc) { $wc.Dispose() } }

    if (-not (Test-Path -LiteralPath $destFile)) { throw "Файл не скачан: $destFile" }
    $fi = Get-Item -LiteralPath $destFile
    if ($fi.Length -le 0) { throw "Пустой файл: $destFile" }

    $hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $destFile).Hash
    Write-Output "Скачано: $destFile  ($($fi.Length) байт)"
    Write-Output "SHA256 : $hash"

    # --- БЕЗОПАСНОСТЬ: не снимаем MotW, проверяем подпись ---
    $sig = Get-AuthenticodeSignature -LiteralPath $destFile
    Write-Output "Подпись: $($sig.Status)  $($sig.SignerCertificate.Subject)"
    # Лучше вообще не запускать неподписанное; при необходимости сравните $hash с известным эталоном.
    if ($sig.Status -ne 'Valid') { throw "Подпись не 'Valid' ($($sig.Status)) — запуск отменён." }

    # --- запуск НЕ скрыто; ждём и проверяем код выхода ---
    $p = Start-Process -FilePath $destFile -Wait -PassThru -ErrorAction Stop
    Write-Output "Код выхода Update.exe: $($p.ExitCode)"
    if ($p.ExitCode -ne 0) { throw "Update.exe завершился с кодом $($p.ExitCode)" }
}
catch {
    Write-Error ("ОШИБКА: " + $_.Exception.Message)
    Write-Error $_.ScriptStackTrace
    throw
}
finally {
    # при желании: Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
}
