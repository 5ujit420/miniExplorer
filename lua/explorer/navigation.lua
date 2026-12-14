local fs = require("explorer.filesystem")
local ui = require("explorer.ui")


local M = {}

M.show_hidden = false
M.current_path = vim.fn.getcwd()
M.entries = {}
M.history = {}


local function refresh(buf, win, entry_name)
	local row = vim.api.nvim_win_get_cursor(win)[1]

	local name = entry_name or (M.entries[row] and M.entries[row].name or nil)

	M.entries = fs.list_filesystem(M.current_path, M.show_hidden)
	ui.render(buf, M.entries)

	if name then
		row = #M.entries
		while row>1 do
			if M.entries[row].name == name then
				break
			end
			row = row-1
		end
	end

	vim.api.nvim_win_set_cursor(win, { row, 0 })
end


local function go_to_parent(buf, win)
	local parent_path = vim.fs.dirname(M.current_path)
	
	local entry_name = vim.fs.basename(M.current_path)

	M.current_path = parent_path

	refresh(buf, win, entry_name)

	M.history[#M.history] = nil
end


local function open_entry(buf, win, prev_win)
	local row = vim.api.nvim_win_get_cursor(win)[1]

	local entry = M.entries[row]
	if not entry then
		return 
	end

	if M.current_path == entry.name then
		go_to_parent(buf, win)
		return 
	end

	local next_path = vim.fs.joinpath(M.current_path, entry.name)
	if entry.type == "directory" then
		M.history[#M.history+1] = entry.name

		M.current_path = next_path

		refresh(buf, win, entry.name)
	else
		vim.api.nvim_set_current_win(prev_win)

		vim.api.nvim_cmd({
			cmd = "edit",
			args = { next_path },
		}, {})
	end
end


local function toggle_hidden(buf, win)
	M.show_hidden = not M.show_hidden
	refresh(buf, win, nil)
end


local function close_explorer(win, prev_win)
	vim.api.nvim_win_close(win, false)
	if vim.api.nvim_win_is_valid(prev_win) then
		vim.api.nvim_set_current_win(prev_win)
	end
end


function M.setup_keymaps(buf, win, prev_win)
	local function map(lhs, func)
		vim.keymap.set("n", lhs, func, { buffer = buf })
	end

	map("<CR>", function()
		open_entry(buf, win, prev_win)
	end)

	map("<BS>", function()
		go_to_parent(buf, win)
	end)

	map("R", function()
		refresh(buf, win, nil)
	end)

	map(".", function()
		toggle_hidden(buf, win)
	end)

	map("q", function() 
		close_explorer(win, prev_win)
	end)
end


function M.get_history()
	local res = vim.split(M.current_path, "/")
	res[1]="/"
	return res
end


return M
