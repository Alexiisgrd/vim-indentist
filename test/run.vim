" Run the tests from the root of the repository:
"
"   test/run.sh [path/to/vim]
"
" The exit code is 0 when every test passes.

set nocompatible hidden noswapfile laststatus=0 shortmess+=I
let s:root = expand('<sfile>:p:h:h')
execute 'set runtimepath^=' . fnameescape(s:root)
filetype plugin indent on
syntax on
runtime plugin/indentist.vim

let s:results = []

let s:code = [
      \ 'def brew(beans):',
      \ '    if beans:',
      \ '        cup = grind(beans)',
      \ '        if cup:',
      \ '            return cup',
      \ '    ',
      \ '    return None',
      \ ]

" Start again: one window, one tab page, the default options.
function! s:reset() abort
  silent! tabonly!
  silent! only!
  enew!
  for name in ['enabled', 'char', 'first', 'levels', 'cursor', 'exclude']
    unlet! g:indentist_{name}
  endfor
  set conceallevel=0 concealcursor=
endfunction

" A new buffer of file type {ft} with {lines}, indented by {sw}.
function! s:buffer(ft, lines, sw) abort
  enew!
  call setline(1, a:lines)
  if a:ft !=# ''
    execute 'setfiletype' a:ft
  endif
  " After the file type: its ftplugin may set them.
  execute 'setlocal expandtab shiftwidth=' . a:sw
  call indentist#update()
endfunction

" What the screen shows on line {lnum} of the current window, the first
" {width} columns.
function! s:screen(lnum, width) abort
  redraw!
  " win_screenpos() is not in Vim 8.0: there, the window is at the top left.
  let pos = exists('*win_screenpos') ? win_screenpos(0) : [1, 1]
  let row = pos[0] + a:lnum - 1
  let res = ''
  for col in range(pos[1], pos[1] + a:width - 1)
    let res .= nr2char(screenchar(row, col))
  endfor
  return res
endfunction

