---
name: conda-guard
description: Enforces per-project isolated conda environments for all Python work. Every project gets its own conda env named after the project folder; packages are never installed into the base/system Python. Use whenever installing Python packages (pip install / conda install), running Python scripts or tests, creating a new Python project, setting up dependencies, or managing/removing/exporting conda environments.
---

# conda-guard：项目级 Conda 环境隔离

## 核心规则（不可违反）

1. **禁止**直接使用系统 Python 或 conda base 环境执行 `pip install`、`conda install` 或运行项目代码。
2. 每个项目必须使用**以项目文件夹名命名**的独立 conda 环境（名称转小写，空格和非法字符替换为 `-`）。
3. 所有 Python 命令统一通过 `conda run -n <env>` 前缀执行（无需 activate，任何 shell 下都可靠）：
   ```bash
   conda run -n <env> pip install <package>
   conda run -n <env> python script.py
   ```
4. 每次安装/卸载包之后，**必须**更新项目根目录的 `environment.yml`（见下文"导出环境"）。

## 工作流程

### 第一步：确定环境名并检查是否存在

```bash
conda env list
```

环境名 = 项目根文件夹名（如 `My Project` → `my-project`）。在输出中查找该名称。

### 第二步：环境不存在时自动创建

按以下优先级处理：

- **项目根目录有 `environment.yml`** → 直接复现：
  ```bash
  conda env create -f environment.yml -n <env>
  ```
- **有 `requirements.txt`** → 创建后安装：
  ```bash
  conda create -n <env> python=3.11 -y
  conda run -n <env> pip install -r requirements.txt
  ```
- **全新项目** → 直接创建（默认 python=3.11，若项目文件中声明了版本则遵循，如 `pyproject.toml` 的 `requires-python`）：
  ```bash
  conda create -n <env> python=3.11 -y
  ```

创建后无需询问用户，直接继续任务。

### 第三步：安装包

```bash
conda run -n <env> pip install <package>
```

优先用 pip；仅当包需要复杂二进制依赖（如 cudatoolkit、gdal、mkl）时改用 `conda install -n <env> <package> -y`。

### 第四步：导出环境（安装/卸载包后必做）

在项目根目录生成两份文件，保证任何 IDE / 任何电脑都能复现：

```bash
# macOS / Linux / PowerShell 7+
conda env export -n <env> --no-builds > environment.yml
conda run -n <env> pip freeze > requirements.txt
```

```powershell
# Windows PowerShell 5.1（> 重定向会产生 UTF-16 编码，必须用 Out-File）
conda env export -n <env> --no-builds | Out-File -Encoding utf8 environment.yml
conda run -n <env> pip freeze | Out-File -Encoding utf8 requirements.txt
```

注意：`environment.yml` 中若有 `prefix:` 行属于本机路径，无碍复现，可保留。

### 第五步：写入 IDE 解释器配置（首次创建环境后必做）

获取解释器绝对路径：

```bash
conda run -n <env> python -c "import sys; print(sys.executable)"
```

将该路径写入 `.vscode/settings.json`（VSCode / Trae / Qoder / Cursor / Windsurf 等均识别此配置）：

```json
{
  "python.defaultInterpreterPath": "<上一步输出的绝对路径>"
}
```

若文件已存在则只合并/更新 `python.defaultInterpreterPath` 键，不覆盖其他配置。

## 环境管理操作

| 需求 | 命令 |
|------|------|
| 列出所有环境 | `conda env list` |
| 查看环境内的包 | `conda run -n <env> pip list` |
| 卸载包 | `conda run -n <env> pip uninstall <package> -y`（之后重新导出） |
| 从 environment.yml 同步更新 | `conda env update -n <env> -f environment.yml --prune` |
| 删除环境 | `conda env remove -n <env> -y`（**删除前必须向用户确认**） |
| 换电脑/换 IDE 复现 | `conda env create -f environment.yml -n <env>` |

## 异常处理

- **`conda` 命令不可用**：
  - Windows：用 `where.exe conda` 查找；找不到则检查常见安装路径（`%USERPROFILE%\miniconda3`、`%USERPROFILE%\anaconda3`、各盘符根目录下的 miniconda3/anaconda3），用其 `Scripts\conda.exe` 全路径执行，并提示用户运行 `conda init powershell`。
  - macOS / Linux：用 `which conda` 查找；找不到则检查 `~/miniconda3/bin/conda`、`~/anaconda3/bin/conda`、`/opt/miniconda3/bin/conda`、`/opt/homebrew/Caskroom/miniconda/base/bin/conda`，并提示用户运行 `conda init "$(basename $SHELL)"`。
- **环境名与已有环境冲突但属于其他项目**：改用 `<项目名>-<父目录名>` 作为环境名，并告知用户。
- **`conda run` 输出被吞**：追加 `--no-capture-output` 参数。
