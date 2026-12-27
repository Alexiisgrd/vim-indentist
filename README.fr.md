# vim-indentist

[English](README.md) | Français

**Des guides d'indentation dessinés avec des `|` dans le code**, à chaque
niveau, pour voir quelles lignes sont dans le même bloc. Pour tous les Vim
depuis 8.0.

![guides en Lua et en Python](assets/guides.png)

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

- **Le texte n'est pas modifié** : les guides sont des espaces de
  l'indentation que Vim montre comme des `|`.
- **La largeur de chaque fichier** : un guide toutes les `shiftwidth`
  colonnes, donc 2 dans un fichier Puppet et 4 dans un fichier Python. Avec
  [vim-dent-o-matic](https://github.com/Alexiisgrd/vim-dent-o-matic), qui
  trouve la largeur qu'utilise un fichier, les guides la suivent aussi.
- **Seulement là où ça aide** : les fichiers que vous éditez, pas l'aide, le
  texte, le Markdown ni les fenêtres des autres plugins.
- **Respecte les fichiers qui cachent du texte** : les syntaxes JSON ou
  Markdown qui cachent des guillemets ou des étoiles les gardent.
- **Marche avec** [vim-tuner](https://github.com/Alexiisgrd/vim-tuner) pour
  les options. Il n'est pas nécessaire.
- **ASCII pur**, aux couleurs de votre thème.
- Testé sur Vim 8.0.0000 et sur Vim 9.

## Captures d'écran

| Vim 8.0.0000, seul | Les options dans vim-tuner |
| --- | --- |
| ![Vim 8.0](assets/vim80.png) | ![tuner](assets/tuner.png) |

## Installation

Le dépôt suit l'organisation habituelle des plugins : toutes les méthodes
conviennent.

### [Pathogen](https://github.com/tpope/vim-pathogen)

```sh
cd ~/.vim/bundle
git clone https://github.com/Alexiisgrd/vim-indentist.git
```

Lancez ensuite `:Helptags` une fois pour créer les index de l'aide.

### Paquets natifs de Vim 8

Aucun gestionnaire de plugins n'est nécessaire (voir `:help packages`) :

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

Puis `:PlugInstall`.

### [Vundle](https://github.com/VundleVim/Vundle.vim)

```vim
Plugin 'Alexiisgrd/vim-indentist'
```

Puis `:PluginInstall`.

### [minpac](https://github.com/k-takata/minpac)

```vim
call minpac#add('Alexiisgrd/vim-indentist')
```

Puis `:call minpac#update()`.

### [dein.vim](https://github.com/Shougo/dein.vim)

```vim
call dein#add('Alexiisgrd/vim-indentist')
```

Puis `:call dein#install()`.

### À la main

Copiez `plugin/`, `autoload/` et `doc/` dans `~/.vim/` (ou `vimfiles\` sous
Windows), puis lancez `:helptags ~/.vim/doc`.

Votre vimrc a besoin de `filetype plugin on` (la plupart l'ont déjà).

## Utilisation

Il n'y a rien à faire : les guides se montrent dans les fichiers que vous
éditez.

| Commande | |
| --- | --- |
| `:Indentist` | montrer ou cacher les guides du tampon courant |
| `:Indentist on`, `:Indentist off` | les montrer (même dans un type de fichier sans guides), les cacher |

Aucune touche n'est associée. Pour en associer une :

```vim
nmap <Leader>i <Plug>(indentist)
```

## Configuration

Les valeurs par défaut :

```vim
let g:indentist_enabled = 1      " 0 : seulement là où :Indentist on a servi
let g:indentist_char = '|'       " un seul caractère ASCII
let g:indentist_first = 1        " un guide dans la première colonne aussi
let g:indentist_levels = 20      " le nombre de niveaux au plus avec un guide
let g:indentist_cursor = 'inc'   " modes où la ligne du curseur garde ses guides
let g:indentist_exclude = ['help', 'man', 'qf', 'text', 'netrw',
      \ 'treemendous', 'gitcommit', 'diff', 'markdown']
```

Les guides prennent la couleur du groupe `Conceal` : Vim les dessine avec lui
et aucun autre. Avec [vim-coolor](https://github.com/Alexiisgrd/vim-coolor),
c'est la couleur des commentaires. Pour la changer :

```vim
highlight Conceal ctermfg=240 ctermbg=NONE guifg=#585858 guibg=NONE
```

## Limites

- Les lignes vides n'ont pas de guides : il n'y a rien à remplacer.
- Seule une indentation faite d'espaces a des guides. Pour les tabulations,
  Vim les dessine lui-même : `set list listchars=tab:\|\ ` (ajoutez les autres
  éléments que vous utilisez).
- Un fichier dont la syntaxe cache du texte n'a pas de guides tant que
  `conceallevel` vaut 0, car ce texte serait caché aussi. Ailleurs, les
  fenêtres avec des guides ont `conceallevel` à 1.

Tout est dans `:help indentist` (en français : le fichier
`doc/indentist.frx`).

## Lancer les tests

```sh
test/run.sh                 # avec le vim de votre PATH
test/run.sh /path/to/vim    # avec un autre Vim, par exemple un Vim 8.0.0000
```

## Licence

MIT, voir [LICENSE](LICENSE).
