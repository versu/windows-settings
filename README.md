# windows-settings

##  install 

iex ((iwr 'https://raw.githubusercontent.com/versu/windows-settings/main/install.ps1' -Headers @{"Cache-Control"="no-cache"}).Content -replace '^\uFEFF')

## CLI \u30C4\u30FC\u30EB\uFF08mise\uFF09

CLI \u30C4\u30FC\u30EB\u306F mise \u3067\u7BA1\u7406\u3059\u308B\u3002\u7BA1\u7406\u5BFE\u8C61\u306F `config/mise/config.toml` \u306B\u66F8\u304F\u3002

- \u30C4\u30FC\u30EB\u3092\u8FFD\u52A0\u30FB\u5909\u66F4\u3057\u305F\u3089 `mise install` \u3092\u5B9F\u884C\u3059\u308B
- \u66F4\u65B0\u306F `mise upgrade`\u3001mise \u81EA\u4F53\u306E\u66F4\u65B0\u306F `winget upgrade jdx.mise`

### \u65E2\u5B58\u30DE\u30B7\u30F3\u3092 scoop / Volta \u304B\u3089\u79FB\u884C\u3059\u308B

mise \u306E shims \u306F\u30E6\u30FC\u30B6\u30FC PATH \u306E\u672B\u5C3E\u306B\u3042\u308B\u305F\u3081\u3001scoop \u3084 Volta \u306E\u540C\u540D\u30B3\u30DE\u30F3\u30C9\u304C\u6B8B\u3063\u3066\u3044\u308B\u3068\u305D\u3061\u3089\u304C\u512A\u5148\u3055\u308C\u308B\u3002`mise install` \u306E\u3042\u3068\u3067\u4EE5\u4E0B\u3092\u524A\u9664\u3059\u308B\u3002

```powershell
# scoop\uFF08sudo \u306F Windows \u6A19\u6E96\u306E\u3082\u306E\u306B\u5207\u308A\u66FF\u3048\u308B\u3002scripts/setup-sudo.ps1 \u3092\u7BA1\u7406\u8005\u3067\u5B9F\u884C\u3057\u3066\u304A\u304F\uFF09
scoop uninstall ghq fzf starship ripgrep uutils-coreutils sudo
scoop uninstall scoop

# Volta\uFF08Node.js \u3068 npm \u306E\u30B0\u30ED\u30FC\u30D0\u30EB\u30D1\u30C3\u30B1\u30FC\u30B8\uFF09
winget uninstall -e --id Volta.Volta
Remove-Item -Recurse -Force "$env:LOCALAPPDATA\Volta"

# \u516C\u5F0F\u30A4\u30F3\u30B9\u30C8\u30FC\u30E9\u3067\u5165\u308C\u305F uv\uFF08claude.exe \u306F\u6D88\u3055\u306A\u3044\u3053\u3068\uFF09
Remove-Item "$HOME\.local\bin\uv.exe", "$HOME\.local\bin\uvx.exe", "$HOME\.local\bin\uvw.exe"
```

\u30BF\u30FC\u30DF\u30CA\u30EB\u3092\u958B\u304D\u76F4\u3057\u3066\u3001\u3059\u3079\u3066 `mise\shims` \u3092\u6307\u3057\u3066\u3044\u308C\u3070\u5B8C\u4E86\u3002

```powershell
where.exe rg fzf ghq starship node npx pnpm uv
```

ai-doc \u306E `aidoc` \u30B3\u30DE\u30F3\u30C9\u306F\u3001ai-doc \u30EA\u30DD\u30B8\u30C8\u30EA\u3067 `npm link` \u3057\u76F4\u3059\u3002Node.js \u306E\u30D0\u30FC\u30B8\u30E7\u30F3\u3092\u4E0A\u3052\u308B\u3068\u30EA\u30F3\u30AF\u304C\u5916\u308C\u308B\u305F\u3081\u3001\u305D\u306E\u305F\u3073\u306B\u5B9F\u884C\u3059\u308B\u3002

## Windows Terminal

```windowsterminal
// open settings.json
code %LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json
```

### set default font

```json
"profiles": 
    {
        // SETTINGS TO APPLY TO ALL PROFILES
        "defaults": {
          "font": {
            "face":"Hack Nerd Font Mono"
          }
        },
        ...
    }
```
