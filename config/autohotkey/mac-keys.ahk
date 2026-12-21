#Requires AutoHotkey v2.0
#SingleInstance Force

; ------------------------------------------------------------------------------------
; Mac に合わせたキーバインド
;   Ctrl + ← / →  → Home / End（行頭 / 行末）
;   Ctrl + ↑ / ↓  → Ctrl + Home / End（文頭 / 文末）
; Shift 付き（選択しながら移動）も同じように置き換える。
;
; 管理者権限のウィンドウでも動かすため、タスクスケジューラから最上位の特権で起動する
; （scripts/setup-autohotkey.ps1 で登録）。
; ------------------------------------------------------------------------------------

; Home / End を送るとき、AutoHotkey は押されている Ctrl を一度離して押し直す。
; 押し直した Ctrl と指を離す Ctrl の間に他のキーがないと「Ctrl の単独押し」に見え、
; Clibor の Ctrl 2 回押し（履歴の表示）が反応してしまう。
; 未割り当てのキー vkE8 を挟んで、単独押しと判定されないようにする。
SendMasked(keys) {
    Send keys
    Send "{Blind}{vkE8}"
}

; Excel では Ctrl+矢印（データの端へ移動）を残す
#HotIf !WinActive("ahk_exe EXCEL.EXE")
^Left::SendMasked "{Home}"
^Right::SendMasked "{End}"
^Up::SendMasked "^{Home}"
^Down::SendMasked "^{End}"
^+Left::SendMasked "+{Home}"
^+Right::SendMasked "+{End}"
^+Up::SendMasked "^+{Home}"
^+Down::SendMasked "^+{End}"
#HotIf

; ------------------------------------------------------------------------------------
; Mac から Windows App で RDP 接続中は PrtScn が届かないため、
; Karabiner が代わりに送る Ctrl + Shift + F12 を PrtScn に置き換えて Screenpresso を起動する。
; RDP 接続中だけ置き換え、PC の前で使うときの Ctrl + Shift + F12 はそのまま残す。
; ------------------------------------------------------------------------------------
IsRemoteSession() => DllCall("GetSystemMetrics", "Int", 0x1000)  ; SM_REMOTESESSION

#HotIf IsRemoteSession()
^+F12::Send "{PrintScreen}"
#HotIf

; ------------------------------------------------------------------------------------
; 右 Ctrl を右 Alt に置き換える。Typeless の音声入力の起動キーを右 Alt にしているため、
; TrackPoint Keyboard II を PC に直接つないだときも、Mac と同じ右 Ctrl で音声入力を始められる。
; キーボードを区別しないので、どのキーボードの右 Ctrl も右 Alt になる（右 Ctrl は使わない前提）。
; Windows App 経由のときは Mac 側の Karabiner が右 Alt に変換済みなので、この置き換えは関係しない。
; ------------------------------------------------------------------------------------
RCtrl::RAlt
