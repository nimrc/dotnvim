# AGENTS.md

本仓库直接位于 `~/.config/nvim`，对应 GitHub 仓库 `nimrc/dotnvim`（主分支 `main`），用于管理个人 Neovim v0.13+ 配置。修改本仓库时请遵守以下约束与流程。

## 1. 架构与管理原则

- **原生优先**：使用 Neovim 0.13 内置 `vim.pack`（禁止引入 `lazy.nvim`、`packer` 等第三方插件管理器）和原生 `vim.lsp.config` / `vim.lsp.enable`。
- **单文件简洁**：在配置规模可控前保持单文件 `init.lua`，避免过早拆分成大量碎文件；若未来拆出 `lua/` 子模块，需同步调整 `<leader>r` 热加载逻辑以清理 `package.loaded`。
- **无敏感信息**：禁止在 `init.lua`、`nvim-pack-lock.json` 或文档中写入 API Key、Token 或机器私有路径；所有模型凭据通过环境变量或 `~/.omp` 本地状态读取。
- **幂等热加载**：所有 `nvim_create_autocmd` 必须绑定显式 `augroup` 且首条使用 `{ clear = true }`，确保反复按 `Space + r`（`:source ~/.config/nvim/init.lua`）不会产生重复 autocmd；跨重载保留的状态挂在 `_G` 命名字段（如 `_G._user_term`）。

## 2. 插件管理流程（`vim.pack`）

### 新增插件
1. 在 `init.lua` 的 `vim.pack.add({ ... }, { confirm = false })` 中使用标准 `https://github.com/<owner>/<repo>` URL（需要锁定大版本时使用 `{ src = "...", version = vim.version.range("1.*") }`）。
2. 运行一次 `nvim --headless -c 'qa!'` 拉取插件并生成更新后的 `nvim-pack-lock.json`。
3. 检查 `nvim-pack-lock.json`：确认新增条目的 `src` 是通用 `https://github.com/...` URL，而非被本机 git `insteadOf` 改写后的自定义 SSH 别名，如被改写需手动规范化回 `https://github.com/...`。

### 删除插件
- Neovim 0.13 首次调用 `vim.pack` 时会按 `nvim-pack-lock.json` 对齐安装磁盘插件。**不要只删 `init.lua` 里的条目**，必须同时执行：
  ```sh
  nvim --headless -c 'lua vim.pack.del({ "<plugin-name>" })' -c 'qa'
  ```
  确认磁盘目录（`~/.local/share/nvim/site/pack/core/opt/<plugin-name>`）与 `nvim-pack-lock.json` 均已移除。

### 升级插件
- 在 Neovim 内执行 `:lua vim.pack.update()`，确认更新无回归后提交更新的 `nvim-pack-lock.json`。

## 3. 快捷键与兼容约定

- `mapleader` 和 `maplocalleader` 均为 `" "`（Space），且必须在所有 `<leader>` 映射之前设置。
- 键位命名空间分工（避免前缀重叠导致 `timeoutlen` 延迟）：
  - 单键动作：`<leader>e`（文件树）、`<leader>f`（找文件）、`<leader>g`（全文搜）、`<leader>b`（Buffer）、`<leader>/`（行搜索）、`<leader>o`（最近文件）、`<leader>r`（热加载）
  - 分组前缀：`<leader>a*`（AI）、`<leader>c*`（Code / LSP）、`<leader>h*`（Git Hunk）
  - 新增分组需同步在 `which-key` 的 `wk.add({ ... })` 中注册分组名。
- **终端模式键位隔离**：普通分屏终端的 `t` 模式映射（`<Esc><Esc>`、`<C-h/j/k/l>`）必须在 `TermOpen` 中仅对非浮窗（`vim.api.nvim_win_get_config(0).relative == ""`）做 buffer-local 绑定，避免拦截 `fzf-lua` 浮窗的 `Ctrl + j/k`。
- **透明背景**：保持 `ColorScheme` autocmd 对主窗口、浮窗、分割线及 `nvim-tree` 清除 `bg`/`ctermbg` 且保留 `fg`。

## 4. 变更验证清单

每次修改 `init.lua` 或 `nvim-pack-lock.json` 后、提交前，至少运行以下验证：

```sh
# 1. 冷启动与热加载校验
nvim --headless -c 'lua assert(vim.g.colors_name == "codedark"); vim.fn.maparg(" r", "n", false, true).callback(); print("OK")' -c 'qa!'

# 2. 快捷键冲突与重复校验（要求 No overlapping / No duplicate）
nvim --headless '+silent checkhealth which-key' '+sleep 500m' '+%print' '+qa!'
```

- 改动 LSP / 补全 / 格式化 / Treesitter 时：额外在临时目录用 `.go`（含 `go.mod`）和 `.py` 文件验证 LSP 挂载、缩进、Treesitter 激活与 `:w` 自动格式化，完成后清理临时目录。
- 改动 `nvim-tree` 自动开关逻辑时：额外验证无参数、单文件（`:q` 自动退出）、目录参数（不误退）以及关闭浮窗（不误退）场景。
- 改动 AI Agent 配置时：验证 ACP 握手建会话与 CLI 终端开关。

## 5. 文档更新规范

**文档必须与配置保持单一事实来源（Single Source of Truth），禁止代码改了文档不改。**

### 必须更新 `README.md` 的触发条件
发生以下任一变更时，**在同一提交内同步更新 `README.md`**（使用中文）：
- 新增、替换或删除插件 → 更新插件总数、插件列表表格及对应外部依赖安装命令；
- 新增、修改或删除快捷键 → 更新快捷键速查表，确保与 `init.lua` 实际映射及 `which-key` 分组完全一致；
- 修改语言支持（LSP、formatter、Treesitter 解析器、缩进规则）→ 更新「环境要求」「新机器安装」与「核心行为说明」；
- 修改启动/退出/终端/AI Agent 交互行为 → 更新「核心行为说明」与「常用命令」。

### 必须更新 `AGENTS.md` 的触发条件
- 变更目录结构（例如从单文件拆分为 `lua/` 模块）、插件管理方式、键位命名空间约定、验证步骤或远端同步目标时，同步更新 `AGENTS.md`。

### 个人笔记同步（按需）
- 如用户要求同步到 Notion，更新个人工作区中的 **「Neovim 配置总结」** 页面（页面锁定时先解锁再更新正文）。

## 6. 提交与推送

1. 检查 `git status` 与 `git diff nvim-pack-lock.json`（确认无私有 SSH 别名或意外文件）。
2. 提交信息简洁明确，说明配置变更与同步的文档（例如 `Add lualine and update README`）。
3. 推送到 `origin/main`：`git push origin main`。
