local blink = require("blink.cmp")
local conform = require("conform")
local fidget = require("fidget")
local lazydev = require("lazydev")
local lint = require("lint")
local trouble = require("trouble")
local wk = require("which-key")

local autocmd = vim.api.nvim_create_autocmd

autocmd("LspAttach", {
  callback = function(args)
    wk.add({
      {
        buffer = args.buf,
        { "gD", vim.lsp.buf.declaration, desc = "Go to declaration" },
        { "gd", vim.lsp.buf.definition, desc = "Go to definition" },
        { "gh", vim.lsp.buf.hover, desc = "Hover docs" },
      },
    })
  end,
})

lazydev.setup()

local lsp_log = vim.lsp.log.get_filename()
local lsp_log_cap = 1024 * 1024
local lsp_log_stat = vim.uv.fs_stat(lsp_log)
if lsp_log_stat and lsp_log_stat.size > lsp_log_cap then
  local f = io.open(lsp_log, "rb")
  if f then
    f:seek("end", -lsp_log_cap)
    local tail = f:read(lsp_log_cap)
    f:close()
    local out = io.open(lsp_log, "wb")
    if out and tail then
      out:write(tail)
      out:close()
    end
  end
end

local log_stderr = vim.env.NVIM_LSP_STDERR == "1"
vim.lsp.log.set_format_func(function(level, ...)
  if vim.log.levels[level] < vim.lsp.log.get_level() then
    return nil
  end
  if not log_stderr and select(1, ...) == "rpc" and select(3, ...) == "stderr" then
    return nil
  end
  local info = debug.getinfo(2, "Sl")
  local parts = {
    string.format("[%s][%s] %s:%s", level, os.date("%F %H:%M:%S"), info.short_src, info.currentline),
  }
  for i = 1, select("#", ...) do
    local arg = select(i, ...)
    table.insert(parts, arg == nil and "nil" or vim.inspect(arg, { newline = " ", indent = "" }))
  end
  return table.concat(parts, "\t") .. "\n"
end)

vim.diagnostic.config({
  virtual_text = { prefix = "●", spacing = 1 },
  virtual_lines = false,
  signs = true,
  underline = true,
  update_in_insert = true,
})

vim.diagnostic.config({
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "",
      [vim.diagnostic.severity.WARN] = "",
      [vim.diagnostic.severity.INFO] = "",
      [vim.diagnostic.severity.HINT] = "",
    },
  },
})

local function is_opentofu_project(bufnr)
  local root = vim.fs.root(bufnr, { ".terraform.lock.hcl", ".git" })
  if not root then
    return false
  end

  if vim.env.USE_OPENTOFU then
    return true
  end

  if #vim.fn.glob(root .. "/*.tofu", false, true) > 0 then
    return true
  end

  local file = io.open(root .. "/.terraform.lock.hcl", "r")
  if file then
    local first_line = file:read("*l")
    file:close()
    if first_line and first_line:find("tofu init", 1, true) then
      return true
    end
  end

  return false
end

local server_configs = {
  astro = {},
  bashls = {},
  ccls = {},
  cssls = {},
  denols = { root_markers = { "deno.json", "deno.jsonc" }, single_file_support = false },
  elixirls = { cmd = { "elixir-ls" }, dialyzerEnabled = false },
  emmet_ls = {},
  eslint = {},
  fsautocomplete = {},
  gopls = { settings = { gopls = { gofumpt = true, analyses = { composites = false, structtag = false } } } },
  golangci_lint_ls = {},
  harper_ls = {
    filetypes = { "markdown", "toml", "typst" },
    settings = {
      ["harper-ls"] = {
        userDictPath = vim.fn.stdpath("data") .. "/harper-dict.txt",
        linters = { AvoidCurses = false, ToDoHyphen = false },
      },
    },
  },
  html = {
    settings = {
      html = {
        format = { templating = true, wrapLineLength = 120, wrapAttributes = "auto" },
        hover = { documentation = true, references = true },
      },
    },
    init_options = { provideFormatter = false },
  },
  lua_ls = {
    settings = {
      Lua = {
        runtime = { version = "LuaJIT" },
        diagnostics = { globals = { "vim" } },
        workspace = { library = vim.api.nvim_get_runtime_file("", true), checkThirdParty = false },
        telemetry = { enable = false },
        format = { enable = false },
      },
    },
  },
  nickel_ls = {},
  nixd = {
    on_init = function(client)
      local path = client.workspace_folders[1].name
      local nixd_json = io.open(path .. ".nixd.json")
      if nixd_json == nil then
        return
      end
      local contents = nixd_json:read()
      nixd_json:close()
      local overriden_settings = vim.json.decode(contents)
      client.config.settings = vim.tbl_deep_extend("force", client.config.settings, overriden_settings)
    end,
    cmd = { "nixd" },
    settings = {
      nixd = {
        formatting = { command = vim.env.USE_NIXFMT == "1" and { "nixfmt" } or { "alejandra" } },
      },
    },
  },
  pyright = {},
  r_language_server = {},
  ruff = {},
  rust_analyzer = {
    settings = { ["rust-analyzer"] = { cargo = { buildScripts = { enable = true } }, procMacro = { enable = true } } },
  },
  sourcekit = {
    filetypes = { "swift", "objcpp", "objc" },
    capabilities = { workspace = { didChangeWatchedFiles = { dynamicRegistration = true } } },
  },
  superhtml = {},
  svelte = {},
  terraformls = {
    root_dir = function(bufnr, on_dir)
      if not is_opentofu_project(bufnr) then
        on_dir(vim.fs.root(bufnr, { ".terraform.lock.hcl", ".git" }))
      end
    end,
  },
  tinymist = { settings = { formatterMode = "typstyle", exportPdf = "onSave" } },
  tofu_ls = {
    root_dir = function(bufnr, on_dir)
      if is_opentofu_project(bufnr) then
        on_dir(vim.fs.root(bufnr, { ".terraform.lock.hcl", ".git" }))
      end
    end,
  },
  ts_ls = { root_markers = { "package.json" }, single_file_support = false },
  vala_ls = {},
  zls = {},
}

