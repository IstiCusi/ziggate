# ziggate

A small Neovim plugin to quickly open files or directories inside **AnyZig** managed Zig versions.  
It integrates with `gx` and provides a command to browse AnyZig installations.

---

## Features

- `:OpenAnyZigDirectory <version>`: open the installation directory of a Zig version managed by AnyZig  
- `gx` integration: open links like `anyzig://0.15.1/lib/std.zig` directly inside Neovim  
- Respects:
  - [oil.nvim](https://github.com/stevearc/oil.nvim) if installed  
  - [nvim-tree](https://github.com/nvim-tree/nvim-tree.lua) if installed  
  - falls back to `:edit`

---

## Requirements

- [AnyZig](https://github.com/zigtools/anyzig) installed and initialized  
- Neovim `>=0.9`  

Optional:
- [oil.nvim](https://github.com/stevearc/oil.nvim)  
- [nvim-tree](https://github.com/nvim-tree/nvim-tree.lua)

---

## Installation

Using [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "yourusername/ziggate",
  config = function()
    -- no extra setup required
  end,
}

