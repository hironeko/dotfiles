local M = {}

local MODES = { "n", "v", "i" }
local MODE_LABELS = { n = "Normal", v = "Visual", i = "Insert" }
local MODE_ORDER = { n = 1, v = 2, i = 3 }

local function collect_keymaps()
  local entries = {}
  local seen = {}
  for _, mode in ipairs(MODES) do
    local maps = vim.api.nvim_buf_get_keymap(0, mode)
    vim.list_extend(maps, vim.api.nvim_get_keymap(mode))
    for _, map in ipairs(maps) do
      local key = mode .. ":" .. map.lhs
      if map.desc and map.desc ~= "" and not seen[key] then
        seen[key] = true
        table.insert(entries, { mode = mode, lhs = map.lhs, desc = map.desc })
      end
    end
  end
  table.sort(entries, function(a, b)
    if a.mode ~= b.mode then
      return MODE_ORDER[a.mode] < MODE_ORDER[b.mode]
    end
    return a.desc < b.desc
  end)
  return entries
end

function M.show()
  local entries = collect_keymaps()
  local lines = {}
  local last_mode = nil
  for _, e in ipairs(entries) do
    if e.mode ~= last_mode then
      if last_mode ~= nil then
        table.insert(lines, "")
      end
      table.insert(lines, "# " .. (MODE_LABELS[e.mode] or e.mode))
      table.insert(lines, "")
      last_mode = e.mode
    end
    table.insert(lines, string.format("  %-20s %s", e.lhs, e.desc))
  end

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].filetype = "markdown"

  local width = math.floor(vim.o.columns * 0.6)
  local height = math.floor(vim.o.lines * 0.7)
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = math.floor((vim.o.lines - height) / 2),
    col = math.floor((vim.o.columns - width) / 2),
    border = "rounded",
    title = " Help ",
    title_pos = "center",
  })
  vim.wo[win].wrap = false
  vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = buf, nowait = true, silent = true })
  vim.keymap.set("n", "<Esc>", "<cmd>close<CR>", { buffer = buf, nowait = true, silent = true })
end

vim.api.nvim_create_user_command("Help", M.show, { desc = "Show this config's custom keymaps" })

return M
