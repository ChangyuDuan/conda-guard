# conda-guard

> 🛡️ 让所有 AI IDE（Qoder / Trae / Cursor / Claude Code / Windsurf / Cline / Copilot…）都强制使用**项目级独立 conda 环境**，再也不把包装进系统 Python。

## 解决什么问题

用 AI IDE 写 Python 时，AI 经常直接 `pip install` 到系统 Python 或 conda base 环境，导致：

- ❌ 所有项目的依赖混在一起，版本互相冲突
- ❌ 换一台电脑 / 换一个 IDE 项目就跑不起来
- ❌ base 环境越来越臃肿，无法清理

**conda-guard** 是一份 AI 规则/技能文件，安装后 AI 会自动：

- ✅ 每个项目创建**以项目名命名**的独立 conda 环境
- ✅ 所有装包、跑脚本统一走 `conda run -n <env>`，绝不碰系统 Python
- ✅ 装包后自动导出 `environment.yml` + `requirements.txt`，任何电脑一条命令复现
- ✅ 自动把解释器路径写入 `.vscode/settings.json`，其他 IDE / 手动编辑也能直接运行
- ✅ 内置环境管理规范（列出 / 卸载 / 同步 / 删除需确认）

## 安装

### 方式一：一键脚本（推荐）

```bash
git clone https://github.com/ChangyuDuan/conda-guard.git
cd conda-guard
```

**Windows (PowerShell)：**

```powershell
.\install.ps1                       # 全局安装到 Qoder / Claude Code / Codex / iFlow
.\install.ps1 -Project D:\my-proj   # 同时给某个项目写入 Cursor / Trae / Windsurf / Cline / Copilot 规则
```

**macOS / Linux：**

```bash
./install.sh                        # 全局安装
./install.sh --project ~/my-proj    # 同时写入项目级规则
```

### 方式二：手动安装

本仓库包含两种格式，按你的 IDE 选择：

| IDE / 工具 | 格式 | 复制到 |
|---|---|---|
| Qoder | `SKILL.md` | `~/.qoder/skills/conda-guard/SKILL.md`（全局）或 `<项目>/.qoder/skills/conda-guard/SKILL.md` |
| Claude Code | `SKILL.md` | `~/.claude/skills/conda-guard/SKILL.md` |
| Codex CLI | `SKILL.md` | `~/.codex/skills/conda-guard/SKILL.md` |
| Cursor | `adapters/cursor/conda-guard.mdc` | `<项目>/.cursor/rules/conda-guard.mdc` |
| Trae | `adapters/rules.md` | `<项目>/.trae/rules/conda-guard.md`，或粘贴到设置 → 规则 → 用户规则（全局生效） |
| Windsurf | `adapters/rules.md` | `<项目>/.windsurf/rules/conda-guard.md`，或追加到 `~/.codeium/windsurf/memories/global_rules.md` |
| Cline | `adapters/rules.md` | `<项目>/.clinerules/conda-guard.md`，或 `~/Documents/Cline/Rules/`（全局） |
| GitHub Copilot | `adapters/rules.md` | `<项目>/.github/instructions/conda-guard.instructions.md` |
| 其他任意 AI 工具 | `adapters/rules.md` | 粘贴到该工具的自定义规则 / 系统提示词入口 |

> 💡 全局安装 = 你电脑上所有项目自动生效；项目级安装 = 随仓库提交，团队成员 clone 后也生效。两者可叠加。

## 生效验证

安装后新开一个 AI 会话，让 AI 装任意一个包（如 `帮我安装 requests`），观察它是否：

1. 先执行 `conda env list` 检查环境
2. 环境不存在时自动 `conda create -n <项目名> python=3.13 -y`
3. 用 `conda run -n <项目名> pip install requests` 安装
4. 安装后导出 `environment.yml` 和 `requirements.txt`

## 换电脑 / 换 IDE 如何复现环境

项目里已有 `environment.yml` 时：

```bash
conda env create -f environment.yml -n <项目名>
```

## 仓库结构

```
conda-guard/
├── SKILL.md                        # Agent Skill 标准格式（Qoder / Claude Code / Codex 等）
├── adapters/
│   ├── rules.md                    # 通用规则文本（Trae / Windsurf / Cline / Copilot / 其他）
│   └── cursor/conda-guard.mdc      # Cursor Project Rules 格式
├── install.ps1                     # Windows 一键安装
├── install.sh                      # macOS / Linux 一键安装
├── README.md
└── LICENSE
```

## 前置要求

- 已安装 [Miniconda](https://docs.conda.io/en/latest/miniconda.html) 或 Anaconda
- 建议执行过 `conda init`（未执行也可用，skill 内置了兜底查找逻辑）

## License

[MIT](LICENSE)
