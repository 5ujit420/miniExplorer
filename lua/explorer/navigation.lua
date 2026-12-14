local fs = require("explorer.filesystem")
local ui = require("explorer.ui")


local M = {}

M.show_hidden = false
M.current_path = vim.fn.getcwd()
M.entries = {}
M.history = {}




local function go_to_parent(buf)
	local parent_path = vim.fs.dirname(M.current_path)

	M.history[#M.history] = nil
	
	M.current_path = parent_path

	M.entries = fs.list_filesystem(M.current_path, M.show_hidden)

	ui.render(buf, M.entries)
end


local function open_entry(buf, win, prev_win)
	print(#M.entries)
	local row = vim.api.nvim_win_get_cursor(win)[1]

	local entry = M.entries[row]
	if not entry then
		return 
	end

	if M.current_path == entry.name then
		go_to_parent(buf)
		print(#M.entries)
		return 
	end

	local next_path = vim.fs.joinpath(M.current_path, entry.name)
	if entry.type == "directory" then
		print("Entering dir: ", next_path)

		M.history[#M.history+1] = entry.name

		M.current_path = next_path

		M.entries = fs.list_filesystem(M.current_path, M.show_hidden)

		ui.render(buf, M.entries)
	else
		print("Opening file: ", next_path)

		vim.api.nvim_set_current_win(prev_win)

		vim.api.nvim_cmd({
			cmd = "edit",
			args = { next_path },
		}, {})

	end
	print(#M.entries)
end


local function refresh()
end


local function toggle_hidden(buf)
	M.show_hidden = not M.show_hidden
	M.entries = fs.list_filesystem(M.current_path, M.show_hidden)
	ui.render(buf, M.entries)
end


local function close_explorer()
end


function M.setup_keymaps(buf, win, prev_win)
	local function map(lhs, func)
		vim.keymap.set("n", lhs, func, { buffer = buf })
	end

	map("<CR>", function()
		open_entry(buf, win, prev_win)
	end)

	map("<BS>", function()
		go_to_parent(buf)
	end)

	map("R", function()
		refresh(buf)
	end)

	map(".", function()
		toggle_hidden(buf)
	end)

	map("q", function() 
		close_explorer(buf, win)
	end)
end


function M.get_history()
	local res = vim.split(M.current_path, "/")
	res[1]="/"
	return res
end


return M

-- local function goToParent(M.current_path)
-- 	local parent_path = vim.fs.dirname(M.current_path)
--
-- 	if parent_path == M.current_path then 
-- 		return 
-- 	end
--
-- 	M.current_path = parent_path
--
-- 	fs.list_filesystem(M.current_path, M.show_hidden)
--
-- 	local row = 1
-- 	if #pos_hist > 0 then
-- 		local name = pos_hist[#pos_hist]
-- 		for line, entry in pairs(M.entries) do -- O(n) for searching row
-- 			if entry.name == name then
-- 				row = line 
-- 				break 
-- 			end
-- 		end                                   -- O(n) for searching row
-- 		pos_hist[#pos_hist] = nil
-- 	end
-- 	vim.api.nvim_win_set_cursor(win, {row, 0})
-- 	return 
-- end
--
--
--
--
--
--
-- vim.keymap.set("n", "<CR>", function() 
-- 	-- Get cursor position (row, col)
-- 	local row = vim.api.nvim_win_get_cursor(win)[1]
--
-- 	if row == 1 then
-- 		goToParent()
-- 		return 
-- 	end
--
-- 	local entry = M.entries[row]
-- 	if not entry then
-- 		return 
-- 	end
-- 	local next_path = vim.fs.joinpath(M.current_path, entry.name)
-- 	if entry.type == "directory" then
-- 		pos_hist[#pos_hist+1] = entry.name
-- 		print("Entering dir: ", next_path)
-- 		M.current_path = next_path
-- 		fs.list_filesystem(M.current_path, M.show_hidden)
-- 	else
-- 		print("Opening file: ", next_path)
-- 		vim.api.nvim_set_current_win(prev_win)
-- 		vim.api.nvim_cmd({
-- 			cmd = "edit",
-- 			args = { next_path },
-- 		}, {})
-- 	end
-- end, { buffer = buf })
--
--
--
--
--
--
--
--
--
--
--
--
--
--
--
--
--
-- -- Movin to parent dir
-- vim.keymap.set("n", "<BS>", function()
-- 	goToParent()
-- end, { buffer = buf })
--
-- local function refreshFilesystem()
--     local row = vim.api.nvim_win_get_cursor(win)[1]
--
-- 	fs.list_filesystem(M.current_path, M.show_hidden)
--
--     local item = M.entries[row]
--     local name = item and item.name
--     local target_row = 1
--
--     if name then
--         for line, entry in pairs(M.entries) do
--             if entry.name == name then
--                 target_row = line
--                 break
--             end
--         end
--     else
--         target_row = math.min(row, vim.api.nvim_buf_line_count(buf))
--     end
--
--     vim.api.nvim_win_set_cursor(win, {target_row, 0})
-- end
--
-- -- Reload fs
-- vim.keymap.set("n", "R", refreshFilesystem, { buffer = buf })
--
-- -- Toggle Hidden file
-- vim.keymap.set("n", ".", function()
-- 	M.show_hidden = not M.show_hidden
-- 	refreshFilesystem()
-- end, { buffer = buf })
--
-- -- Close Explorer
-- --
-- vim.keymap.set("n", "q", function()
-- 	--code
-- 	vim.api.nvim_win_close(win, false)
-- 	if vim.api.nvim_win_is_valid(prev_win) then
-- 		vim.api.nvim_set_current_win(prev_win)
-- 	end
-- end, { buffer = buf })
