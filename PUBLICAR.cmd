@echo off
setlocal
cd /d "%~dp0"
where npx.cmd >nul 2>&1
if errorlevel 1 goto :node
node -e "process.exit(Number(process.versions.node.split('.')[0]) >= 24 ? 0 : 1)"
if errorlevel 1 goto :node
echo En el navegador, autoriza Wrangler en tu cuenta de Cloudflare.
call npx.cmd --yes wrangler@4 login
if errorlevel 1 goto :fail
set "RESERVAS_SECRET_FILE=%TEMP%\reservas-%RANDOM%-%RANDOM%-secret.json"
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; $s=Read-Host 'Elige tu clave para administrar las mesas (minimo 12 caracteres)' -AsSecureString; $p=[Net.NetworkCredential]::new('',$s).Password; if($p.Length -lt 12){throw 'Clave demasiado corta'}; $sha=[Security.Cryptography.SHA256]::Create(); $hex=([BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($p)))).Replace('-','').ToLowerInvariant(); [IO.File]::WriteAllText($env:RESERVAS_SECRET_FILE,(@{ADMIN_HASH=$hex}|ConvertTo-Json),[Text.UTF8Encoding]::new($false))"
if errorlevel 1 goto :fail
call npx.cmd --yes wrangler@4 deploy --secrets-file "%RESERVAS_SECRET_FILE%"
if errorlevel 1 goto :fail
del /q "%RESERVAS_SECRET_FILE%"
echo Copia la direccion HTTPS que termina en workers.dev y abre el plano en tu celular.
pause
exit /b 0
:node
echo Instala Node.js LTS version 24 o superior desde https://nodejs.org/ y abre PUBLICAR otra vez.
pause
exit /b 1
:fail
if defined RESERVAS_SECRET_FILE if exist "%RESERVAS_SECRET_FILE%" del /q "%RESERVAS_SECRET_FILE%"
echo No se completo la publicacion. Revisa el mensaje anterior.
pause
exit /b 1
