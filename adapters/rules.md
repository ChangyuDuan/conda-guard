# conda-guard：项目级 Conda 环境隔离规则

> 适用于任何支持自定义规则的 AI IDE（Trae / Windsurf / Cline / GitHub Copilot 等）。
> 将本文件内容复制或链接到对应 IDE 的规则位置即可，见仓库 README。

## 核心规则（不可违反）

1. 禁止使用系统 Python 或 conda base 环境执行 `pip install`、`conda install` 或运行项目代码。
2. 每个项目必须使用以项目文件夹名命名的独立 conda 环境（名称转小写，空格和非法字符替换为 `-`）。
3. 所有 Python 命令统一加 `conda run -n <env>` 前缀执行（无需 activate）：
   - 安装包：`conda run -n <env> pip install <package>`
   - 运行脚本：`conda run -n <env> python script.py`
4. 涉及 Python 任务时先 `conda env list` 检查环境是否存在，不存在则自动创建：
   - 有 `environment.yml` → `conda env create -f environment.yml -n <env>`
   - 有 `requirements.txt` → `conda create -n <env> python=3.11 -y` 后 `conda run -n <env> pip install -r requirements.txt`
   - 全新项目 → `conda create -n <env> python=3.11 -y`（若 `pyproject.toml` 声明了 `requires-python` 则遵循）
5. 每次安装/卸载包后，必须在项目根目录重新导出环境文件：
   - `conda env export -n <env> --no-builds > environment.yml`
   - `conda run -n <env> pip freeze > requirements.txt`
   - Windows PowerShell 5.1 下改用 `| Out-File -Encoding utf8 <文件名>`（`>` 会产生 UTF-16 编码）
6. 首次创建环境后，将 `conda run -n <env> python -c "import sys; print(sys.executable)"` 输出的解释器路径写入 `.vscode/settings.json` 的 `python.defaultInterpreterPath` 键（合并写入，不覆盖其他配置）。
7. 删除 conda 环境前必须向用户确认。

## 备注

- 优先用 pip 装包；仅复杂二进制依赖（cudatoolkit、gdal、mkl 等）用 `conda install -n <env> <package> -y`。
- 环境名与其他项目的已有环境冲突时，改用 `<项目名>-<父目录名>` 并告知用户。
- `conda run` 输出被吞时追加 `--no-capture-output`。
- `conda` 命令不可用时，先定位安装路径（Windows：`where.exe conda` 及各盘 miniconda3/anaconda3；macOS/Linux：`which conda` 及 `~/miniconda3` 等），用全路径执行并提示用户 `conda init`。
