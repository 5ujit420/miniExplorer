local M = {}

local BUFFER_NAME = "sexplorer://explorer"
local FILETYPE = "sexplorer"
local ns = vim.api.nvim_create_namespace(BUFFER_NAME)

local function highlight(buf, entries)
	vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
	for row, entry in pairs(entries) do
		if entry.is_header then
			vim.api.nvim_buf_set_extmark(buf, ns, row-1, 0, {
				line_hl_group = "ExplorerHeader",
			})
		elseif entry.type == "directory" then
			vim.api.nvim_buf_set_extmark(buf, ns, row-1, 0, {
				line_hl_group = "ExplorerDirectory",
			})
		end
	end

end


function M.create_buffer()
	local existing = vim.fn.bufnr("^" .. vim.pesc(BUFFER_NAME) .. "$")

	if existing ~= -1 and vim.api.nvim_buf_is_valid(existing) then
		return existing
	end

	local buf = vim.api.nvim_create_buf(false, true)
	vim.api.nvim_buf_set_name(buf, BUFFER_NAME)
	local bufOpts = {
		buftype = "nofile",			-- Don't link buffer to file on disk
		bufhidden = "wipe",         -- Deletes buffer when closed
		swapfile = false,			-- No Swap file (tracks unsaved changes for crash)
		modifiable = false,			-- Restricts modification
		filetype = FILETYPE, 			-- 
	}
	for k,v in pairs(bufOpts) do
		vim.api.nvim_set_option_value(k, v, { buf = buf })  -- same as vim.bo[buf][k] = v
	end

	return buf
end

function M.open_window(buf, config)
	local wins = vim.fn.win_findbuf(buf)

	if #wins > 0 then
		vim.api.nvim_set_current_win(wins[1])
		return wins[1], true
	end

	local win = vim.api.nvim_open_win(buf, true, { 
		split = config.position or "left",
		win = -1, 
		width = config.width or 30,
	})

	return win, false
end

function M.setup_highlights()
	vim.api.nvim_set_hl(0, "ExplorerDirectory", {
		bold = true,
		fg = "#50BBFF",
	})

	vim.api.nvim_set_hl(0, "ExplorerHeader", {
		bold = true,
		underline = true,
		fg = "#00FFFF",
		italic = true,
	})
end

function M.render(buf, entries)
	local lines = {}
	for i, entry in ipairs(entries) do
		lines[#lines+1] = entry.display_name
	end

	vim.bo[buf].modifiable = true
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
	vim.bo[buf].modifiable = false

	highlight(buf, entries)

end


function M.get_cursor_row(win)
	return vim.api.nvim_win_get_cursor(win)[1]
end


function M.set_cursor_row(win, row)
	vim.api.nvim_win_set_cursor(win, { row, 0 })
end


return M
