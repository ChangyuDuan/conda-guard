# conda-guard 安装脚本 (Windows)
# 用法:
#   .\install.ps1                          # 安装到所有支持全局 skill 的工具 (Qoder / Claude Code / Codex / iFlow)
#   .\install.ps1 -Ide qoder               # 只安装到指定工具
#   .\install.ps1 -Project D:\my-proj      # 同时把规则文件装到指定项目 (Cursor / Trae / Windsurf / Cline / Copilot)
param(
    [string]$Ide = "all",
    [string]$Project = ""
)

$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot

function Install-Skill($dest) {
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    Copy-Item "$Root\SKILL.md" "$dest\SKILL.md" -Force
    Write-Host "[OK] SKILL.md -> $dest"
}

# ---- 全局安装：SKILL.md 标准 (Qoder / Claude Code / Codex CLI / iFlow 等) ----
$skillTargets = @{
    "qoder"  = "$env:USERPROFILE\.qoder\skills\conda-guard"
    "claude" = "$env:USERPROFILE\.claude\skills\conda-guard"
    "codex"  = "$env:USERPROFILE\.codex\skills\conda-guard"
    "iflow"  = "$env:USERPROFILE\.iflow\skills\conda-guard"
}

if ($Ide -eq "all") {
    foreach ($t in $skillTargets.GetEnumerator()) { Install-Skill $t.Value }
} elseif ($skillTargets.ContainsKey($Ide)) {
    Install-Skill $skillTargets[$Ide]
} else {
    Write-Host "[WARN] 未知的全局目标 '$Ide'，跳过全局安装（可选值: all, $($skillTargets.Keys -join ', ')）"
}

# ---- 项目级安装：rules 格式 (Cursor / Trae / Windsurf / Cline / Copilot) ----
if ($Project -ne "") {
    if (-not (Test-Path $Project)) { throw "项目目录不存在: $Project" }

    $ruleTargets = @(
        @{ Dir = "$Project\.cursor\rules";   File = "conda-guard.mdc"; Src = "$Root\adapters\cursor\conda-guard.mdc" },
        @{ Dir = "$Project\.trae\rules";     File = "conda-guard.md";  Src = "$Root\adapters\rules.md" },
        @{ Dir = "$Project\.windsurf\rules"; File = "conda-guard.md";  Src = "$Root\adapters\rules.md" },
        @{ Dir = "$Project\.clinerules";     File = "conda-guard.md";  Src = "$Root\adapters\rules.md" },
        @{ Dir = "$Project\.github\instructions"; File = "conda-guard.instructions.md"; Src = "$Root\adapters\rules.md" }
    )
    foreach ($t in $ruleTargets) {
        New-Item -ItemType Directory -Force -Path $t.Dir | Out-Null
        Copy-Item $t.Src "$($t.Dir)\$($t.File)" -Force
        Write-Host "[OK] $($t.File) -> $($t.Dir)"
    }
}

Write-Host ""
Write-Host "conda-guard 安装完成。重启对应 IDE / 新开会话后生效。"
