"
" This file contains Vimscript wrappers for the mini.git Lua backend.
"

function! flog#backend#minigit#IsGitBuf() abort
  return v:lua.require('flog/backend/minigit').is_git_buf()
endfunction

function! flog#backend#minigit#GetGitDir() abort
  return v:lua.require('flog/backend/minigit').get_git_dir()
endfunction

function! flog#backend#minigit#SetupGitBuffer(workdir) abort
  return v:lua.require('flog/backend/minigit').setup_git_buffer(a:workdir)
endfunction

function! flog#backend#minigit#Complete(arg_lead, cmd_line, cursor_pos) abort
  return v:lua.require('flog/backend/minigit').complete(a:arg_lead, a:cmd_line, a:cursor_pos)
endfunction

function! flog#backend#minigit#ExecGit(mods, bang, qargs) abort
  return v:lua.require('flog/backend/minigit').exec_git(a:mods, a:bang, a:qargs)
endfunction
