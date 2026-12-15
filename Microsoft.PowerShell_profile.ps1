# Skip the personal profile for shells started by Visual Studio.
if (& {
    $process = Get-Process -Id $PID
    while ($process) {
        if ($process.ProcessName -in 'devenv', 'VsDebugConsole') { return $true }
        $process = $process.Parent
    }
    return $false
}) {
    return
}

#Install-Module posh-git -Scope CurrentUser -AllowPrerelease -Force
#Import-Module posh-git
#$GitPromptSettings.EnableStashStatus = $True

#https://ohmyposh.dev/docs/migrating
#Set-ExecutionPolicy Bypass -Scope Process -Force; Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://ohmyposh.dev/install.ps1'))
$env:POSH_SESSION_DEFAULT_USER = [System.Environment]::UserName
$DocumentsFolder = [Environment]::GetFolderPath('Personal')
oh-my-posh init pwsh --config "$DocumentsFolder/PowerShell/Themes/.ohmy.theme.omp.json" | Invoke-Expression

#Install-Module -Name Terminal-Icons -Scope CurrentUser -Force -Repository PSGallery
# Terminal-Icons rewrites its shared theme cache during import.
$terminalIconsMutex = [Threading.Mutex]::new(
    $false, 'Local\PowerShell-Terminal-Icons-' + [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
)
try {
    try {
        $null = $terminalIconsMutex.WaitOne()
    } catch [Threading.AbandonedMutexException] {
        # Windows grants the lock when the previous owner exits unexpectedly.
    }
    try {
        Import-Module -Name Terminal-Icons
    } finally {
        $terminalIconsMutex.ReleaseMutex()
    }
} finally {
    $terminalIconsMutex.Dispose()
    Remove-Variable terminalIconsMutex
}

#Install-Module -Name PSReadLine -AllowPrerelease -Scope CurrentUser -Force -SkipPublisherCheck
if ($Host.UI.SupportsVirtualTerminal -and -not [Console]::IsInputRedirected -and -not [Console]::IsOutputRedirected) {
    Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
    Set-PSReadLineOption -PredictionSource HistoryAndPlugin -PredictionViewStyle ListView
}

#Install-Module CompletionPredictor -Scope CurrentUser -Force
Import-Module CompletionPredictor

New-Item -Path Alias: -Name d -Value docker -Options "AllScope" | Out-Null
New-Item -Path Alias: -Name k -Value kubectl -Options "AllScope" | Out-Null
New-Item -Path Alias: -Name hl -Value helm -Options "AllScope" | Out-Null
New-Item -Path Alias: -Name tf -Value terraform -Options "AllScope" | Out-Null
New-Item -Path Alias: -Name g -Value git -Options "AllScope" | Out-Null

#Install-Module WslInterop -Scope CurrentUser -Force
#Import-WslCommand ssh
Import-WslCommand ssh-keygen
Import-WslCommand grep
Import-WslCommand curl
Import-WslCommand vi
Import-WslCommand openssl
#Import-WslCommand ansible-vault