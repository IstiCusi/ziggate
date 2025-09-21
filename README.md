
# ziggate

A Neovim plugin that makes navigating AnyZig‑managed Zig versions seamless.
Combine it with **docpair.nvim** for side‑by‑side documentation and source browsing.

---

## Features

- `:OpenAnyZigDirectory <version>` – open the installation directory of the Zig version installed via AnyZig.
- `gx` integration – open links like `anyzig://0.15.1/lib/std.zig` straight from markdown or code files.
- Optionally works with explorers (Oil, NvimTree), or falls back to plain `:edit`.

---

## AnyZig

[AnyZig](https://github.com/marler8997/anyzig) is a tool that lets you install, fetch and switch between different versions of Zig easily.
ziggate uses AnyZig’s hashstore/cache layout to find so‑called “installed version directories” and open files or folders inside them.

---

## Integration with docpair.nvim

[docpair.nvim](https://github.com/fiki-fahrezi/docpair.nvim) (by IstiCusi) lets you keep long‑form explanations, notes or learning trails alongside your source code without cluttering the source. It stores sidecar `.documented/` files in your project.

Together, ziggate + docpair make for a powerful workflow:

| What you do | How they interact |
|-------------|--------------------|
| Write markdown docs (or comments) that reference implementation code | In a docpair sidecar file, you can include links or paths like `anyzig://0.15.1/lib/std.zig` to point to source files managed by AnyZig. Press `gx` in markdown or in the sidecar file and ziggate will open the correct file. |
| Document “standard library” or version‑specific APIs | In your releases or docs you can show snippets from the `std` implementations in the AnyZig version; docpair allows putting notes next to code; ziggate lets users browse into those versions. |
| Learning & teaching Zig | Use docpair for explanations, checklists, tutorials in sidecars; when code references needs to jump into AnyZig source (e.g. std lib, or custom version), ziggate opens it seamlessly. |

---

## Requirements

- [AnyZig](https://github.com/marler8997/anyzig) installed and set up.
- Neovim ≥ 0.9
- Optional: `docpair.nvim` for documentation pairing.
- Optional: Oil or NvimTree explorers, for better directory / file tree experience.

---

## Installation

Using `lazy.nvim`:

```lua
{
  "IstiCusi/ziggate",
  lazy = false,
  config = function()
        require("ziggate")
  end,
}
```

And for docpair:

```lua
{
  "IstiCusi/docpair.nvim",
  main = "docpair",
  lazy = false,
  opts = { info_filetype = "markdown" },
  config = true,
}
```

---

## Usage

### Command

```vim
:OpenAnyZigDirectory 0.15.1
```

Opens the directory of AnyZig version `0.15.1`.

### `gx` mapping

In markdown (or any file), if you write:

```
anyzig://0.15.1/lib/std.zig
```

With cursor on that link, press `gx`, then ziggate opens that file (in code buffer or explorer if available).

Also works inside docpair’s sidecar note files, so you can reference source from your docs.

---

## Example / Use Case

You have:

- A project with some Zig code.
- A sidecar note in docpair: `./.documented/lib_utils_info.md` where you describe how your utility library wraps `std.fs`.
- Inside the note you include:

  ```markdown
  If you look inside AnyZig’s `std` for version `0.15.1`, file `lib/std/fs/path.zig`, you’ll see how relative paths are resolved:
  ```

  In markdown or info you can write:

  ```
  anyzig://0.15.1/lib/std/fs/path.zig
  ```

- Press `gx` while in docpair note → ziggate opens `path.zig` in your editor, letting you immediately inspect implementation.

---

## License

MIT
