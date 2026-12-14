local M = {}

local NAME = "explorer"
local ns = vim.api.nvim_create_namespace(NAME)

local function highlight(buf, entries)
	vim.api.nvim_set_hl(0, "ExplorerDirectory", {
		bold = true,
	})

	vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
	for row, entry in pairs(entries) do
		if entry.type == "directory" then
			vim.api.nvim_buf_set_extmark(buf, ns, row-1, 0, {
				line_hl_group = "ExplorerDirectory",
			})
		end
	end

end


function M.create_buffer()
	local existing = vim.fn.bufnr(NAME)

	if existing ~= -1 and vim.api.nvim_buf_is_valid(existing) then
		return existing
	end

	buf = vim.api.nvim_create_buf(false, true)
	vim.api.nvim_buf_set_name(buf, NAME)
	local bufOpts = {
		buftype = "nofile",			-- Don't link buffer to file on disk
		bufhidden = "wipe",         -- Deletes buffer when closed
		swapfile = false,			-- No Swap file (tracks unsaved changes for crash)
		modifiable = false,			-- Restricts modification
		filetype = NAME, 			-- 
	}
	for k,v in pairs(bufOpts) do
		vim.api.nvim_set_option_value(k, v, { buf = buf })  -- same as vim.bo[buf][k] = v
	end

	return buf
end

function M.open_window(buf)
	local enter_win = true
	local win = vim.api.nvim_open_win(buf, enter_win, { 
		split = "left",
		win = -1, 
		width = 30,
	})

	return win
end

function M.render(buf, entries)
	local lines = {}
	for i, entry in ipairs(entries) do
		lines[#lines+1] = entry.name
	end

	vim.bo[buf].modifiable = true
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
	vim.bo[buf].modifiable = false

	highlight(buf, entries)

end


return M
