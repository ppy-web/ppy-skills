# ppy-skills

个人 Agent Skills 合集。可以全局安装全部，也可以只装用得上的几个。

## 三步开始

1. 打开 Windows 的 PowerShell，或 macOS、Linux 的终端。需要 [Node.js](https://nodejs.org/) 22.20 或更新版本，以及 [Git](https://git-scm.com/downloads)。第一次安装好这两个工具后，重新打开终端。
2. 复制下面这一行到终端并按回车。从 GitHub 安装全部 Skill 到用户级共享目录 `~/.agents/skills/`，之后换项目也能用。

   ```sh
   npx --yes skills add ppy-web/ppy-skills --skill '*' -a codex -g --yes
   ```

3. 在 Codex 里开一个新对话，试试 `$sharpen 把“给项目做个设置页”改成可执行的需求`。其他 Agent 可以在对话里输入「请用 `sharpen` Skill，把这段需求写具体」，或者从客户端的 Skill 菜单选它。

第一次只想试一个，可以把 `--skill '*'` 换成 `--skill sharpen`。想在 Cursor、Claude Code 或 Gemini CLI 中全局使用，见[选择 Agent](#选择-agent)。Windows 如果提示无法运行 `npx.ps1`，把命令开头的 `npx` 换成 `npx.cmd` 再运行。

## Skill 清单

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
| [in-your-own-words](skills/in-your-own-words/SKILL.md) | 用大白话复述目标、交付物和约束，及早发现理解偏差。 |
| [reframe](skills/reframe/SKILL.md) | 帮你找到叫得准、搜得到的专业词，再用它们改写描述。 |
| [sharpen](skills/sharpen/SKILL.md) | 把模糊想法改成带交付物和验收标准的任务。 |
| [no-prose](skills/no-prose/SKILL.md) | 精简面向 Agent 的说明，用可验证的代码检查代替重复规则。 |
| [ketchup](skills/ketchup/SKILL.md) | 汇报改了什么、为什么这么改、验过什么和还有哪些决定待做。 |
| [blast-radius](skills/blast-radius/SKILL.md) | 顺着调用方和数据契约检查改动影响，验证关键兼容性假设。 |
| [unslop](skills/unslop/SKILL.md) | 去掉中英文套话和模板措辞，保留事实、语气和专业术语。 |

## 安装选项

### 挑选几个或只装一个

当仓库包含多个 Skill 时，在 PowerShell、Terminal 等交互式终端中运行下面的命令，用方向键移动、空格切换选择，按回车确认。如首次运行时出现安装 `find-skills` 的提示，选 `No` 即可只安装已勾选的 Skill。

```sh
npx --yes skills add ppy-web/ppy-skills -a codex -g
```

知道名称时，可以把以下两行中的任意一行复制到终端，分别是装一个和装多个。

```sh
npx --yes skills add ppy-web/ppy-skills --skill sharpen -a codex -g --yes
npx --yes skills add ppy-web/ppy-skills --skill sharpen --skill ketchup -a codex -g --yes
```

只查看可安装的清单，可以运行 `npx --yes skills add ppy-web/ppy-skills --list`。

### 选择 Agent

`-g` 代表全局安装。要同时给几个客户端安装，在 `-a` 后面写出你用的客户端名，例如下面这一行同时安装到 Codex、Cursor 和 Claude Code。

```sh
npx --yes skills add ppy-web/ppy-skills --skill '*' -a codex cursor claude-code -g --yes
```

| 客户端 | `-a` 后的名称 | 用户级目录 |
| --- | --- | --- |
| Codex | `codex` | `~/.agents/skills/` |
| Cursor | `cursor` | `~/.cursor/skills/` |
| Claude Code | `claude-code` | `~/.claude/skills/` |
| Gemini CLI | `gemini-cli` | `~/.gemini/skills/` |
| Antigravity | `antigravity` | `~/.gemini/config/skills/` |

使用 `-a codex` 时，Cline、Zed 等读取 `~/.agents/skills/` 的客户端也能发现这批 Skill。其他客户端见 [skills CLI 支持的 Agent](https://github.com/vercel-labs/skills/blob/main/docs/agents.md)。

### 从客户端安装整包

**Claude Code**　打开系统终端，依次运行下面两条命令。安装后新开 Claude Code 会话，输入 `/ppy-skills:sharpen` 即可试用。

```sh
claude plugin marketplace add ppy-web/ppy-skills
claude plugin install ppy-skills@ppy-skills --scope user
```

**Cursor**　如果你的 Cursor 支持导入 GitHub 插件，在 Plugins 页中粘贴仓库地址 `https://github.com/ppy-web/ppy-skills`，找到 `ppy-skills` 后点击安装。如果没有这个入口，用上面的终端命令并指定 `-a cursor`。[Cursor 的 GitHub 插件安装示例](https://developers.openai.com/learn/developers-codex-plugin)

客户端插件适合整包安装。要挑选 Skill，用前面的 `npx skills` 命令。同一个客户端选一种方式即可，以免菜单中出现两份同名 Skill。

也可以在 GitHub 点 **Code → Download ZIP**，解压后把 `skills/` 下想要的完整文件夹复制到表中的用户级目录。Windows 可在文件资源管理器地址栏输入 `%USERPROFILE%\.agents\skills` 进入共享目录。目录还没有就先创建，复制完成后在 Agent 中开一个新对话。

### 查看、更新与项目安装

```sh
npx --yes skills list -g
npx --yes skills update -g --source ppy-web/ppy-skills
npx --yes skills remove sharpen -g
```

这三行分别用于查看全局安装、仅更新来自本仓库的已装 Skill、卸载一个 Skill。要把仓库新收录的 Skill 全部补齐，可重新运行全量安装命令。使用原生插件入口安装时，在对应客户端的 Plugins 菜单管理更新。

只想装到当前项目时，在项目目录执行安装命令并去掉 `-g`。从本地克隆的仓库安装时，在仓库根目录把命令中的 `ppy-web/ppy-skills` 换成 `.`。命令参数见 [skills CLI 文档](https://github.com/vercel-labs/skills/blob/main/docs/commands.md)。

## 仓库结构

```text
ppy-skills/
├── README.md
├── package.json           # 可选的 npm 打包配置
├── .claude-plugin/        # Claude Code 插件入口
├── .cursor-plugin/        # Cursor 插件入口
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
4. 发布 Cursor 插件的更新时，递增 [Cursor 插件清单](.cursor-plugin/plugin.json) 中的 `version`。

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
| in-your-own-words、reframe、sharpen、no-prose、ketchup、blast-radius、unslop | Lauren Tan 的 [pstack 0.15.51](https://github.com/cursor/plugins/tree/0a7e681e52d45436846fd182ca728e7d5b5f7435/pstack/skills)，中文适配 | [MIT](skills/sharpen/LICENSE)，每个目录均附原许可 |
