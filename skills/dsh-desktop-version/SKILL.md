---
name: dsh-desktop-version
description: 查询 DeepSeek Harness（dsh）桌面端各平台/渠道的最新版本、安装包地址、大小与 SHA-512，覆盖 macOS（arm64/x64）与 Windows（x64）的 stable/develop/nightly，以及官网固定 latest 安装包。用户问「dsh 桌面端最新版本/下载地址/win develop 是哪个版本」时使用。
---

# 查询 DSH 桌面端版本

查询版本时实时读取目标平台和渠道的更新清单。先确认用户指定的平台、架构和渠道。只指定平台时默认查 stable。需要多平台信息时，逐项查询并说明各自结果。

## 使用随附脚本

从安装目录找到 [Get-DshDesktopFeed.ps1](scripts/Get-DshDesktopFeed.ps1)。以下 PowerShell 命令在本 Skill 目录中运行，也可以使用脚本的绝对路径。

```powershell
./scripts/Get-DshDesktopFeed.ps1 -Target win-x64 -Channel develop
./scripts/Get-DshDesktopFeed.ps1 -Target mac-arm64 -Channel stable
./scripts/Get-DshDesktopFeed.ps1 -Target win-x64 -Latest
```

`-Latest` 返回该平台的固定下载地址。查询版本号、发布日期或校验值时使用对应渠道的清单。仅在用户要求下载安装包时指定下载目录，例如：

```powershell
./scripts/Get-DshDesktopFeed.ps1 -Target win-x64 -Channel develop -Download ./out -Verify
```

将返回的 `Sha512Match` 与实际文件路径一并报告。缺少校验值或校验失败时明确说明结果。脚本需要 PowerShell 和网络访问，校验使用 SHA-512 的 Base64 表示。

## 直接读取清单

缺少 PowerShell 时，可用能读取 YAML 的 HTTP 客户端获取下列地址。读取 `version`、`releaseDate`、`files` 中对应安装包的 `url`、`size` 和 `sha512`。URL 和哈希可能使用 YAML 折叠格式，按清单中的实际值返回。如果包含 `dsh-feed-origin`，标明实际来源渠道。

```
https://download.deepseek.com/dsh-desk/feeds/<target>/<channel><suffix>.yml
```

- `target`：`mac-arm64` | `mac-x64` | `win-x64`
- `channel`：`stable` | `develop` | `nightly`
- `suffix`：macOS 目标为 `-mac`，Windows 目标为空。即 macOS 是 `stable-mac.yml`，Windows 是 `stable.yml`。

完整矩阵示例：

| 目标 | stable | develop | nightly |
|---|---|---|---|
| mac-arm64 | `.../feeds/mac-arm64/stable-mac.yml` | `.../feeds/mac-arm64/develop-mac.yml` | `.../feeds/mac-arm64/nightly-mac.yml` |
| mac-x64 | `.../feeds/mac-x64/stable-mac.yml` | `.../feeds/mac-x64/develop-mac.yml` | `.../feeds/mac-x64/nightly-mac.yml` |
| win-x64 | `.../feeds/win-x64/stable.yml` | `.../feeds/win-x64/develop.yml` | `.../feeds/win-x64/nightly.yml` |

## 官网固定安装包

| 平台 | 地址 |
|---|---|
| macOS arm64 | `https://download.deepseek.com/desktop/dsh-latest-macos-arm64.dmg` |
| macOS x64 | `https://download.deepseek.com/desktop/dsh-latest-macos-x64.dmg` |
| Windows x64 | `https://download.deepseek.com/desktop/dsh-latest-windows-x64.exe` |

固定链接和版本化安装包分别更新，可能暂时指向不同版本。回答时注明平台、渠道、查询到的版本和对应下载链接，按需附上大小、发布时间与校验值。无法取数时说明具体错误，区分 HTTP 404、网络故障和字段缺失。
