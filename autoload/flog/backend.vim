"
" This file contains functions for working with the Git backend.
" Fugitive is used as the backend by default, with automatic fallback to
" mini.git in Neovim when Fugitive is not loaded and MiniGit is available.
"

function! s:IsMiniGit() abort
  let l:backend = get(g:, 'flog_backend', 'auto')
  if l:backend ==# 'minigit'
    return has('nvim')
  elseif l:backend ==# 'fugitive'
    return v:false
  endif
  return !exists('*FugitiveGitDir') && has('nvim') && luaeval('_G.MiniGit ~= nil')
endfunction

function! flog#backend#GetUserCommand() abort
  let l:default = s:IsMiniGit() ? 'FlogMiniGit' : 'Git'
  return get(g:, 'flog_backend_user_cmd', l:default)
endfunction

function! flog#backend#GetUserSplitCommand() abort
  let l:default = s:IsMiniGit() ? 'Git show' : 'Gsplit'
  return get(g:, 'flog_backend_user_split_cmd', l:default)
endfunction

function! flog#backend#IsGitBuf() abort
  let l:default = s:IsMiniGit() ? 'flog#backend#minigit#IsGitBuf' : 'FugitiveIsGitDir'
  let l:fn = get(g:, 'flog_backend_is_git_buf_fn', l:default)
  return call(l:fn, [])
endfunction

function! flog#backend#GetGitDir() abort
  let l:default = s:IsMiniGit() ? 'flog#backend#minigit#GetGitDir' : 'FugitiveGitDir'
  let l:fn = get(g:, 'flog_backend_get_git_dir_fn', l:default)
  return call(l:fn, [])
endfunction

function! flog#backend#SetupGitBuffer(workdir) abort
  let l:default = s:IsMiniGit() ? 'flog#backend#minigit#SetupGitBuffer' : 'FugitiveDetect'
  let l:fn = get(g:, 'flog_backend_setup_git_buffer_fn', l:default)
  call call(l:fn, [a:workdir])
endfunction

function! flog#backend#Complete(arg_lead, cmd_line, cursor_pos) abort
  let l:default = s:IsMiniGit() ? 'flog#backend#minigit#Complete' : 'fugitive#Complete'
  let l:fn = get(g:, 'flog_backend_complete_fn', l:default)
  return call(l:fn, [a:arg_lead, a:cmd_line, a:cursor_pos])
endfunction
