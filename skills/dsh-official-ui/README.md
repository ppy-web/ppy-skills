# DSH 组件样式对齐 skill

[![verify](https://github.com/Aliboder/dsh-component-development/actions/workflows/ci.yml/badge.svg)](https://github.com/Aliboder/dsh-component-development/actions/workflows/ci.yml)

仓库：https://github.com/Aliboder/dsh-component-development

当前版本 **2.1.0**，核对 DSH 0.2.3-alpha.2。`v1.2.0` 及更早是旧的「组件开发规范」文件夹形态，已被 2.0.0 取代；变更见 [CHANGELOG.md](CHANGELOG.md)。

让 DSH Client 插件的界面和 DeepSeek Harness 官方界面看起来是同一套东西：控件直接用宿主原语，颜色/圆角/阴影只用官方 token，几何按官方规范，交付前有可执行的检查。

## 它解决什么

插件（尤其由 AI 写的插件）经常自己画按钮、开关、弹窗：颜色写死、圆角随意、发丝线 1px、深色主题白底白字，和同屏官方控件放在一起很明显。

这个 skill 把“对齐”拆成三件可执行的事：

1. **控件来自宿主**：`@deepseek-ai/dsh-client-ui-primitives` 是 Web 外壳的基座模块，插件直接 `require` 即可，不需要自己实现一份。
2. **样式来自 token**：颜色、圆角、阴影、字号只读 `--dsw-*`；不发明白色/十六进制，不写主题分支。
3. **结果可验证**：`scripts/check-ui.mjs` 扫硬编码与违规写法，`templates/gallery.js` 提供组件测试页，按浅色/深色/键盘/状态逐项看。

## 和官方文档的关系

官方文档（`web-styling`、`ui-radius`、`ui-design-review-cases`、`ui-primitives README`）是**规范所有者**；本 skill 不重写它们，而是：

- 把第三方插件作者最需要的部分压缩成决策规则与可复制代码；
- 补上官方文档没覆盖的第三方场景：模块基座加载、内容固定配色、gallery、静态检查、升级复核；
- 明确版本基线，升级时按 `references/06-upgrade.md` 复核。

## 安装

通过 ppy-skills 安装到用户级共享目录时，运行 `npx --yes skills add ppy-web/ppy-skills --skill dsh-official-ui -a codex -g --yes`。需要额外复制到 DSH 专用目录时，从目标项目根目录按需执行以下命令。将 `<SKILL_DIR>` 换成本文件所在目录的绝对路径。

```bash
node "<SKILL_DIR>/scripts/install.mjs" --user       # ~/.dsh/skills/dsh-official-ui
node "<SKILL_DIR>/scripts/install.mjs" --project    # <当前目录>/.dsh/skills/dsh-official-ui，优先级最高
node "<SKILL_DIR>/scripts/install.mjs" --check      # 校验用户级副本
```

目标目录也可以是 DSH 其他扫描位置：

```text
<项目>/.dsh/skills/dsh-official-ui/       项目级，优先级最高
<项目>/.agents/skills/dsh-official-ui/     项目级（跨工具）
~/.dsh/skills/dsh-official-ui/            用户级
```

`--dest <dir>` 指定任意目录，`--dry-run` 只看计划，`--link` 用 junction/符号链接指向本仓库（开发时改完即生效），`--clean` 先清空再复制。手工复制也可以，但改动后容易漂移，建议用 `--check` 收尾。

DSH 会在下一次模型步骤自动发现，无需重启。

## 使用

- 正常说需求即可：`给插件加一个设置页`、`这个弹窗和 DSH 风格不一致`。
- 需要强制加载时：让 AI 加载 `dsh-official-ui` skill。
- 交付前，在待检查的插件根目录运行 `node "<SKILL_DIR>/scripts/check-ui.mjs"`，将 `<SKILL_DIR>` 换成本文件所在目录的绝对路径。

## 内容

| 路径 | 作用 |
|---|---|
| `SKILL.md` | 入口：触发、五条硬规则、工作流、选型、高频坑、门禁 |
| `references/00-official-docs.md` | 官方文档入口与阅读顺序 |
| `references/01-primitives.md` | 原语加载、导出目录、核心 props、组合、图标 |
| `references/02-tokens.md` | token 分层、明暗、材质、发丝线、例外 |
| `references/03-geometry.md` | 圆角/尺寸/间距/对齐/字重 |
| `references/04-gallery.md` | 组件测试页协议 |
| `references/05-review.md` | 评审清单与常见失败 |
| `references/06-upgrade.md` | DSH 升级后的复核 |
| `references/07-catalog.md` | 完整导出清单（115 + 214）、覆盖矩阵 |
| `templates/gallery.js` | 可挂载的测试页 |
| `templates/settings-section.js` | 设置卡片/行的标准组合 |
| `scripts/check-ui.mjs` | 扫描插件源码的静态检查 |
| `scripts/install.mjs` | 安装/同步到 DSH skill 目录 |
| `CHANGELOG.md` | 版本记录 |

## 检查范围

默认扫描 `src/client`（没有则 `src`，再没有则当前目录）。历史大仓先限定范围：

```bash
node "<SKILL_DIR>/scripts/check-ui.mjs" --root src/client/settings
node "<SKILL_DIR>/scripts/check-ui.mjs" --ignore "styles/theme.js"
```

或在项目根写 `.dsh-ui-check.json`：

```json
{ "ignore": ["styles/theme.js"], "contentFixed": ["styles/art/**"] }
```

`--ignore` 接受相对工作目录或 `--root` 的路径。

检查器覆盖：自绘控件、颜色字面量、主题分支、1px 发丝线、圆角字面量、字重、elevation 叠边框、hover 媒体查询、`corner-shape`、`!important`、菜单材质覆盖、组件滚动条、字号未配行高、`:has()` 用作匹配。

## 自检

修改 Skill 后，在本文件所在目录运行自检。测试会用违规样例验证规则，并单独检查随附模板。

```bash
node test/check-ui.test.mjs
node scripts/check-ui.mjs --root templates
```

需要 Node.js 18 或更新版本。

## 版本基线

```text
skill        2.1.0
核对 DSH     0.2.3-alpha.2（Windows Desktop）
核对日期     2026-11-30
```

原语列表与 props 按该版本核对；token 以已安装主题包 `src/styles/*.css` 为准。DSH 升级后先读 `references/06-upgrade.md`。

## 边界

- 不修改 DSH 宿主，不新增官方 token 或新的视觉语言。
- 不提供通用 UI 组件库；只负责“和宿主一致”。
- 不替插件作者写业务逻辑。

## 许可

MIT。文中引用的 DSH 文档与组件归其各自所有者。
