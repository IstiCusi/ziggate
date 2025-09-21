local uv = vim.loop

-- Hilfsfunktion: Pfad zu einer Anyzig-Version finden
local function anyzig_resolve(version)
  local home = vim.env.HOME
  local appdata = home .. "/.local/share/anyzig"
  local hashstore = appdata .. "/hashstore"

  local fname = hashstore .. "/zig-" .. version
  local f = io.open(fname, "r")
  if not f then
    return nil, "Version " .. version .. " nicht im hashstore gefunden"
  end
  local hash = f:read("*l")
  f:close()

  local zig_cache = vim.env.ZIG_GLOBAL_CACHE_DIR or (home .. "/.cache/zig")
  local install_path = zig_cache .. "/p/" .. hash

  if uv.fs_stat(install_path) then
    return install_path
  else
    return nil, "Kein Installationsordner unter " .. install_path
  end
end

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

  -- bevorzugt Oil
  if pcall(require, "oil") then
    vim.cmd("Oil " .. esc)
    return
  end

  -- oder nvim-tree
  if pcall(require, "nvim-tree") then
    require("nvim-tree.api").tree.open(dir)
    return
  end

  -- sonst Fallback: :edit <dir>
  vim.cmd("edit " .. esc)
end, { nargs = 1 })



-- Öffne ein File innerhalb einer AnyZig-Version
local function open_anyzig_file(version, relpath)
  local dir, err = anyzig_resolve(version)
  if not dir then
    vim.api.nvim_echo({{err, "ErrorMsg"}}, true, {})
    return
  end

  local fullpath = dir .. relpath
  local esc = vim.fn.fnameescape(fullpath)

  -- bevorzugt Oil
  if pcall(require, "oil") then
    vim.cmd("edit " .. esc)  -- Oil kann keine einzelnen Files öffnen
    return
  end

  -- oder nvim-tree
  if pcall(require, "nvim-tree") then
    require("nvim-tree.api").tree.open(fullpath)
    return
  end

  -- sonst normal öffnen
  vim.cmd("edit " .. esc)
end


vim.keymap.set("n", "gx", function()
  local link = vim.fn.expand("<cfile>")

  -- anyzig://0.15.1/lib/irgendwas.zig
  local version, relpath = link:match("^anyzig://([^/]+)(/.*)$")
  if version then
    open_anyzig_file(version, relpath)
  else
    -- Fallback: normales gx
    vim.api.nvim_feedkeys("gx", "n", false)
  end
end, { noremap = true, silent = true })
