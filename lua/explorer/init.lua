local M = {}

local ui = require("explorer.ui")
local nav = require("explorer.navigation")

function M.open()
	local buf = ui.create_buffer()
	local prev_win = vim.api.nvim_get_current_win()	
	local win, is_existing = ui.open_window(buf)

	if is_existing then 
		return 
	end


	ui.setup_highlights()

	nav.init()
	nav.setup_keymaps(buf, win, prev_win)
	nav.refresh(buf, win)
end

return M
