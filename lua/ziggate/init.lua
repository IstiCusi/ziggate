local uv = vim.loop

-- Resolve the installation path of an AnyZig-managed Zig version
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

-- Open an AnyZig directory
local function open_anyzig_directory(version)
  local dir, err = anyzig_resolve(version)
  if not dir then
    vim.api.nvim_echo({{err, "ErrorMsg"}}, true, {})
    return
  end

  local esc = vim.fn.fnameescape(dir)

  if pcall(require, "oil") then
    vim.cmd("Oil " .. esc)
    return
  end

  if pcall(require, "nvim-tree") then
    require("nvim-tree.api").tree.open(dir)
    return
  end

  vim.cmd("edit " .. esc)
end

-- Open a file inside an AnyZig version
local function open_anyzig_file(version, relpath)
  local dir, err = anyzig_resolve(version)
  if not dir then
    vim.api.nvim_echo({{err, "ErrorMsg"}}, true, {})
    return
  end

  local fullpath = dir .. relpath
  local esc = vim.fn.fnameescape(fullpath)

  if pcall(require, "oil") then
    vim.cmd("edit " .. esc) -- Oil cannot open single files
    return
  end

  if pcall(require, "nvim-tree") then
    require("nvim-tree.api").tree.open(fullpath)
    return
  end

  vim.cmd("edit " .. esc)
end

-- User command: :OpenAnyZigDirectory <version>
vim.api.nvim_create_user_command("OpenAnyZigDirectory", function(opts)
  local version = opts.args
  if version == "" then
    print("Usage: :OpenAnyZigDirectory <zig-version>")
    return
  end
  open_anyzig_directory(version)
end, { nargs = 1 })

-- gx handler for anyzig:// links
vim.keymap.set("n", "gx", function()
  local link = vim.fn.expand("<cfile>")
  local version, relpath = link:match("^anyzig://([^/]+)(/.*)$")
  if version then
    open_anyzig_file(version, relpath)
  else
    -- fallback to default gx
    vim.api.nvim_feedkeys("gx", "n", false)
  end
end, { noremap = true, silent = true })

-- Export API (optional)
return {
  resolve = anyzig_resolve,
  open_dir = open_anyzig_directory,
  open_file = open_anyzig_file,
}
