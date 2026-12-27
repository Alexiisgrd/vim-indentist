" indentist.vim - indent guides drawn with | in the code
" Requires: Vim 8.0 or later, with +conceal.
" License:  MIT (see LICENSE)

if exists('g:loaded_indentist') || &compatible || v:version < 800
  finish
endif
let g:loaded_indentist = 1

let s:save_cpo = &cpo
set cpo&vim

command! -bar -nargs=? -complete=custom,indentist#complete Indentist
      \ call indentist#command(<q-args>)
nnoremap <silent> <Plug>(indentist) :<C-u>Indentist<CR>

augroup indentist
  autocmd!
  autocmd VimEnter * call indentist#refresh()
  autocmd BufWinEnter,WinEnter,FileType * call indentist#update()
  autocmd Syntax * call indentist#syntax(str2nr(expand('<abuf>')))
  " The width of a level: also set by vim-dent-o-matic, which sends
  " "User DentOMaticChanged" when it changes it.
  autocmd OptionSet shiftwidth,tabstop
        \ call indentist#update_buffer(bufnr('%'))
  autocmd User DentOMaticChanged call indentist#update_buffer(bufnr('%'))
augroup END

" Options shown in vim-tuner (:Tuner). vim-tuner is not needed: this only
" fills a dictionary.
if !exists('g:tuner_registry')
  let g:tuner_registry = {}
endif
let g:tuner_registry['vim-indentist'] = {
      \ 'description': 'Indent guides drawn with | in the code (:Indentist).',
      \ 'description_fr': 'Guides d''indentation dessines avec des | dans le code (:Indentist).',
      \ 'options': [
      \   {'name': 'indentist_enabled', 'type': 'bool', 'default': 1, 'on_change': 'indentist#refresh',
      \    'description': 'Show the guides. :Indentist is for one buffer.',
      \    'description_fr': 'Montrer les guides. :Indentist vaut pour un seul tampon.'},
      \   {'name': 'indentist_char', 'type': 'string', 'default': '|', 'on_change': 'indentist#refresh',
      \    'description': 'The character of the guides: one ASCII character.',
      \    'description_fr': 'Le caractere des guides : un seul caractere ASCII.'},
      \   {'name': 'indentist_first', 'type': 'bool', 'default': 1, 'on_change': 'indentist#refresh',
      \    'description': 'A guide in the first column too.',
      \    'description_fr': 'Un guide dans la premiere colonne aussi.'},
      \   {'name': 'indentist_levels', 'type': 'number', 'default': 20, 'on_change': 'indentist#refresh',
      \    'description': 'The most levels with a guide.',
      \    'description_fr': 'Le nombre de niveaux au plus qui ont un guide.'},
      \   {'name': 'indentist_cursor', 'type': 'string', 'default': 'inc', 'on_change': 'indentist#refresh',
      \    'description': 'The modes where the cursor line keeps its guides (n, i, c, v), as in ''concealcursor''.',
      \    'description_fr': 'Les modes ou la ligne du curseur garde ses guides (n, i, c, v), comme ''concealcursor''.'},
      \   {'name': 'indentist_exclude', 'type': 'expr', 'default': indentist#exclude(),
      \    'on_change': 'indentist#refresh',
      \    'description': 'The file types without guides.',
      \    'description_fr': 'Les types de fichiers sans guides.'},
      \ ]}

let &cpo = s:save_cpo
unlet s:save_cpo
