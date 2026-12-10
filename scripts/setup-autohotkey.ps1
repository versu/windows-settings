# ------------------------------------------------------------------------------------
# AutoHotkey（Mac に合わせたキーバインド）
# 管理者権限のウィンドウでもキーを置き換えられるよう、サインイン時に最上位の特権で起動する
# タスクをタスクスケジューラに登録する。登録に管理者権限が必要なため、管理者で実行すること。
# ------------------------------------------------------------------------------------

$ErrorActionPreference = "Stop"

# 共通設定を読み込み
. "$PSScriptRoot/common.ps1"

# ログファイルの設定
$logPath = "$env:LOG_DIR/setup-autohotkey.log"

# ログ関数を読み込み
. "$PSScriptRoot/utils/logger.ps1"

WriteInfoLog -logPath $logPath -message "AutoHotkey セットアップを開始しました"

try {
    # ---------------------------------------------------------------------------------------
    # AutoHotkey v2 をインストール
    # ---------------------------------------------------------------------------------------
    WriteInfoLog -logPath $logPath -message "AutoHotkey をインストールしています"
    winget install -e --id AutoHotkey.AutoHotkey --accept-source-agreements --accept-package-agreements
    WriteInfoLog -logPath $logPath -message "AutoHotkey のインストールが完了しました"

    # インストール先はスコープ（マシン / ユーザー）によって変わるため、両方を探す
    $ahkExeCandidates = @(
        "$env:ProgramFiles\AutoHotkey\v2\AutoHotkey64.exe",
        "$env:LOCALAPPDATA\Programs\AutoHotkey\v2\AutoHotkey64.exe"
    )
    $ahkExePath = $ahkExeCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $ahkExePath) {
        throw "AutoHotkey の実行ファイルが見つかりません: $($ahkExeCandidates -join ', ')"
    }
    WriteInfoLog -logPath $logPath -message "AutoHotkey の実行ファイル: $ahkExePath"

    # リポジトリのスクリプトを直接読ませる（編集後はトレイアイコンの Reload で反映できる）
    $ahkScriptPath = (Resolve-Path "$env:CONFIG_FOLDER\autohotkey\mac-keys.ahk").Path

    # ---------------------------------------------------------------------------------------
    # サインイン時に最上位の特権で起動するタスクを登録
    # ---------------------------------------------------------------------------------------
    $taskName = "AutoHotkey mac-keys"
    $userId = "$env:USERDOMAIN\$env:USERNAME"
    WriteInfoLog -logPath $logPath -message "タスクスケジューラに登録しています: $taskName ($userId)"

    $action = New-ScheduledTaskAction -Execute $ahkExePath -Argument "`"$ahkScriptPath`""
    $trigger = New-ScheduledTaskTrigger -AtLogOn -User $userId
    $principal = New-ScheduledTaskPrincipal -UserId $userId -LogonType Interactive -RunLevel Highest
    # 既定ではバッテリー駆動時に起動しない・72 時間で停止するため、どちらも外す
    $settings = New-ScheduledTaskSettingsSet `
        -AllowStartIfOnBatteries `
        -DontStopIfGoingOnBatteries `
        -ExecutionTimeLimit ([TimeSpan]::Zero) `
        -MultipleInstances IgnoreNew

    Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger `
        -Principal $principal -Settings $settings -Force | Out-Null
    WriteInfoLog -logPath $logPath -message "タスクの登録が完了しました"

    # 次回サインインを待たずにすぐ有効にする。
    # AutoHotkey は常駐するためタスクは実行中のままで、MultipleInstances IgnoreNew により
    # Start-ScheduledTask だけでは無視される。先に止めてから起動し直す。
    Stop-ScheduledTask -TaskName $taskName
    Start-ScheduledTask -TaskName $taskName
    WriteInfoLog -logPath $logPath -message "AutoHotkey を起動しました"

    WriteInfoLog -logPath $logPath -message "AutoHotkey セットアップが正常に完了しました"
}
catch {
    $errorMessage = $_ | Out-String
    WriteErrorLog -logPath $logPath -message $errorMessage
    exit 1
}
