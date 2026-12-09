# Verifica se o terminal foi aberto como Administrador
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "Erro: Execute o PowerShell como Administrador antes de rodar este script." -ForegroundColor Red
    exit 1
}

# Libera a execução de módulos apenas nesta sessão do terminal
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope Process -Force

# 1. Configura e executa o Windows Update
Write-Host "Preparando módulo do Windows Update..." -ForegroundColor Cyan
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force | Out-Null
Install-Module -Name PSWindowsUpdate -Force -SkipPublisherCheck
Import-Module PSWindowsUpdate

Write-Host "Buscando e instalando atualizações do Windows e drivers..." -ForegroundColor Cyan
Get-WindowsUpdate -AcceptAll -Install -IgnoreReboot

# 2. Atualiza fontes e instala os aplicativos via Winget
Write-Host "`nAtualizando fontes do Winget..." -ForegroundColor Cyan
winget source update

$apps = @(
    # Drivers e Hardware
    "Nvidia.NVIDIAApp",
    "Intel.IntelDriverAndSupportAssistant",

    # Navegador, Mídia e Utilitários
    "Google.Chrome",
    "VideoLAN.VLC",
    "qBittorrent.qBittorrent",
    "FxSound.FxSound",

    # Desenvolvimento e Produtividade
    "Microsoft.VisualStudioCode",
    "Docker.DockerDesktop",
    "Obsidian.Obsidian",
    "Trimble.SketchUp.2026",
    "Microsoft.WSL",

    # Jogos e Periféricos
    "Valve.Steam",
    "Blizzard.BattleNet",
    "EpicGames.EpicGamesLauncher",
    "Logitech.GHUB"
)

foreach ($app in $apps) {
    Write-Host "`nInstalando $app..." -ForegroundColor Cyan
    winget install -e --id $app --accept-package-agreements --accept-source-agreements
}

# 3. Configura a tarefa semanal de atualização automática (Segundas-feiras às 10h)
Write-Host "`nConfigurando atualização semanal automática no Agendador de Tarefas..." -ForegroundColor Cyan

$taskName = "WingetWeeklyUpgrade"
$action   = New-ScheduledTaskAction -Execute "winget.exe" -Argument "upgrade --all --silent --accept-package-agreements --accept-source-agreements"
$trigger  = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Monday -At 10:00AM
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable

Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Settings $settings -RunLevel Highest -Force | Out-Null

Write-Host "`nConcluído! Windows Update, aplicativos e tarefa '$taskName' finalizados." -ForegroundColor Green
Write-Host "Reinicie o notebook para concluir as atualizações do Windows, WSL2 e Docker Desktop." -ForegroundColor Yellow