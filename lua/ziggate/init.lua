local uv = vim.loop

-- Helper function: resolve the installation path of an AnyZig-managed Zig version
local function anyzig_resolve(version)
  local home = vim.env.HOME
  local appdata = home .. "/.local/share/anyzig"
  local hashstore = appdata .. "/hashstore"

  local fname = hashstore .. "/zig-" .. version
  local f = io.open(fname, "r")
  if not f then
    return nil, "Version " .. version .. " not found in hashstore"
  end
  local hash = f:read("*l")
  f:close()

  local zig_cache = vim.env.ZIG_GLOBAL_CACHE_DIR or (home .. "/.cache/zig")
  local install_path = zig_cache .. "/p/" .. hash

  if uv.fs_stat(install_path) then
    return install_path
  else
    return nil, "No installation directory under " .. install_path
  end
end

-- User command: open an AnyZig directory
vim.api.nvim_create_user_command("OpenAnyZigDirectory", function(opts)
  local version = opts.args
  if version == "" then
    print("Usage: :OpenAnyZigDirectory <zig-version>")
    return
  end

  local dir, err = anyzig_resolve(version)
  if not dir then
    vim.api.nvim_echo({{err, "ErrorMsg"}}, true, {})
    return
  end

  local esc = vim.fn.fnameescape(dir)

  -- prefer Oil
  if pcall(require, "oil") then
    vim.cmd("Oil " .. esc)
    return
  end

  -- or nvim-tree
  if pcall(require, "nvim-tree") then
    require("nvim-tree.api").tree.open(dir)
    return
  end

  -- otherwise fallback: :edit <dir>
  vim.cmd("edit " .. esc)
end, { nargs = 1 })

-- Helper: open a file inside an AnyZig version
local function open_anyzig_file(version, relpath)
  local dir, err = anyzig_resolve(version)
  if not dir then
    vim.api.nvim_echo({{err, "ErrorMsg"}}, true, {})
    return
  end

  local fullpath = dir .. relpath
  local esc = vim.fn.fnameescape(fullpath)

  -- prefer Oil
  if pcall(require, "oil") then
    vim.cmd("edit " .. esc)  -- Oil cannot open single files directly
    return
  end

  -- or nvim-tree
  if pcall(require, "nvim-tree") then
    require("nvim-tree.api").tree.open(fullpath)
    return
  end

  -- otherwise open normally
  vim.cmd("edit " .. esc)
end

-- gx mapping hook
vim.keymap.set("n", "gx", function()
  local link = vim.fn.expand("<cfile>")

  -- anyzig://0.15.1/lib/std/whatever.zig
  local version, relpath = link:match("^anyzig://([^/]+)(/.*)$")
  if version then
    open_anyzig_file(version, relpath)
  else
    -- fallback: real Neovim default (>=0.10)
    vim.ui.open(link)
  end
end, { noremap = true, silent = true })

-- Public API (optional, for testing/extension)
return {
  resolve = anyzig_resolve,
  open_file = open_anyzig_file,
}

