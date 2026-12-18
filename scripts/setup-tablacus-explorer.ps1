# 管理者権限で実行していない場合は、管理者権限で再起動
if (!([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole("Administrators")) { 
    Start-Process powershell.exe "-NoExit -File `"$PSCommandPath`"" -Verb RunAs
    exit 
}

# ---------------------------------------------------------------------------------------
# グローバル変数
# ダウンロードリンクは、公式サイト（https://tablacus.github.io/explorer.html）から必要に応じて更新してください
# ---------------------------------------------------------------------------------------
$downloadUrl = "https://github.com/tablacus/TablacusExplorer/releases/download/25.6.8/te250608.zip"
$userHome = $env:USERPROFILE
$installDir = Join-Path $userHome "app\tablacus-explorer"
$zipPath = Join-Path $installDir "te250608.zip"

# ---------------------------------------------------------------------------------------
# Tablacus Explorer をインストール
# ---------------------------------------------------------------------------------------
Write-Host "install Tablacus Explorer..."

# インストールディレクトリを作成
if (-not (Test-Path $installDir)) {
    New-Item -ItemType Directory -Path $installDir -Force | Out-Null
    Write-Host "Created directory: $installDir"
}

# zipファイルをダウンロード
Write-Host "Downloading: $downloadUrl"
try {
    Invoke-WebRequest -Uri $downloadUrl -OutFile $zipPath -UseBasicParsing
    Write-Host "Download complete: $zipPath"
} catch {
    Write-Error "Download failed: $_"
    exit 1
}

# zipファイルを解凍
Write-Host "Extracting..."
try {
    Expand-Archive -Path $zipPath -DestinationPath $installDir -Force
    Write-Host "Extraction complete: $installDir"
} catch {
    Write-Error "Extraction failed: $_"
    exit 1
}

# zipファイルを削除
Remove-Item $zipPath -Force
Write-Host "Temporary files deleted"

Write-Host "Tablacus Explorer setup complete"
Write-Host "Installation location: $installDir"

# ---------------------------------------------------------------------------------------
# 本体に同梱されていないアドオンをインストール
# 有効・無効の設定は config/tablacus/addons.xml で管理し、ここではアドオン本体だけを配置する
# 版は公式のアドオン一覧（https://tablacus.github.io/TablacusExplorerAddons/index.xml）で確認できる
# ---------------------------------------------------------------------------------------
$addons = [ordered]@{
    "split"           = "1.26"  # ウィンドウの 2 / 4 分割
    "tabgroups"       = "1.45"  # タブグループ
    "favoritesbar"    = "1.44"  # お気に入りバー
    "innerfilterbar"  = "1.36"  # ペインごとのフィルタ入力欄
    "inneraddressbar" = "1.35"  # ペインごとのアドレスバー
    "tooltippreview"  = "1.28"  # ツールチップでプレビュー
    "openinstead"     = "1.14"  # エクスプローラの代わりに開く
    "tasktray"        = "1.15"  # タスクトレイ
    "darkmode"        = "1.19"  # ダークモード
    "stripes"         = "1.14"  # 縞模様
}
$addonsDir = Join-Path $installDir "addons"

foreach ($name in $addons.Keys) {
    $version = $addons[$name]
    $addonZipName = "{0}_{1}.zip" -f $name, ($version -replace '\.', '')
    $addonUrl = "https://tablacus.github.io/TablacusExplorerAddons/$name/$addonZipName"
    $addonZipPath = Join-Path $env:TEMP $addonZipName

    Write-Host "Installing addon: $name $version"
    try {
        Invoke-WebRequest -Uri $addonUrl -OutFile $addonZipPath -UseBasicParsing
        # zip の中は「アドオン名/ファイル群」の構成なので addons 直下に展開する
        Expand-Archive -Path $addonZipPath -DestinationPath $addonsDir -Force
        Remove-Item $addonZipPath -Force
    } catch {
        Write-Warning "Addon install failed: $name ($addonUrl) $_"
    }
}

# ---------------------------------------------------------------------------------------
# スタートメニューにショートカットを作成（これにより、ランチャーから起動可能になる）
# ---------------------------------------------------------------------------------------
$startMenuDir = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs"
# ショートカットのパス(ここで指定したファイル名がスタートメニューに表示される。この場合、ランチャーから「Filer」と検索すればヒットするようになる)
$shortcutPath = Join-Path $startMenuDir "Filer.lnk"
$targetPath = Join-Path $installDir "TE64.exe"

if (Test-Path $targetPath) {
    Write-Host "Creating shortcut in Start Menu..."
    $WScriptShell = New-Object -ComObject WScript.Shell
    $shortcut = $WScriptShell.CreateShortcut($shortcutPath)
    $shortcut.TargetPath = $targetPath
    $shortcut.WorkingDirectory = $installDir
    $shortcut.Save()
    Write-Host "Shortcut created: $shortcutPath"
} else {
    Write-Warning "TE64.exe not found: $targetPath"
}

# ---------------------------------------------------------------------------------------
# スタートアップアプリとして登録
# ---------------------------------------------------------------------------------------

# スタートアップに登録する汎用スクリプト
$statupUtilPath = "$($PSScriptRoot)/utils/app-startup/app-startup.ps1"

# スタートアップに登録
& $statupUtilPath -AppPath $targetPath

# ---------------------------------------------------------------------------------------
# 設定ファイルのシンボリックリンクを設定
# ---------------------------------------------------------------------------------------

Write-Host "symbolic link setup..."

# common.ps1を読み込む
$commonScriptPath = "$($PSScriptRoot)/common.ps1"
. $commonScriptPath

# logger.ps1を読み込む
$loggerScriptPath = "$($PSScriptRoot)/utils/logger.ps1"
. $loggerScriptPath

$logPath = "$($env:LOG_DIR)\setup-tablacus-explorer.log"

try 
{
  Write-Host "symbolic link setup..."

  # git管理している設定ファイルの親ディレクトリのパス（symbolic link from）
  $configDir = Join-Path $env:CONFIG_FOLDER "tablacus"

  # tablacus の設定ファイルがあるディレクトリのパス（symbolic link to)
  $tablacusConfigDir = Join-Path $installDir "config"

  # 環境に依存しない設定ファイルだけをリンクする
  #   addons.xml : アドオンの有効・無効と各アドオンの設定
  #   window.xml : 全般設定（オプション画面の内容）
  # window1.xml（ウィンドウ位置・開いているタブ）や remember.xml などは PC ごとの状態なので管理しない
  if (-not (Test-Path $tablacusConfigDir)) {
    New-Item -ItemType Directory -Path $tablacusConfigDir -Force | Out-Null
  }
  foreach ($file in @("addons.xml", "window.xml")) {
    New-Item -ItemType SymbolicLink -Path (Join-Path $tablacusConfigDir $file) -Target (Join-Path $configDir $file) -Force | Out-Null
    Write-Host "symbolic link created!: $tablacusConfigDir\$file -> $configDir\$file"
  }
}
catch 
{
  $errorMessage = $_ | Out-String
  WriteErrorLog -logPath $logPath -message $errorMessage
}
finally
{
  $Error.Clear()
  
  # キー入力を待つ
  Write-Host "Press any key to continue..."
  $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
  exit
}

