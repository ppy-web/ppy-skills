# ppy-skills

个人 Agent Skills 合集，支持全量安装、交互勾选和按名称安装。

| Skill | 用途 |
| --- | --- |
| [commit-standard](skills/commit-standard/SKILL.md) | 根据当前 Git 变更生成符合 Conventional Commits 格式的中文提交信息。 |
| [weekly-dev-report](skills/weekly-dev-report/SKILL.md) | 根据 Git 提交、工作区改动和测试记录整理个人开发周报。 |
| [typescript-code-review](skills/typescript-code-review/SKILL.md) | 审查 TypeScript 类型、异步行为与性能，按影响列出问题和修复建议。 |
| [photo-to-3d-showcase](skills/photo-to-3d-showcase/SKILL.md) | 根据照片、平面图或草图制作交互式 Three.js 展示页。预览验证需要 `ego-browser`，页面通过 CDN 加载 Three.js。 |
| [record-browser-gif](skills/record-browser-gif/SKILL.md) | 录制网页操作，或将视频、连续截图转为 GIF。优先用 `ego-browser` 采集，编码需 Python 3、FFmpeg 和 ffprobe。 |
| [studio-director](skills/studio-director/SKILL.md) | 将文章、小说或创意编排为多角色剧本。可独立生成文本，选用已有音色、保存到录音棚和录制需要 DSH 录音棚工具。 |
| [dsh-desktop-version](skills/dsh-desktop-version/SKILL.md) | 查询 DSH 桌面端 Windows 和 macOS 各渠道的版本与下载地址，附 PowerShell 下载校验脚本。 |
| [dsh-official-ui](skills/dsh-official-ui/SKILL.md) | 用 DSH 宿主组件和主题变量开发或评审插件界面，附组件模板和 Node.js 静态检查器。 |

## 安装

需要 [Node.js](https://nodejs.org/) 22.20 或更新版本。可先运行 `npx --yes skills add ppy-web/ppy-skills --list` 查看可安装的 Skill。

### 默认安装到多 Agent 共享目录

下面的安装命令使用 `-a codex -g`，将 Skill 装到 `~/.agents/skills/<skill-name>/`。Codex、Cline 和 Zed 等支持该共享目录的 Agent 都可以使用。如果也要安装到 Claude Code，可将 `-a codex` 改为 `-a codex claude-code`。各客户端的目录见 [支持的 Agent](https://github.com/vercel-labs/skills/blob/main/docs/agents.md)。

### 一键安装全部

```sh
npx --yes skills add ppy-web/ppy-skills --skill '*' -a codex -g --yes
```

### 交互勾选

当仓库包含多个 Skill 时，在 PowerShell、Terminal 等交互式终端中运行下面的命令，用方向键移动、空格切换选择，按回车确认。如首次运行时出现安装 `find-skills` 的提示，选 `No` 即可只安装已勾选的 Skill。

```sh
npx --yes skills add ppy-web/ppy-skills -a codex -g
```

在脚本、CI 或 Agent 的命令执行环境中，直接按名称指定要安装的 Skill。

```sh
npx --yes skills add ppy-web/ppy-skills --skill commit-standard --skill photo-to-3d-showcase -a codex -g --yes
```

### 只装一个

```sh
npx --yes skills add ppy-web/ppy-skills --skill commit-standard -a codex -g --yes
```

将 `commit-standard` 换成表中的任一名称即可单装对应 Skill。如果已经克隆仓库，在仓库根目录运行以下命令即可从本地安装。

```sh
npx --yes skills add . --skill commit-standard -a codex -g --yes
```

如果只想装到当前项目，在目标项目目录运行 GitHub 安装命令并去掉 `-g`。如果出现安装范围提示，选择 `Project`。命令参数见 [skills CLI 文档](https://github.com/vercel-labs/skills/blob/main/docs/commands.md)。

## 仓库结构

```text
ppy-skills/
├── README.md
├── package.json           # 可选的 npm 打包配置
└── skills/
    └── my-skill/           # 每个 Skill 一个目录
        ├── SKILL.md        # 必需，定义名称、描述和使用流程
        ├── scripts/        # 按需添加执行脚本
        ├── references/     # 按需添加参考资料
        └── assets/         # 按需添加模板和其他资源
```

## 添加 Skill

1. 在 `skills/` 下创建目录。目录名和 `SKILL.md` 的 `name` 保持一致，使用小写字母、数字和连字符。
2. 在 `SKILL.md` 中写清适用场景和操作流程。把脚本、模板和参考资料放在同一个 Skill 目录，使用相对路径引用。每个 Skill 在单独安装后都应可用。需要额外工具时，在对应的 `SKILL.md` 中写明。
3. 在仓库根目录运行 `npx --yes skills add . --list`，确认新 Skill 出现在列表中。CLI 直接发现 `skills/` 下的 Skill，目录本身就是清单。

`SKILL.md` 可以从下面的内容起步。

```markdown
---
name: my-skill
description: 说明这个 Skill 要完成的任务，以及什么请求应触发它。
---

# My Skill

写下完成任务所需的步骤，以及何时读取附带资料。
```

完整格式见 [Agent Skills 规范](https://agentskills.io/specification)。

## 按需发布 npm 包

只通过本地目录或 Git 仓库分发时，保留 `package.json` 的 `"private": true` 即可。上面的 `npx skills` 命令使用的是通用安装工具，`ppy-skills` 无需发布到 npm。

决定发布时，先确认包名、版本和可见性。建议使用自己的 npm scope，例如 `@YOUR_SCOPE/ppy-skills`，其中 `YOUR_SCOPE` 要换成实际 scope。打包会包含 README、包元数据和 `skills/` 中的文件，可以先预览文件清单。

```sh
npm pack --dry-run
```

确认后移除 `"private": true`。公开发布用 `npm publish --access public`，仅对已授权成员发布则使用支持私有包的 scope 和 `npm publish --access restricted`。详见 [npm 发布文档](https://docs.npmjs.com/cli/publish/)。

发布后，可先在 npm 项目中安装包，再把上面安装命令中的 `ppy-web/ppy-skills` 换成 `./node_modules/@YOUR_SCOPE/ppy-skills`。全量、勾选和单装仍默认写入用户级共享目录。

```sh
npm install -D @YOUR_SCOPE/ppy-skills
npx --yes skills add ./node_modules/@YOUR_SCOPE/ppy-skills --skill '*' -a codex -g --yes
```

如果希望随项目依赖管理整包 Skill，在目标项目里运行 `npx --yes skills sync -a codex --yes`，即可同步到项目级共享目录 `.agents/skills/`。

## 来源与许可

下列 Skill 已适配独立安装，许可文件随 Skill 分发。

| Skill | 上游项目 | 许可 |
| --- | --- | --- |
| typescript-code-review | [anyproto/anytype-ts](https://github.com/anyproto/anytype-ts/tree/develop/.claude/skills/typescript-code-review) | [Any Source Available License 1.0](skills/typescript-code-review/LICENSE.md) |
| record-browser-gif | [deepseek-ai/deepseek-harness](https://github.com/deepseek-ai/deepseek-harness) | [MIT](skills/record-browser-gif/LICENSE) |
| studio-director | [ppy-web/dsh-plugin-xiaomi-mimo-tts](https://github.com/ppy-web/dsh-plugin-xiaomi-mimo-tts) | [MIT](skills/studio-director/LICENSE) |
| dsh-official-ui | [Aliboder/dsh-component-development](https://github.com/Aliboder/dsh-component-development) | [MIT](skills/dsh-official-ui/LICENSE) |
