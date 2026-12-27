" indentist.vim - indent guides drawn with | in the code
" Requires: Vim 8.0 or later.
" License:  MIT (see LICENSE)
"
" A guide is a space of the indent that Vim shows as another character: a
" match of the Conceal group with a "conceal" character (matchadd()). The
" matches belong to a window, so each window keeps its own:
"   w:indentist_ids    the ids of the matches
"   w:indentist_sig    what they were made for: [width, levels, first, char,
"                      cursor]
"   w:indentist_saved  {buffer: ['conceallevel', 'concealcursor']}: the values
"                      before this plugin set them (they are kept for each
"                      buffer of a window)

let s:save_cpo = &cpo
set cpo&vim

let s:exclude = ['help', 'man', 'qf', 'text', 'netrw', 'treemendous',
      \ 'gitcommit', 'diff', 'markdown']

function! s:opt(name, default) abort
  return get(g:, 'indentist_' . a:name, a:default)
endfunction

" The file types without guides, by default.
function! indentist#exclude() abort
  return copy(s:exclude)
endfunction

" The width of an indent level in buffer {buf} (default: the current one):
" 'shiftwidth', or 'tabstop' when it is 0. vim-dent-o-matic sets them.
function! indentist#width(...) abort
  let buf = a:0 ? bufnr(a:1) : bufnr('%')
  let sw = getbufvar(buf, '&shiftwidth')
  let width = sw > 0 ? sw : getbufvar(buf, '&tabstop')
  return width > 0 ? width : 8
endfunction

" 1 when the syntax of the buffer hides text (conceal) that shows now, as
" in JSON or Markdown: guides need 'conceallevel', which would hide it.
function! s:syntax_conceals() abort
  if get(b:, 'indentist_conceals', -1) < 0
    let b:indentist_conceals = execute('syntax list') =~# '\<conceal'
  endif
  return b:indentist_conceals
endfunction

" 1 when the current window should show guides.
function! s:wanted() abort
  if !has('conceal')
    return 0
  endif
  if exists('b:indentist')
    if !b:indentist
      return 0
    endif
  elseif !s:opt('enabled', 1)
        \ || index(s:opt('exclude', s:exclude), &filetype) >= 0
    return 0
  endif
  if &buftype !=# '' && &buftype !=# 'acwrite'
    return 0
  endif
  " The value of the user, not the one set for the guides.
  let saved = get(w:, 'indentist_saved', {})
  let level = has_key(saved, bufnr('%')) ? saved[bufnr('%')][0] : &l:conceallevel
  " Before Vim 9 (seen in 8.0), the text hidden by the syntax would show the
  " character of the guides.
  if (level == 0 || v:version < 900) && s:syntax_conceals()
    return 0
  endif
  return 1
endfunction

" The character of the guides: one ASCII character, '|' when it is not.
function! s:char() abort
  let char = s:opt('char', '|')
  return type(char) == v:t_string && char =~# '^[!-~]$' ? char : '|'
endfunction

function! s:clear() abort
  for id in get(w:, 'indentist_ids', [])
    silent! call matchdelete(id)
  endfor
  let w:indentist_ids = []
  let w:indentist_sig = []
  let saved = get(w:, 'indentist_saved', {})
  let buf = bufnr('%')
  if has_key(saved, buf)
    let [&l:conceallevel, &l:concealcursor] = remove(saved, buf)
  elseif [&l:conceallevel, &l:concealcursor] ==# [1, s:opt('cursor', 'inc')]
        \ && [&g:conceallevel, &g:concealcursor] !=# [1, s:opt('cursor', 'inc')]
    " Copied from another window by :split: back to the global values.
    let [&l:conceallevel, &l:concealcursor] = [&g:conceallevel, &g:concealcursor]
  endif
endfunction

" Draw the guides of the current window again, when something changed.
function! indentist#update() abort
  let sig = s:wanted() ? [indentist#width(), s:opt('levels', 20),
        \ s:opt('first', 1), s:char(), s:opt('cursor', 'inc')] : []
  let ids = get(w:, 'indentist_ids', [])
  if sig ==# get(w:, 'indentist_sig', [-1]) && len(ids) == len(filter(
        \ map(getmatches(), 'v:val.id'), 'index(ids, v:val) >= 0'))
        \ && (empty(sig) || &l:conceallevel > 0)
    return
  endif
  call s:clear()
  if empty(sig)
    return
  endif
  let [width, levels, first, char, cursor] = sig
  let col = first ? 0 : width
  let ids = []
  for i in range(max([levels, 0]))
    " A space at column col + 1 with only spaces before it.
    call add(ids, matchadd('Conceal', '^ \{' . col . '}\zs ', 10, -1,
          \ {'conceal': char}))
    let col += width
  endfor
  let w:indentist_ids = ids
  let w:indentist_sig = sig
  if &l:conceallevel == 0
    if !exists('w:indentist_saved')
      let w:indentist_saved = {}
    endif
    let w:indentist_saved[bufnr('%')] = [&l:conceallevel, &l:concealcursor]
    let &l:conceallevel = 1
    let &l:concealcursor = cursor
  endif
endfunction

" 1 when window {win} (a number or an id; default: the current one) shows
" guides.
function! indentist#shown(...) abort
  let id = a:0 ? (a:1 >= 1000 ? a:1 : win_getid(a:1)) : win_getid()
  let ids = getwinvar(id, 'indentist_ids', [])
  return !empty(ids)
endfunction

" Run indentist#update() in the windows {ids}, and come back.
function! s:visit(ids) abort
  let here = win_getid()
  let prev = win_getid(winnr('#'))
  let tab = tabpagenr()
  for id in a:ids
    noautocmd call win_gotoid(id)
    call indentist#update()
  endfor
  if tabpagenr() != tab || win_getid() != here
    if prev
      noautocmd call win_gotoid(prev)
    endif
    noautocmd call win_gotoid(here)
  endif
endfunction

" Update the windows that show buffer {buf}.
function! indentist#update_buffer(buf) abort
  call s:visit(win_findbuf(a:buf))
endfunction

" Read the options again, and update every window of every tab page.
function! indentist#refresh() abort
  let ids = []
  for tab in range(1, tabpagenr('$'))
    for win in range(1, tabpagewinnr(tab, '$'))
      call add(ids, win_getid(win, tab))
    endfor
  endfor
  call s:visit(ids)
endfunction

" The syntax changed: does it conceal now?
function! indentist#syntax(buf) abort
  call setbufvar(a:buf, 'indentist_conceals', -1)
  call indentist#update_buffer(a:buf)
endfunction

" :Indentist [on|off|toggle]: the guides of the current buffer.
function! indentist#command(arg) abort
  if a:arg ==# '' || a:arg ==# 'toggle'
    let b:indentist = !indentist#shown()
  elseif a:arg ==# 'on' || a:arg ==# 'off'
    let b:indentist = a:arg ==# 'on'
  else
    echohl ErrorMsg
    echomsg 'Indentist: on, off or toggle, not ' . a:arg
    echohl None
    return
  endif
  call indentist#update_buffer(bufnr('%'))
  if b:indentist && !indentist#shown()
    echomsg 'Indentist: no guides here: the syntax of this file hides text'
          \ . " (conceal); see :help indentist-limits"
  endif
endfunction

function! indentist#complete(...) abort
  return "on\noff\ntoggle"
endfunction

let &cpo = s:save_cpo
unlet s:save_cpo
