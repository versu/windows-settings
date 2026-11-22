$ErrorActionPreference = "Stop"

# common.ps1を読み込む
$commonScriptPath = "$($PSScriptRoot)/common.ps1"
. $commonScriptPath

# logger.ps1を読み込む
$loggerScriptPath = "$($PSScriptRoot)/utils/logger.ps1"
. $loggerScriptPath

$logPath = "$($env:LOG_DIR)\setup-psmodules.log"

try
{
  # powershell_profile.ps1 で読み込む PowerShell モジュールをインストールする
  # ※CLI ツール（ghq, fzf, starship など）は mise で管理している（config/mise/config.toml）
  Install-Module ZLocation -Scope CurrentUser -Force
  Install-Module PSFzf -Scope CurrentUser -Force
}
catch 
{
  $errorMessage = $_ | Out-String
  WriteErrorLog -logPath $logPath -message $errorMessage
}
finally
{
  $Error.Clear()
}
