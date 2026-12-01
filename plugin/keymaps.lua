vim.keymap.set('n', 'gt', vim.lsp.buf.type_definition, { desc = 'Go to type definition' })
vim.keymap.set('v', '<Tab>', '>gv', { desc = 'Indent forward' })
vim.keymap.set('v', '<S-Tab>', '<gv', { desc = 'Indent backward' })
vim.keymap.set(
  'n',
  '<leader>sa',
  function()
    require('telescope.builtin').find_files {
      hidden = true,
      no_ignore = true,
    }
  end,
  { desc = '[S]earch [A]ll (hidden & ignored)' }
)

-- lua pad regardless of underlying file type, good for scripting in neovim
vim.keymap.set('n', '<leader>ll', function()
  Snacks.scratch {
    ft = 'lua',
    name = 'luapad',
  }
end, { desc = 'Open Lua Scratchpad' })

-- run the current code, currently only supports go
vim.keymap.set('n', '<leader>r', function()
  -- determine if scratch
  local is_scratch = 'local/share/nvim/scratch'
  local current_pad_file = vim.api.nvim_buf_get_name(0)

  if not string.find(current_pad_file, is_scratch, 1, true) then
    Snacks.notify.warn("this isn't a scratch, skipping", { timeout = 1000 * 5, title = 'current file: warn' })
    return
  end

  -- set up workspace
  local current_pad_base = vim.fn.fnamemodify(current_pad_file, ':h')
  local current_pad_filename = vim.fn.fnamemodify(current_pad_file, ':t')
  -- drop ext
  local current_pad_name = vim.fn.fnamemodify(current_pad_filename, ':t:r')

  local current_pad_workspace = current_pad_base .. '/' .. current_pad_name

  vim.fs.mkdir(current_pad_workspace, { parents = true })

  local workspace_pad_file = current_pad_workspace .. '/' .. current_pad_filename

  -- flush
  vim.cmd 'silent update'

  local ok, err = vim.uv.fs_copyfile(current_pad_file, workspace_pad_file, 0)

  if err then print(err) end

  local title = 'scratch id: ' .. current_pad_name

  -- go
  if vim.o.filetype == 'go' then
    if not vim.uv.fs_stat(current_pad_workspace .. '/' .. 'go.mod') then
      local cmd = ' - init'
      vim
        .system({ 'go', 'mod', 'init', current_pad_name }, { cwd = current_pad_workspace }, function(obj)
          local msg = obj.stderr or ''
          if obj.code == 0 then
            -- always outputs to fd 2
            Snacks.notify.warn(msg, { timeout = 1000 * 3, title = title .. cmd })
          end
        end)
        :wait()
    end

    -- wait for result, preserve order
    vim
      .system({ 'go', 'mod', 'tidy' }, { cwd = current_pad_workspace }, function(obj)
        local cmd = ' - tidy'
        if obj.code == 0 then
          local msg = (obj.stdout ~= '' and obj.stdout) or 'nothing to update...'
          Snacks.notify.info(msg, { timeout = 1000 * 10, title = title .. cmd })
        else
          Snacks.notify.error(obj.stderr or '', { timeout = 1000 * 10, title = title .. cmd })
        end
      end)
      :wait()

    vim
      .system({ 'go', 'run', '.' }, { cwd = current_pad_workspace }, function(obj)
        local cmd = ' - run'
        if obj.code == 0 then
          local msg = (obj.stdout ~= '' and obj.stdout) or 'nothing to do'
          Snacks.notify.info(msg, { timeout = 1000 * 10, title = title .. cmd })
        else
          Snacks.notify.error(obj.stderr or '', { timeout = 1000 * 10, title = title .. cmd })
        end
      end)
      :wait()
  end
end)
