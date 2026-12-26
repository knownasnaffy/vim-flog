-- This file contains the mini.git backend implementation for Neovim.

local M = {}

local function resolve_git_dir(dir)
  if not dir or dir == '' or vim.fn.isdirectory(dir) ~= 1 then
    return ''
  end

  local res = vim.system({ 'git', '-C', dir, 'rev-parse', '--git-dir' }, { text = true }):wait()
  if res.code ~= 0 or not res.stdout then
    return ''
  end

  local git_dir = res.stdout:gsub('[\r\n]+$', '')
  if git_dir == '' then
    return ''
  end

  local is_abs = git_dir:sub(1, 1) == '/' or git_dir:match('^%a:[/\\]') ~= nil
  if not is_abs then
    git_dir = vim.fs.normalize(dir .. '/' .. git_dir)
  else
    git_dir = vim.fs.normalize(git_dir)
  end

  if #git_dir > 1 then
    git_dir = git_dir:gsub('/+$', '')
  end

  return git_dir
end

local function probe_dir_from_buf()
  if vim.bo.buftype == '' then
    local name = vim.api.nvim_buf_get_name(0)
    if name ~= '' then
      local dir = vim.fs.dirname(name)
      if dir and vim.fn.isdirectory(dir) == 1 then
        return dir
      end
    end
  end
  return vim.fn.getcwd()
end

function M.get_git_dir()
  local buf_git_dir = vim.b.flog_git_dir
  if type(buf_git_dir) == 'string' and buf_git_dir ~= '' then
    return buf_git_dir
  end

  if _G.MiniGit ~= nil then
    local ok, data = pcall(_G.MiniGit.get_buf_data, 0)
    if ok and type(data) == 'table' and type(data.repo) == 'string' and data.repo ~= '' then
      return data.repo
    end
  end

  return resolve_git_dir(probe_dir_from_buf())
end

function M.is_git_buf()
  return M.get_git_dir() ~= '' and 1 or 0
end

function M.setup_git_buffer(workdir)
  local git_dir = ''
  if type(workdir) == 'string' and workdir ~= '' then
    git_dir = resolve_git_dir(workdir)
  end
  if git_dir == '' then
    git_dir = M.get_git_dir()
  end
  vim.b.flog_git_dir = git_dir
  return git_dir
end

function M.complete(_arg_lead, _cmd_line, _cursor_pos)
  return {}
end

local function run_with_sequence_editor(seq_editor, git_args, silent)
  local cmd = { 'git' }
  vim.list_extend(cmd, git_args)

  local workdir = vim.fn['flog#git#GetWorkdir']()
  if type(workdir) ~= 'string' or workdir == '' then
    workdir = vim.fn.getcwd()
  end

  local res = vim.system(cmd, {
    cwd = workdir,
    env = { GIT_SEQUENCE_EDITOR = seq_editor },
    text = true,
  }):wait()

  local stdout = (res.stdout or ''):gsub('[\r\n]+$', '')
  local stderr = (res.stderr or ''):gsub('[\r\n]+$', '')

  if res.code ~= 0 then
    local msg = stderr ~= '' and stderr or stdout
    if msg ~= '' then
      vim.notify('(flog) ' .. msg, vim.log.levels.ERROR)
    end
  elseif not silent then
    if stderr ~= '' then
      vim.notify('(flog) ' .. stderr, vim.log.levels.INFO)
    elseif stdout ~= '' then
      vim.notify('(flog) ' .. stdout, vim.log.levels.INFO)
    end
  end

  vim.cmd('checktime')
end

function M.exec_git(mods, bang, qargs)
  local trimmed = vim.trim(qargs or '')
  local prefix = (mods and mods ~= '') and (mods .. ' ') or ''

  if trimmed == '' then
    vim.cmd(prefix .. 'Git status')
    return
  end

  -- mini.git unconditionally sets GIT_SEQUENCE_EDITOR in env, which overrides
  -- `-c sequence.editor=...`. Intercept that flag so non-interactive autosquash
  -- mappings (rf, cF, cS) do not pop open an editor.
  local parts = vim.fn.split(trimmed)
  local seq_editor = nil
  local remaining = {}
  local i = 1
  while i <= #parts do
    if parts[i] == '-c' and i < #parts and parts[i + 1]:match('^sequence%.editor=') then
      seq_editor = parts[i + 1]:sub(#'sequence.editor=' + 1)
      i = i + 2
    else
      table.insert(remaining, parts[i])
      i = i + 1
    end
  end

  if seq_editor ~= nil then
    local silent = (mods or ''):find('silent') ~= nil and (mods or ''):find('unsilent') == nil
    run_with_sequence_editor(seq_editor, remaining, silent)
    return
  end

  local bang_str = (bang and bang ~= '' and bang ~= 0) and '!' or ''
  vim.cmd(prefix .. 'Git' .. bang_str .. ' ' .. trimmed)
end

return M
