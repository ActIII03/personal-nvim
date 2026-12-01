# Neovim guide

My Neovim 0.12 setup: how it's laid out, every custom key, and how to move around and fold code by
**block** (functions, calls, arguments). It works in any language with a tree-sitter parser, including
Strudel (`.strudel`).

**Leader is `,`**. In this guide `,ff` means "press `,` then `f` then `f`". To find any key from inside
nvim, press `,fk` (fuzzy-search every mapping with its description) or run `:map ]f`.

## Layout

```
init.lua                      → require("devsetup")
lua/devsetup/
  init.lua                    load order: remap → lazy → set
  remap.lua                   general keymaps (leader = ,)
  set.lua                     editor options
  lazy.lua                    plugin manager bootstrap; imports every file in pkgs/
  pkgs/*.lua                  plugin specs, one file per area:
    completion.lua            nvim-cmp + LuaSnip + friendly-snippets
    lsp-tools.lua             telescope, lsp-zero, mason, lspsaga (LSP keymaps live here)
    treesitter.lua            nvim-treesitter, block text objects, sticky context header
    linters-formatters.lua    nvim-lint (only installed linters) + conform (format on save)
    debug-tools.lua           nvim-dap (+ ui, virtual text)
    note-takin.lua            obsidian vault, markdown render, images
    ui.lua / themes.lua / nvim-tree.lua / utility.lua / tidalcycles.lua
after/plugin/*.lua            setup that runs after plugins load:
  treesitter.lua              parser list, highlighting, folding
  strudel.lua                 .strudel filetype + rustel LSP
  telescope.lua  dap.lua  dap-ui.lua  colorscheme.lua  fugitive.lua  undotree.lua
lazy-lock.json                pinned plugin commits (commit it with config changes)
```

## Blocks: fold, select, jump

All of this is driven by tree-sitter, so it understands code structure instead of indentation.

### Folding (built-in keys)

Everything opens **unfolded**. A closed fold shows its first line, still syntax-coloured.

| Key | Does |
|---|---|
| `za` | toggle the fold under the cursor |
| `zc` / `zo` | close / open one level |
| `zC` / `zO` | close / open all levels under the cursor |
| `zM` / `zR` | close / open **everything** in the file |
| `zMzv` | fold everything **except the block you're in** (focus mode) |
| `zm` / `zr` | fold one more / one less level across the file |
| `zj` / `zk` | jump to the next / previous fold |
| `[z` / `]z` | jump to the start / end of the current open fold |

In Strudel, a multi-line `stack(...)`, an options object `{ ... }`, and a `define(..., function () {...})`
each fold as one block.

### Select by syntax (built-in, Neovim 0.12)

From visual mode (`v`), grow or shrink the selection one syntax node at a time:

| Key (visual) | Does |
|---|---|
| `an` | expand to the parent node (press again to keep growing) |
| `in` | shrink back to a child node |
| `]n` / `[n` | select the next / previous sibling node |

Example: put the cursor on `400` in `{ hpf: 400 }`, press `v`, then `an` `an` `an`: number → `hpf: 400` →
the whole `{ ... }` → the call.

### Block text objects (nvim-treesitter-textobjects)

Use them after an operator (`d` delete, `c` change, `y` yank, `v` select, `=` indent). `a…` = around (whole
thing), `i…` = inside (body / contents only). If the cursor isn't in one yet, the next one on the line is used.

| Object | Around / inside | Example |
|---|---|---|
| function | `af` / `if` | `daf` deletes the whole function, `cif` rewrites its body |
| call | `ak` / `ik` | `yik` yanks a call's arguments, `vak` selects the call |
| argument | `aa` / `ia` | `daa` removes an argument **and** its comma, `cia` changes just it |
| block `{ }` | `ao` / `io` | `vio` selects inside the braces |
| class | `aC` / `iC` | |
| comment | `a/` | `da/` deletes a comment |

> In a method chain like `s("hh*8").gain(.6).topsBus({...})`, `ak` on `topsBus` selects the **chain up
> to that call** (in JS each `.method()` wraps everything before it). `ik` is just that call's `(...)`.

### Jump between blocks

| Key | Jumps to |
|---|---|
| `]f` / `[f` | next / previous function start (`]F` / `[F` = end) |
| `]k` / `[k` | next / previous call start (`]K` / `[K` = end) |
| `]o` / `[o` | next / previous `{ }` block (`]O` / `[O` = end) |
| `[x` | top of the block you're in (when the sticky header is showing) |
| `<C-o>` / `<C-i>` | back / forward through those jumps |

Counts work: `3]k` skips three calls.

### Swap arguments

| Key | Does |
|---|---|
| `,a` | swap the argument under the cursor with the next one |
| `,A` | swap it with the previous one |

### Where am I?

- **Sticky header** (treesitter-context): when the start of the block you're in scrolls off-screen, its
  first line(s) stay pinned at the top. Toggle with `,tc`.
- **Breadcrumbs** (barbecue): `file › function › …` at the top of the window, for languages whose LSP
  reports symbols. `,fs` lists every symbol in the file.

## Keymaps

