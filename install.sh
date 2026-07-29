#!/usr/bin/env bash
# conda-guard 安装脚本 (macOS / Linux)
# 用法:
#   ./install.sh                       # 安装到所有支持全局 skill 的工具 (Qoder / Claude Code / Codex / iFlow)
#   ./install.sh --ide qoder           # 只安装到指定工具
#   ./install.sh --project ~/my-proj   # 同时把规则文件装到指定项目 (Cursor / Trae / Windsurf / Cline / Copilot)
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IDE="all"
PROJECT=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --ide) IDE="$2"; shift 2 ;;
    --project) PROJECT="$2"; shift 2 ;;
    *) echo "未知参数: $1"; exit 1 ;;
  esac
done

install_skill() {
  mkdir -p "$1"
  cp "$ROOT/SKILL.md" "$1/SKILL.md"
  echo "[OK] SKILL.md -> $1"
}

# ---- 全局安装：SKILL.md 标准 (Qoder / Claude Code / Codex CLI / iFlow 等) ----
declare -A SKILL_TARGETS=(
  [qoder]="$HOME/.qoder/skills/conda-guard"
  [claude]="$HOME/.claude/skills/conda-guard"
  [codex]="$HOME/.codex/skills/conda-guard"
  [iflow]="$HOME/.iflow/skills/conda-guard"
)

if [[ "$IDE" == "all" ]]; then
  for dest in "${SKILL_TARGETS[@]}"; do install_skill "$dest"; done
elif [[ -n "${SKILL_TARGETS[$IDE]:-}" ]]; then
  install_skill "${SKILL_TARGETS[$IDE]}"
else
  echo "[WARN] 未知的全局目标 '$IDE'，跳过全局安装（可选值: all ${!SKILL_TARGETS[*]}）"
fi

# ---- 项目级安装：rules 格式 (Cursor / Trae / Windsurf / Cline / Copilot) ----
if [[ -n "$PROJECT" ]]; then
  [[ -d "$PROJECT" ]] || { echo "项目目录不存在: $PROJECT"; exit 1; }

  mkdir -p "$PROJECT/.cursor/rules" "$PROJECT/.trae/rules" "$PROJECT/.windsurf/rules" \
           "$PROJECT/.clinerules" "$PROJECT/.github/instructions"

  cp "$ROOT/adapters/cursor/conda-guard.mdc" "$PROJECT/.cursor/rules/conda-guard.mdc"
  cp "$ROOT/adapters/rules.md" "$PROJECT/.trae/rules/conda-guard.md"
  cp "$ROOT/adapters/rules.md" "$PROJECT/.windsurf/rules/conda-guard.md"
  cp "$ROOT/adapters/rules.md" "$PROJECT/.clinerules/conda-guard.md"
  cp "$ROOT/adapters/rules.md" "$PROJECT/.github/instructions/conda-guard.instructions.md"
  echo "[OK] 项目规则已写入: $PROJECT"
fi

echo ""
echo "conda-guard 安装完成。重启对应 IDE / 新开会话后生效。"
