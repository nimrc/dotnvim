# dotnvim

基于 Neovim v0.13+ 原生 `vim.pack` 管理的个人 Neovim 配置，面向 **Go / Python** 日常开发，集成 `omp`（ACP + CLI 双模式）AI Agent。

## 环境要求

- **Neovim** >= 0.13.0（依赖内置 `vim.pack` 与原生 `vim.lsp.config`）
- **终端**：支持真彩色、Nerd Font（显示文件图标）、透明度/模糊（如 Ghostty、WezTerm、Kitty、iTerm2）以及 Kitty 键盘协议 / CSI u（用于 `Ctrl + `` 开关终端）
- **外部工具**：
  - 搜索与预览：`fzf`、`rg`（ripgrep）、`bat`
  - Go：`go`、`gopls`、`goimports`、`gofmt`
  - Python：`python3`、`basedpyright-langserver`、`ruff`
  - Treesitter：`tree-sitter-cli` + C 编译器（`clang` / `gcc`）
  - AI Agent：`omp`（默认），可选 `pi`、`claude`、`codex`、`opencode`

## 新机器安装

```sh
# 1. 克隆到 Neovim 配置目录
git clone https://github.com/nimrc/dotnvim.git ~/.config/nvim

# 2. 安装外部依赖（macOS 示例）
brew install neovim fzf ripgrep bat ruff tree-sitter-cli
go install golang.org/x/tools/gopls@latest
go install golang.org/x/tools/cmd/goimports@latest
uv tool install basedpyright

# 3. 首次启动（vim.pack 自动按 nvim-pack-lock.json 安装全部插件）
nvim

# 4. 安装 Treesitter 语法解析器（在 nvim 内或无头执行）
nvim --headless -c 'lua require("nvim-treesitter").install({ "go", "gomod", "gosum", "gowork", "python", "yaml", "json", "toml", "bash" }):wait(120000)' -c 'qa!'
```

## 目录结构

```text
~/.config/nvim/
├── init.lua             # 全部配置入口
├── nvim-pack-lock.json  # vim.pack 插件版本锁文件
├── .gitignore
├── README.md            # 使用文档
└── AGENTS.md            # 仓库维护与文档更新规范
```

## 已安装插件（15 个）

| 插件 | 用途 | 关键配置 |
| :--- | :--- | :--- |
| `tomasiser/vim-code-dark` | 配色主题（VS Code Dark+） | `codedark` + `codedark_transparent = 1` + 透明背景高亮覆盖 |
| `nvim-tree/nvim-tree.lua` | 左侧文件树 | 禁用 `netrw`、宽 `30`、显示隐藏文件、自动展开定位当前文件、启动自动开、关闭最后编辑窗自动退 |
| `nvim-tree/nvim-web-devicons` | 文件图标 | `nvim-tree`、`fzf-lua`、`lualine`、`which-key` 共用 |
| `ibhagwan/fzf-lua` | 模糊搜索 | 文件、全文搜索、Buffer、当前行、历史文件、LSP 引用/诊断/符号 |
| `neovim/nvim-lspconfig` | LSP 配置 | `gopls`（`staticcheck`/`unusedparams`/`shadow`/`completeUnimported`）、`basedpyright`（`standard`）、`ruff`（关闭 hover 避免冲突） |
| `saghen/blink.cmp` (`1.*`) | 代码补全与签名提示 | 预编译 Rust 模糊匹配，`Tab`/`Shift+Tab` 选择、`Enter` 确认 |
| `stevearc/conform.nvim` | 保存自动格式化 | Go：`goimports` + `gofmt`；Python：`ruff_organize_imports` + `ruff_format` |
| `nvim-treesitter/nvim-treesitter` | AST 语法高亮与缩进 | `FileType` 自动启用 `vim.treesitter.start()` 与 `indentexpr` |
| `lewis6991/gitsigns.nvim` | 行边 Git 变更标记 | 逐块跳转、预览、暂存、回退、行 Blame |
| `nvim-mini/mini.pairs` | 括号自动配对 | 零依赖自动配对括号与引号 |
| `nvim-mini/mini.surround` | 环绕符号编辑 | 快速增删改括号/引号等环绕符号 |
| `folke/which-key.nvim` | 快捷键浮窗提示 | 按下前缀停顿 300ms 弹出可用键位提示 |
| `nvim-lualine/lualine.nvim` | 全局状态栏 | 单条底部状态栏，显示模式、Git 分支/diff、诊断、当前文件相对路径 |
| `olimorris/codecompanion.nvim` | AI Agent 集成 | 默认 `omp`（ACP 原生 Chat + CLI TUI 双模式），备选 `pi`、`claude_code`、`codex`、`opencode` |
| `nvim-lua/plenary.nvim` | 工具库依赖 | `codecompanion.nvim` 依赖 |

## 核心行为说明

- **Leader 键**：`Space`（`mapleader` 与 `maplocalleader`）
- **光标与外观**：全模式竖线光标（`guicursor = "a:ver25"`）、真彩色、显示行号、当前行高亮、固定符号列、不折行、新分屏开在右/下方。
- **透明背景**：自动清除主窗口、浮窗、分割线和 `nvim-tree` 背景色并监听 `ColorScheme`；需在终端设置中开启透明/毛玻璃才能看到半透明效果。
- **编辑与缩进**：与 macOS 系统剪贴板互通（`unnamedplus`）、持久化撤销（`undofile`）、默认 2 空格缩进；打开 `.go` 自动切换为真实 Tab（宽 4），打开 `.py` 自动切换为 4 空格。
- **文件树自动开关**：
  - `nvim` 或 `nvim <目录>`：启动自动打开并聚焦文件树；
  - `nvim <文件>`：左侧自动打开并定位到该文件，光标保持在编辑窗口；
  - 跳过 `gitcommit` / `gitrebase` 等特殊 buffer；
  - 关闭最后一个编辑窗口后自动退出 Neovim。
- **持久化底部终端**：`Ctrl + `` 开关底部 15 行终端，隐藏时保留后台 shell 会话与当前目录，再次按下恢复同一终端。

