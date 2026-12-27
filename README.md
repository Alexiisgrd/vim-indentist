# vim-indentist

English | [French](README.fr.md)

**Indent guides drawn with `|` in the code**, at each level of indent, so you
see which lines are in the same block. For every Vim from 8.0 on.

![guides in Lua and Python](assets/guides.png)

```
function M.brew(beans, water)
| if beans > 0 then
| | for i = 1, beans do
| | | local cup = grind(i)
| | end
| end
| return water
end
```

- **The text is not changed**: the guides are spaces of the indent that Vim
  shows as `|`.
- **The width of each file**: a guide every `shiftwidth` columns, so 2 in a
  Puppet file and 4 in a Python file. With
  [vim-dent-o-matic](https://github.com/Alexiisgrd/vim-dent-o-matic), which
  finds the width a file uses, the guides follow it too.
- **Only where it helps**: the files you edit, not help, text, Markdown or the
  windows of other plugins.
- **Leaves the files that hide text alone**: JSON or Markdown syntaxes that
  conceal quotes or stars keep them.
- **Works with** [vim-tuner](https://github.com/Alexiisgrd/vim-tuner) for the
  options. It is not needed.
- **Plain ASCII**, in the colors of your color scheme.
- Tested on Vim 8.0.0000 and on Vim 9.

## Screenshots

| Vim 8.0.0000, alone | The options in vim-tuner |
| --- | --- |
| ![Vim 8.0](assets/vim80.png) | ![tuner](assets/tuner.png) |

## Installation

The repository follows the standard plugin layout, so any method works.

### [Pathogen](https://github.com/tpope/vim-pathogen)

```sh
cd ~/.vim/bundle
git clone https://github.com/Alexiisgrd/vim-indentist.git
```

Then run `:Helptags` once to build the help tags.

### Vim 8 native packages

No plugin manager needed (see `:help packages`):

```sh
mkdir -p ~/.vim/pack/plugins/start
cd ~/.vim/pack/plugins/start
git clone https://github.com/Alexiisgrd/vim-indentist.git
vim -u NONE -c 'helptags vim-indentist/doc' -c q
```

### [vim-plug](https://github.com/junegunn/vim-plug)

```vim
Plug 'Alexiisgrd/vim-indentist'
```

Then `:PlugInstall`.

### [Vundle](https://github.com/VundleVim/Vundle.vim)

```vim
Plugin 'Alexiisgrd/vim-indentist'
```

Then `:PluginInstall`.

### [minpac](https://github.com/k-takata/minpac)

```vim
call minpac#add('Alexiisgrd/vim-indentist')
```

Then `:call minpac#update()`.

### [dein.vim](https://github.com/Shougo/dein.vim)

```vim
call dein#add('Alexiisgrd/vim-indentist')
```

Then `:call dein#install()`.

### Manually

Copy `plugin/`, `autoload/` and `doc/` into `~/.vim/` (or `vimfiles\` on
Windows), then run `:helptags ~/.vim/doc`.

Your vimrc needs `filetype plugin on` (most vimrc files have it already).

## Usage

There is nothing to do: the guides show in the files you edit.

| Command | |
| --- | --- |
| `:Indentist` | show or hide the guides of the current buffer |
| `:Indentist on`, `:Indentist off` | show them (even in a file type without guides), hide them |

No key is mapped. To map one:

```vim
nmap <Leader>i <Plug>(indentist)
```

## Configuration

The defaults:

```vim
let g:indentist_enabled = 1      " 0: only where :Indentist on was used
let g:indentist_char = '|'       " one ASCII character
let g:indentist_first = 1        " a guide in the first column too
let g:indentist_levels = 20      " the most levels with a guide
let g:indentist_cursor = 'inc'   " modes where the cursor line keeps its guides
let g:indentist_exclude = ['help', 'man', 'qf', 'text', 'netrw',
      \ 'treemendous', 'gitcommit', 'diff', 'markdown']
```

The guides take the color of the `Conceal` group: Vim draws them with it and
no other. With [vim-coolor](https://github.com/Alexiisgrd/vim-coolor), it is
the color of comments. To change it:

```vim
highlight Conceal ctermfg=240 ctermbg=NONE guifg=#585858 guibg=NONE
```

## Limits

- Empty lines have no guides: there is nothing to replace on them.
- Only an indent of spaces has guides. For tabs, Vim draws them itself:
  `set list listchars=tab:\|\ ` (add the other items you use).
- A file whose syntax hides text has no guides while `conceallevel` is 0, as
  that text would be hidden too. Elsewhere, the windows with guides have
  `conceallevel` 1.

Everything is in `:help indentist`.

## Running the tests

```sh
test/run.sh                 # with the vim in your PATH
test/run.sh /path/to/vim    # with another Vim, e.g. a Vim 8.0.0000 build
```

## License

MIT, see [LICENSE](LICENSE).
