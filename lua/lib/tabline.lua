---@class TabLine
local M = {}

--- represents the name of the tabpage variable which stores the tab note
---@type string
local tab_note_var = "tab_note"

--- represents the rendered text being displayed
---@type string
local tab_text_var = "tab_text"

---@class TabItem
---@field tabid integer
---@field text string

--- gets the tabpage note for a specific tab
---@return TabItem[]
function M.get_tab_items()
  ---@type TabItem[]
  local tab_items = {}
  for _, tab_id in ipairs(vim.api.nvim_list_tabpages()) do
    table.insert(tab_items, {
      tabid = tab_id,
      text = vim.api.nvim_tabpage_get_var(tab_id, tab_text_var),
    })
  end
  return tab_items
end

--- sets a note to be displayed alongside the tab title
---@param note string
function M.set_current_tab_note(note)
  vim.api.nvim_tabpage_set_var(0, tab_note_var, note)
  vim.api.nvim__redraw({ tabline = true })
end

--- gets the tabpage note for a specific tab
---@param tabpage integer
---@return string
function M.get_tab_note(tabpage)
  local ok, note = pcall(vim.api.nvim_tabpage_get_var, tabpage, tab_note_var)
  if not ok then
    return ""
  end
  return note
end

--- gets the current tabpage note
---@return string
function M.get_current_tab_note()
  return M.get_tab_note(0)
end

--- hides the tab note
function M.reset_current_tab_note()
  vim.api.nvim_tabpage_del_var(0, tab_note_var)
  vim.api.nvim__redraw({ tabline = true })
end

--- returns a valid string to be set as neovim's tabline
--- it display the cwd folder name
---@return string
function M.render()
  ---@type string
  local s = ""
  ---@type string
  local current_tab = vim.api.nvim_get_current_tabpage()

  for i, tab_id in ipairs(vim.api.nvim_list_tabpages()) do
    if tab_id == current_tab then
      s = s .. "%#TabLineSel#"
    else
      s = s .. "%#TabLine#"
    end

    -- allow clicking tabs with the mouse
    s = s .. "%" .. i .. "T"

    ---@type string
    local tab_cwd = vim.fn.getcwd(-1, i)

    -- e.g., "/Users/name/Projects/todo" becomes "todo"
    ---@type string
    local folder_name = vim.fn.fnamemodify(tab_cwd, ":t")

    -- fallback if we are somehow at the root directory
    if folder_name == "" then
      folder_name = "/"
    end

    ---@type string
    local note = M.get_tab_note(tab_id)
    if note ~= "" then
      note = " (" .. note .. ")"
    end

    ---@type string
    local visible_text = i .. ": " .. folder_name .. note
    s = s .. " " .. visible_text .. " "

    vim.api.nvim_tabpage_set_var(tab_id, tab_text_var, visible_text)
  end

  -- fill the rest of the empty space with the default background color
  s = s .. "%#TabLineFill#%T"
  return s
end

return M