## 快捷键速查（`Leader = Space`）

### 通用与窗口
| 快捷键 | 模式 | 功能 |
| :--- | :--- | :--- |
| `Space + r` | Normal | 热加载 `init.lua` |
| `Esc` | Normal | 清除搜索高亮 |
| `Ctrl + h/j/k/l` | Normal / 终端 | 切换左 / 下 / 上 / 右窗口 |

### 文件树（`nvim-tree`）
| 快捷键 | 模式 | 功能 |
| :--- | :--- | :--- |
| `Space + e` | Normal | 开关左侧文件树 |
| `Enter` / `Tab` | 文件树内 | 打开文件并跳入编辑区 / 仅打开保留焦点在树内 |
| `a` / `d` / `r` / `x` / `c` / `p` | 文件树内 | 新建 / 删除 / 重命名 / 剪切 / 复制 / 粘贴 |
| `f` / `F` | 文件树内 | 实时过滤目录树 / 清除过滤 |
| `H` / `g?` | 文件树内 | 切换隐藏文件 / 查看文件树全部快捷键 |

### 模糊搜索（`fzf-lua`）
| 快捷键 | 模式 | 功能 |
| :--- | :--- | :--- |
| `Ctrl + p` / `Space + f` | Normal | 按文件名模糊查找文件 |
| `Space + g` | Normal | 全局文本搜索（live grep） |
| `Space + b` | Normal | 切换已打开 Buffer |
| `Space + /` | Normal | 当前文件内模糊搜索行 |
| `Space + o` | Normal | 最近打开的文件 |

### LSP 与代码补全
| 快捷键 | 模式 | 功能 |
| :--- | :--- | :--- |
| `gd` / `gD` / `gy` / `gi` | Normal | 跳转定义 / 声明 / 类型定义 / 实现 |
| `grr` / `K` | Normal | 模糊查找全部引用 / 悬停文档 |
| `Space + c + r` | Normal | 重命名符号 |
| `Space + c + a` | Normal / Visual | Code Action（快速修复 / 导包） |
| `Space + c + f` | Normal / Visual | 手动格式化（保存时自动触发） |
| `Space + c + d` / `Space + c + D` | Normal | 当前文件 / 全局诊断列表 |
| `Space + c + s` | Normal | 当前文件符号大纲 |
| `Tab` / `Shift + Tab` / `Enter` | Insert | 下一个 / 上一个 / 确认补全（`Ctrl + Space` 手动触发） |

### Git（`gitsigns`）
| 快捷键 | 模式 | 功能 |
| :--- | :--- | :--- |
| `]h` / `[h` | Normal | 跳到下一个 / 上一个变更块 |
| `Space + h + p` | Normal | 预览当前变更块 |
| `Space + h + s` | Normal | 暂存当前变更块 |
| `Space + h + r` | Normal | 回退当前变更块 |
| `gb` | Normal | 开关左侧逐行 Blame 面板（类似 `tig blame`，再按一次 `gb` 或 `q` 关闭；面板内 `s` 看 commit、`d` 看 diff、`r`/`R` 追溯提交及父提交） |
| `Space + h + B` | Normal | 查看当前行完整 commit Blame 浮窗 |
| `Space + h + l` | Normal | 开关当前行行尾实时 Blame 提示 |

### 终端
| 快捷键 | 模式 | 功能 |
| :--- | :--- | :--- |
| `Ctrl + `` | Normal / 终端 | 开关底部 15 行持久化终端 |
| `Esc Esc` | 终端 | 退出终端输入模式回到 Normal（保留单击 `Esc` 给 TUI 工具） |

### AI Agent（`codecompanion.nvim` + `omp`）
| 快捷键 | 模式 | 功能 |
| :--- | :--- | :--- |
| `Space + a + c` | Normal / Visual | 开关 `omp` ACP 原生 Chat Buffer |
| `Space + a + t` | Normal / Visual | 开关 `omp` CLI 侧边终端（TUI） |
| `Space + a + p` | Normal / Visual | 弹输入框向 CLI Agent 提问（Visual 自动带选区） |
| `Space + a + s` | Normal / Visual | 发送当前文件/选区给 CLI Agent（不切焦点） |
| `Space + a + a` | Normal / Visual | 打开 AI Action Palette |

## 常用命令

- **更新全部插件**：`:lua vim.pack.update()`
- **移除插件**（先删 `init.lua` 中的声明）：`:lua vim.pack.del({ "插件名" })`
- **切换其他 CLI Agent**：`:CodeCompanionCLI agent=pi`（支持 `pi`、`claude_code`、`codex`、`opencode`）
- **续接上次 CLI 会话**：`:CodeCompanionCLI Resume`（或 `:CodeCompanionCLI Resume agent=pi`）
- **在 CLI 终端中引用上下文**：输入 `#buffer`、`#selection`、`#diagnostics`、`#line`；按 `Esc Esc` 后在路径上按 `gf` 跳回代码文件
- **健康检查**：`:checkhealth which-key`、`:checkhealth blink.cmp`、`:checkhealth codecompanion`
