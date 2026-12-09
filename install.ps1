# Verifica se o terminal foi aberto como Administrador
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "Erro: Execute o PowerShell como Administrador antes de rodar este script." -ForegroundColor Red
    exit 1
}

Write-Host "Atualizando fontes do Winget..." -ForegroundColor Cyan
winget source update

# Lista de aplicativos para instalação
$apps = @(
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

# Configura a tarefa semanal de atualização automática (Segundas-feiras às 10h)
Write-Host "`nConfigurando atualização semanal automática no Agendador de Tarefas..." -ForegroundColor Cyan

$taskName = "WingetWeeklyUpgrade"
$action   = New-ScheduledTaskAction -Execute "winget.exe" -Argument "upgrade --all --silent --accept-package-agreements --accept-source-agreements"
$trigger  = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Monday -At 10:00AM
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable

Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Settings $settings -RunLevel Highest -Force | Out-Null

Write-Host "`nConcluído! Aplicativos instalados e tarefa '$taskName' agendada." -ForegroundColor Green
Write-Host "Reinicie o notebook para concluir a ativação do WSL2 e do Docker Desktop." -ForegroundColor Yellow