function! Test_guides() abort
  call s:reset()
  call s:buffer('python', s:code, 4)
  call assert_true(indentist#shown())
  call assert_equal(&conceallevel, 1)
  call assert_equal('def brew(beans):', s:screen(1, 16))
  call assert_equal('|   if beans:', s:screen(2, 13))
  call assert_equal('|   |   cup = grind', s:screen(3, 19))
  call assert_equal('|   |   |   return cup', s:screen(5, 22))
  " A line of spaces only has its guides too.
  call assert_equal('|   ', s:screen(6, 4))
  call assert_equal('|   return None', s:screen(7, 15))
  " The text is not changed.
  call assert_equal(s:code, getline(1, '$'))
  " 20 levels, one match each, all of the Conceal group.
  call assert_equal(20, len(w:indentist_ids))
  call assert_equal(['Conceal'], uniq(map(getmatches(), 'v:val.group')))
endfunction

function! Test_width() abort
  call s:reset()
  call s:buffer('python', ['a', '  b', '    c', '     d'], 2)
  call assert_equal('| b', s:screen(2, 3))
  call assert_equal('| | c', s:screen(3, 5))
  " An odd indent: the guides stop at the text.
  call assert_equal('| | |d', s:screen(4, 6))
  " The width follows 'shiftwidth' (OptionSet).
  setlocal shiftwidth=4
  call assert_equal('|   c', s:screen(3, 5))
  " 'shiftwidth' 0: 'tabstop'.
  setlocal shiftwidth=0 tabstop=2
  call assert_equal('| | c', s:screen(3, 5))
  call assert_equal(2, indentist#width())
endfunction

function! Test_dentomatic() abort
  call s:reset()
  call s:buffer('python', ['a', '  b', '    c'], 4)
  call assert_equal('|   c', s:screen(3, 5))
  " vim-dent-o-matic sets the width without OptionSet, then tells.
  noautocmd setlocal shiftwidth=2
  doautocmd <nomodeline> User DentOMaticChanged
  call assert_equal('| | c', s:screen(3, 5))
endfunction

function! Test_options() abort
  call s:reset()
  call s:buffer('python', s:code, 4)
  let g:indentist_char = ':'
  call indentist#refresh()
  call assert_equal(':   :   cup', s:screen(3, 11))
  let g:indentist_first = 0
  call indentist#refresh()
  call assert_equal('    :   cup', s:screen(3, 11))
  let g:indentist_levels = 1
  call indentist#refresh()
  call assert_equal('    :       ', s:screen(5, 12))
  call assert_equal(1, len(w:indentist_ids))
  " Not one ASCII character: '|'.
  let g:indentist_char = '->'
  let g:indentist_first = 1
  unlet g:indentist_levels
  call indentist#refresh()
  call assert_equal('|   |   cup', s:screen(3, 11))
  let g:indentist_cursor = 'n'
  call indentist#refresh()
  call assert_equal('n', &l:concealcursor)
endfunction

function! Test_toggle() abort
  call s:reset()
  call s:buffer('python', s:code, 4)
  Indentist
  call assert_false(indentist#shown())
  call assert_equal([0, ''], [&l:conceallevel, &l:concealcursor])
  call assert_equal('    if beans:', s:screen(2, 13))
  call assert_equal([], getmatches())
  Indentist
  call assert_true(indentist#shown())
  Indentist off
  call assert_false(indentist#shown())
  Indentist on
  call assert_true(indentist#shown())
  " For one buffer only.
  let first = bufnr('%')
  call s:buffer('python', s:code, 4)
  Indentist off
  execute 'buffer' first
  call assert_true(indentist#shown())
  " All of them.
  let g:indentist_enabled = 0
  call indentist#refresh()
  call assert_true(indentist#shown())
  unlet b:indentist
  call indentist#update()
  call assert_false(indentist#shown())
  call assert_equal(0, &l:conceallevel)
endfunction

function! Test_exclude() abort
  call s:reset()
  call s:buffer('text', s:code, 4)
  call assert_false(indentist#shown())
  call s:buffer('', s:code, 4)
  call assert_true(indentist#shown())
  setlocal buftype=nofile
  call indentist#update()
  call assert_false(indentist#shown())
  call assert_equal(0, &l:conceallevel)
  let g:indentist_exclude = []
  call s:buffer('text', s:code, 4)
  call assert_true(indentist#shown())
  " :Indentist on works in an excluded file type.
  unlet g:indentist_exclude
  call s:buffer('text', s:code, 4)
  Indentist on
  call assert_true(indentist#shown())
endfunction

" A syntax that conceals (JSON, Markdown) keeps its text: no guides, and
" 'conceallevel' is not changed.
function! Test_conceal() abort
  call s:reset()
  call s:buffer('', ['{', '    "a": 1', '}'], 4)
  call assert_true(indentist#shown())
  syntax match IndentistTestQuote /"/ conceal
  call indentist#syntax(bufnr('%'))
  call assert_false(indentist#shown())
  call assert_equal(0, &l:conceallevel)
  call assert_equal('    "a": 1', s:screen(2, 10))
  " With 'conceallevel' already set, the guides show.
  setlocal conceallevel=2
  call indentist#update()
  if v:version >= 900
    call assert_true(indentist#shown())
    call assert_equal('|   a: 1', s:screen(2, 8))
  else
    call assert_false(indentist#shown())
    call assert_equal('    a: 1', s:screen(2, 8))
  endif
  Indentist off
  call assert_equal(2, &l:conceallevel)
  syntax clear
  " A real JSON file.
  call s:buffer('json', ['{', '    "a": 1', '}'], 4)
  if execute('syntax list') =~# '\<conceal'
    call assert_false(indentist#shown())
    call assert_equal('    "a": 1', s:screen(2, 10))
  endif
endfunction

function! Test_windows() abort
  call s:reset()
  call s:buffer('python', s:code, 4)
  split
  call assert_true(indentist#shown())
  wincmd p
  call assert_true(indentist#shown())
  " The other window follows a new width.
  setlocal shiftwidth=2
  wincmd p
  call assert_equal([2], w:indentist_sig[0:0])
  " Another file in a window: its own options.
  let py = bufnr('%')
  enew
  call setline(1, ['x', '    y'])
  call indentist#update()
  call assert_true(indentist#shown())
  setlocal buftype=nofile
  call indentist#update()
  call assert_equal(0, &l:conceallevel)
  execute 'buffer' py
  call assert_true(indentist#shown())
  " A window made by :split, then off: the global values again.
  only
  split
  Indentist off
  call assert_equal([0, ''], [&l:conceallevel, &l:concealcursor])
  wincmd p
  call assert_false(indentist#shown())
  call assert_equal([0, ''], [&l:conceallevel, &l:concealcursor])
  " Tab pages.
  Indentist on
  tab split
  call assert_true(indentist#shown())
  let g:indentist_levels = 3
  call indentist#refresh()
  call assert_equal(2, tabpagenr())
  tabprevious
  call assert_equal(3, len(w:indentist_ids))
endfunction

function! Test_colors() abort
  " Nothing is colored: the guides are of the Conceal group, untouched.
  let before = execute('highlight Conceal')
  call s:reset()
  call s:buffer('python', s:code, 4)
  call indentist#refresh()
  call assert_equal(before, execute('highlight Conceal'))
  call assert_equal(0, hlexists('IndentistGuide'))
endfunction

function! Test_tuner() abort
  let spec = g:tuner_registry['vim-indentist']
  let names = map(copy(spec.options), 'v:val.name')
  call assert_equal(['indentist_enabled', 'indentist_char', 'indentist_first',
        \ 'indentist_levels', 'indentist_cursor', 'indentist_exclude'], names)
  for item in spec.options
    call assert_true(exists('*' . item.on_change), item.name)
  endfor
endfunction

function! Test_french() abort
  let tags = {}
  for ext in ['txt', 'frx']
    let tags[ext] = []
    let file = glob(s:root . '/doc/*.' . ext)
    for line in readfile(file)
      call assert_true(strdisplaywidth(line) <= 80, file . ': ' . line)
      call assert_notmatch('[^\x01-\x7e]', line, file)
      call substitute(line, '\%(^\|\s\)\*\zs[^* \t|]\+\ze\*\%(\s\|$\)', '\=add(tags[ext], submatch(0))', 'g')
    endfor
  endfor
  call assert_equal(uniq(sort(tags.txt)), uniq(sort(tags.frx)))
  call assert_true(filereadable(s:root . '/README.fr.md'))
  for spec in values(get(g:, 'tuner_registry', {}))
    for item in [spec] + get(spec, 'options', [])
      call assert_true(get(item, 'description_fr', '') !=# '', string(item))
      call assert_notmatch('[^\x01-\x7e]', get(item, 'description_fr', ''))
    endfor
  endfor
endfunction

function! Test_ascii() abort
  for file in split(glob(s:root . '/{plugin,autoload,doc,test}/*.{vim,txt,frx,sh}'), "\n")
        \ + [s:root . '/README.md']
    call assert_equal([], filter(readfile(file), 'v:val =~# "[^\\x01-\\x7e]"'), file)
  endfor
endfunction

" OptionSet only comes after VimEnter: the tests run then.
function! s:main() abort
let s:failed = 0
for s:name in ['Test_guides', 'Test_width', 'Test_dentomatic', 'Test_options',
      \ 'Test_toggle', 'Test_exclude', 'Test_conceal', 'Test_windows',
      \ 'Test_colors', 'Test_tuner', 'Test_french', 'Test_ascii']
  let v:errors = []
  try
    call call(s:name, [])
  catch
    call add(v:errors, v:exception . ' @ ' . v:throwpoint)
  endtry
  if empty(v:errors)
    call add(s:results, 'ok   ' . s:name)
  else
    let s:failed += 1
    call add(s:results, 'FAIL ' . s:name)
    call extend(s:results, map(copy(v:errors), '"     " . v:val'))
  endif
endfor
call add(s:results, printf('%s -- Vim %d.%d', s:failed ? 'FAILED' : 'PASSED',
      \ v:version / 100, v:version % 100))
if $INDENTIST_TEST_OUT !=# ''
  call writefile(s:results, $INDENTIST_TEST_OUT)
endif
if s:failed
  cquit!
endif
qall!
endfunction
autocmd VimEnter * nested call s:main()