if vim.env.USE_OPENTOFU == "1" then
  vim.lsp.config["tofu_ls"] = { capabilities = blink.get_lsp_capabilities({}) }
  vim.lsp.enable("tofu_ls")
else
  vim.lsp.config["terraformls"] = { capabilities = blink.get_lsp_capabilities({}) }
  vim.lsp.enable("terraformls")
end

vim.g.zig_fmt_parse_errors = 0

for server, cfg in pairs(server_configs) do
  cfg.capabilities = blink.get_lsp_capabilities(cfg.capabilities or {})
  vim.lsp.config[server] = cfg
  vim.lsp.enable(server)
end

blink.setup({
  enabled = function()
    return not vim.tbl_contains({ "DressingInput" }, vim.bo.filetype)
      and vim.bo.buftype ~= "prompt"
      and vim.b.completion ~= false
  end,
  keymap = {
    ["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
    ["<C-e>"] = { "hide", "fallback" },
    ["<CR>"] = { "accept", "fallback" },
    ["<Tab>"] = { "select_next", "fallback" },
    ["<S-Tab>"] = { "select_prev", "fallback" },
    ["<Up>"] = { "select_prev", "fallback" },
    ["<Down>"] = { "select_next", "fallback" },
    ["<C-p>"] = { "snippet_forward", "fallback" },
    ["<C-n>"] = { "snippet_backward", "fallback" },
    ["<C-b>"] = { "scroll_documentation_up", "fallback" },
    ["<C-f>"] = { "scroll_documentation_down", "fallback" },
  },
  appearance = { use_nvim_cmp_as_default = true },
  completion = {
    accept = {
      create_undo_point = true,
      auto_brackets = {
        enabled = true,
        kind_resolution = { enabled = true, blocked_filetypes = { "typescriptreact", "javascriptreact", "vue" } },
        semantic_token_resolution = { enabled = true, timeout_ms = 200 },
      },
    },
    list = { selection = {
      preselect = function(ctx)
        return ctx.mode ~= "cmdline"
      end,
    } },
    menu = { draw = { columns = { { "kind_icon" }, { "label", "label_description", gap = 1 }, { "kind" } } } },
    documentation = { auto_show = true, auto_show_delay_ms = 500 },
    ghost_text = { enabled = true },
  },
  sources = {
    default = { "lazydev", "lsp", "path", "snippets", "buffer" },
    providers = {
      lazydev = { name = "LazyDev", fallbacks = { "lsp" }, module = "lazydev.integrations.blink" },
    },
  },
  signature = { enabled = true },
})

conform.setup({
  default_format_opts = { lsp_format = "fallback" },
  format_on_save = { lsp_format = "fallback", timeout_ms = 500 },
  formatters = {
    prettier = function()
      local prettier_cmd = vim.fn.exepath("prettier")
      if prettier_cmd == "" then
        prettier_cmd = vim.fn.exepath("prettier-default-config")
      end
      return { command = prettier_cmd }
    end,
  },
  formatters_by_ft = {
    astro = { "prettier" },
    asm = { "asmfmt" },
    bzl = { "buildifier" },
    css = { "prettier" },
    sql = { "sqlfluff" },
    graphql = { "prettier" },
    handlebars = { "prettier" },
    html = { "prettier" },
    javascript = { "prettier" },
    javascriptreact = { "prettier" },
    json = { "prettier" },
    jsonc = { "prettier" },
    less = { "prettier" },
    lua = { "stylua" },
    markdown = { "prettier" },
    ["markdown.mdx"] = { "prettier" },
    python = { "black" },
    scss = { "prettier" },
    sh = { "shfmt", "shellharden" },
    tex = { "latexindent" },
    typescript = { "prettier" },
    typescriptreact = { "prettier" },
    vue = { "prettier" },
    yaml = { "prettier" },
  },
})

lint.linters_by_ft = {
  bzl = { "buildifier" },
  c = { "cppcheck" },
  cpp = { "cppcheck" },
  elixir = { "credo" },
  gitcommit = { "gitlint" },
  nix = { "statix" },
  python = { "mypy" },
  tex = { "chktex" },
  rust = { "clippy" },
  ["*"] = { "editorconfig-checker" },
}
vim.api.nvim_create_autocmd({ "BufWritePost", "BufEnter" }, {
  callback = function()
    lint.try_lint()
  end,
})

fidget.setup({
  progress = { display = { render_limit = 10, done_icon = "󰄬" } },
})

trouble.setup({})

wk.add({
  { "<Leader>x", group = "Diagnostics" },
  { "<Leader>xx", "<cmd>Trouble diagnostics toggle<CR>", desc = "Toggle diagnostics" },
  { "<Leader>xq", "<cmd>TroubleToggle quickfix toggle<CR>", desc = "Toggle quickfixes" },
})
