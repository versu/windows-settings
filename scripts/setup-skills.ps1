$ErrorActionPreference = "Stop"

$commonScriptPath = "$($PSScriptRoot)/common.ps1"
. $commonScriptPath

$loggerScriptPath = "$($PSScriptRoot)/utils/logger.ps1"
. $loggerScriptPath

$logPath = "$($env:LOG_DIR)\setup-skills.log"

# どのプロジェクトでも使うスキル。versu/skills からユーザー単位（~/.claude/skills）に入れる
# ※増やすときはここに足して、このスクリプトを実行する。外したスキルは自動では消えないため、~/.claude/skills から手で削除する
$repository = "versu/skills"
$skills = @(
  "google-workspace"
  "notion"
  "secret-get"
)

try
{
  # 環境変数を再読み込み
  # ※setup-mise.ps1 で入れた gh の PATH が、現在のセッションには反映されていないことがあるため
  $env:PATH = [System.Environment]::GetEnvironmentVariable("PATH", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("PATH", "User")

  # versu/skills はプライベートリポジトリのため、GitHub へのログインが必要
  # ※Windows PowerShell では $ErrorActionPreference = "Stop" 下で native コマンドの stderr をリダイレクトすると例外になるため、cmd 経由で実行する
  cmd /c "gh auth status --hostname github.com >nul 2>&1"
  if ($LASTEXITCODE -ne 0) {
    WriteInfoLog -logPath $logPath -message "GitHub にログインします（$repository を読めるアカウントを使ってください）"
    gh auth login --hostname github.com
    if ($LASTEXITCODE -ne 0) { throw "GitHub にログインできませんでした" }
  }

  $failed = @()
  foreach ($skill in $skills) {
    # ※--force で、導入済みのスキルも最新版で上書きする
    $output = cmd /c "gh skill install $repository $skill --agent claude-code --scope user --force 2>&1" | Out-String
    if ($LASTEXITCODE -eq 0) {
      WriteInfoLog -logPath $logPath -message "スキルを入れました: $skill"
    }
    else {
      $failed += $skill
      WriteErrorLog -logPath $logPath -message "スキルを入れられませんでした: $skill`n$output"
    }
  }
  if ($failed.Count -gt 0) { throw "入れられなかったスキルがあります: $($failed -join ', ')" }

  WriteInfoLog -logPath $logPath -message "スキルのセットアップが完了しました"
  WriteInfoLog -logPath $logPath -message "secret-get は、PC ごとに1回だけ準備が必要です: node `"$($env:USERPROFILE)\.claude\skills\secret-get\scripts\setup.mjs`""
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
