$ErrorActionPreference = "Stop"

$isAdmin = (New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

$commonScriptPath = "$($PSScriptRoot)/common.ps1"
. $commonScriptPath

$loggerScriptPath = "$($PSScriptRoot)/utils/logger.ps1"
. $loggerScriptPath

$logPath = "$($env:LOG_DIR)\setup-sudo.log"

if (!$isAdmin) {
    WriteErrorLog -logPath $logPath -message "このスクリプトは管理者権限で実行する必要があります。"
    WriteErrorLog -logPath $logPath -message "現在の実行権限が不足しています。"
    exit 1
}

try
{
  # Windows 11 標準の sudo を有効化する
  # ※以前は scoop の sudo を使っていたが、scoop をやめたため OS 標準のものに切り替えた
  #   normal モードは、昇格したコマンドを現在のウィンドウ内で実行する（Linux の sudo に近い挙動）
  $sudoPath = "$($env:SystemRoot)\System32\sudo.exe"
  if (-not (Test-Path $sudoPath)) {
    throw "sudo.exe が見つかりません。Windows 11 24H2 以降が必要です"
  }

  WriteInfoLog -logPath $logPath -message "sudo を有効化します（normal モード）"
  & $sudoPath config --enable normal
  # ※native コマンドは失敗しても例外にならないため、終了コードで判定する
  if ($LASTEXITCODE -ne 0) { throw "sudo の有効化に失敗しました (exit code: $LASTEXITCODE)" }
  WriteInfoLog -logPath $logPath -message "sudo の有効化が完了しました"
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
