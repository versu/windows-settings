$REPOSITORY_NAME = "andy-5/wslgit"
$DOWNLOAD_TARGET_FILE = "wslgit.zip"
$DOWNLOAD_DIR = "C:\Program Files"

# ※Windows 標準の sudo（setup-sudo.ps1 で有効化）は .ps1 を直接実行できないため、powershell 経由で起動する
sudo powershell -NoProfile -ExecutionPolicy Bypass -File "$PSScriptRoot\download-latest-github-release.ps1" -repo $REPOSITORY_NAME -file $DOWNLOAD_TARGET_FILE -downloaddir $DOWNLOAD_DIR

sudo cmd /c "${DOWNLOAD_DIR}\wslgit\install.bat"