### Files & search
| Key | Does |
|---|---|
| `,ff` | find files |
| `,fg` | live grep in the project |
| `,fb` | open buffers |
| `,fh` | help tags |
| `,fs` | symbols in this file (LSP) |
| `,fk` | **search all keymaps** |
| `,e` | toggle file tree |
| `,pv` | file tree, revealing the current file |
| `,u` | undo tree |
| `,gs` | git status (fugitive) |

### Editing
| Key | Does |
|---|---|
| `J` / `K` (visual) | move selected lines down / up |
| `J` (normal) | join lines, cursor stays put |
| `,p` (visual) | paste over a selection without losing the yank |
| `,y` / `,Y` | yank to the system clipboard (selection / line) |
| `,d` | delete without touching the yank |
| `,s` | rename the word under the cursor everywhere in the file |
| `,x` | `chmod +x` the current file |
| `<C-d>` / `<C-u>`, `n` / `N` | scroll / search, keeping the cursor centred |
| `<C-k>` / `<C-j>` | next / previous quickfix item |
| `,k` / `,j` | next / previous location-list item |

### Windows
| Key | Does |
|---|---|
| `,ws` / `,wh` | split vertical / horizontal |
| `,q` | close window |
| `<C-Arrows>` | resize |

### LSP (in buffers with a language server)
| Key | Does |
|---|---|
| `K` | hover docs (Lspsaga) |
| `gd` | go to definition |
| `,pd` | peek definition in a float |
| `<C-h>` (insert) | signature help |
| `[d` / `]d` | previous / next diagnostic |
| `,vd` | diagnostics for this line |
| `,vca` | code action |
| `,vrr` | references |
| `,vrn` | rename symbol |
| `,vws` | workspace symbols |

### Completion (insert mode)
| Key | Does |
|---|---|
| `<C-Space>` | open the menu |
| `<Tab>` / `<S-Tab>` | next / previous item, or jump through snippet fields |
| `<CR>` | accept |
| `<C-d>` / `<C-u>` | scroll the docs window |

### Format & lint
| Key | Does |
|---|---|
| (on save) | conform formats the file if a formatter is installed for it |
| `,l` | format now (falls back to the LSP formatter) |
| `,f` | format with the LSP |
| `,ll` | lint now |

### Debugging (Python / debugpy)
| Key | Does |
|---|---|
| `,du` | start / continue |
| `,do` / `,di` / `,df` | step over / into / out |
| `,tb` / `,db` | toggle / set breakpoint |
| `,lp` | log point |
| `,dr` / `,dl` | REPL / run last |
| `,dq` | toggle the debug UI |

### Notes (Obsidian vault `~/Documents/me_notes`)
| Key | Does |
|---|---|
| `,oh` | open Home |
| `,on` | new note |
| `,oo` / `,os` | quick switch / search |
| `,ot` | today's daily note |
| `,ob` | backlinks |
| `,op` | paste an image from the clipboard |

## Strudel / rustel

`.strudel` files get their own `strudel` filetype (`after/plugin/strudel.lua`):

- Highlighting from the JavaScript parser. All the block folding, selection and jumps above work.
- The **rustel LSP** (`rustel-dev lsp`): completion after `.` and inside sound/scale/chord strings, `K`
  hover docs, `<C-h>` parameter hints, live diagnostics. `:checkhealth vim.lsp` shows it.
- **Not** formatted or linted as JavaScript. Prettier would turn `'single'` quotes into `"double"`, and in
  Strudel `"..."` is mini-notation while `'...'` is plain text. See `~/Music/aminLib3r/DEVELOPMENT.md`.
- Known gap: the LSP doesn't read the global prebake, so helpers like `.drumBus()` show an
  `unknown function` warning in scenes. They still play.

## How do I…

**Add a plugin**: add a spec to the right `lua/devsetup/pkgs/*.lua` file (or a new file there; it's
auto-imported), restart, and `:Lazy` installs it. Commit `lazy-lock.json` with it.

**Add a language server**: `:Mason` → install it (or add it to `ensure_installed` in `lsp-tools.lua`).
mason-lspconfig v2 enables installed servers automatically. For custom settings:
`vim.lsp.config("name", { settings = { ... } })`; `after/plugin/strudel.lua` is a worked example of a
server that isn't in Mason.

**Add a formatter or linter**: add it to `formatters_by_ft` / `wanted` in `linters-formatters.lua`, then
install the binary (`:Mason` or `paru`). Linters that aren't installed are skipped quietly, and conform
skips missing formatters.

**Add a tree-sitter parser**: add it to the list in `after/plugin/treesitter.lua`, or run `:TSInstall name`.

**Update plugins**: `:Lazy update`, try things out, then commit `lazy-lock.json`. If something breaks:
`git checkout lazy-lock.json` and `:Lazy restore` brings back the last working versions.

## Health checks

| Command | Shows |
|---|---|
| `:checkhealth` | everything (or `:checkhealth vim.lsp`, `vim.treesitter`, `lazy`) |
| `:Lazy` | plugins, load times, updates |
| `:Mason` | installed servers / tools |
| `:checkhealth vim.lsp` | servers attached to this buffer, and their config |
| `:messages` | recent errors |
| `:InspectTree` | the tree-sitter syntax tree (shows what `af` / `ak` / folds see) |
