 local M = {}

function M.setup()
  require('base16-colorscheme').setup({
    base00 = '#141310',
    base01 = '#20201c',
    base02 = '#2b2a26',
    base03 = '#949183',
    base04 = '#cac7b7',
    base05 = '#e6e2db',
    base06 = '#e6e2db',
    base07 = '#e6e2db',
    base08 = '#ffb4ab',
    base09 = '#b1cfa8',
    base0A = '#cbc7ac',
    base0B = '#cdc991',
    base0C = '#b1cfa8',
    base0D = '#cdc991',
    base0E = '#cbc7ac',
    base0F = '#e8e3c7',
  })

  local hi = function(group, opts)
    vim.api.nvim_set_hl(0, group, opts)
  end

  -- telescope.nvim
  hi('TelescopeNormal',         { fg = '#e6e2db',          bg = '#141310' })
  hi('TelescopeBorder',         { fg = '#949183',             bg = '#141310' })
  hi('TelescopePromptNormal',   { fg = '#e6e2db',          bg = '#141310' })
  hi('TelescopePromptBorder',   { fg = '#949183',             bg = '#141310' })
  hi('TelescopePromptPrefix',   { fg = '#cdc991',             bg = '#141310' })
  hi('TelescopePromptCounter',  { fg = '#cac7b7',  bg = '#141310' })
  hi('TelescopePromptTitle',    { fg = '#141310',             bg = '#cdc991' })
  hi('TelescopePreviewTitle',   { fg = '#141310',             bg = '#cbc7ac' })
  hi('TelescopeResultsTitle',   { fg = '#141310',             bg = '#b1cfa8' })
  hi('TelescopeSelection',      { fg = '#e6e2db',          bg = '#2b2a26' })
  hi('TelescopeSelectionCaret', { fg = '#cdc991',             bg = '#2b2a26' })
  hi('TelescopeMatching',       { fg = '#cdc991',             bold = true })

  -- mini.pick
  hi('MiniPickNormal',         { fg = '#e6e2db',          bg = '#141310' })
  hi('MiniPickBorder',         { fg = '#949183',             bg = '#141310' })
  hi('MiniPickPrompt',   { fg = '#e6e2db',          bg = '#141310' })
  hi('MiniPickPromptPrefix',   { fg = '#cdc991',             bg = '#141310' })
  hi('MiniPickBorderText',    { fg = '#141310',             bg = '#cdc991' })
  hi('MiniPickMatchCurrent',      { fg = '#e6e2db',          bg = '#2b2a26' })
  hi('MiniPickPromptCaret', { fg = '#cdc991',             bg = '#2b2a26' })
  hi('MiniPickMatchRanges',       { fg = '#cdc991',             bold = true })
end

-- Register a signal handler for SIGUSR1 (matugen updates).
-- The handler re-requires this module, which re-runs the code below, so the
-- previous handle is stopped first; otherwise handlers double on every signal.
if _G.__matugen_signal then
  _G.__matugen_signal:stop()
  _G.__matugen_signal:close()
end

local signal = vim.uv.new_signal()
_G.__matugen_signal = signal
signal:start(
  'sigusr1',
  vim.schedule_wrap(function()
    package.loaded['matugen'] = nil
    require('matugen').setup()
  end)
)

return M
