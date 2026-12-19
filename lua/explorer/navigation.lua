local fs = require("explorer.filesystem")
local ui = require("explorer.ui")



local M = {}

function M.init(config)
    M.config = config
	M.show_hidden = config.show_hidden or false
	M.current_path = M.current_path or vim.fn.getcwd()
	M.entries = M.entries or {}
	M.history = M.history or {}
	M.row = M.row or nil
end


local function refresh(buf, win, entry_name)
	local old_row = M.row or ui.get_cursor_row(win)
	M.row = nil

	local name = entry_name or (M.entries[old_row] and M.entries[old_row].name or nil)

	local entries = fs.list_filesystem(
        M.current_path,
        M.show_hidden,
        M.config.path_display
    )

	if not entries then
		return 
	end

	local target_row = nil

	if name then
		local row = #entries
		while row>1 do 
			if entries[row].name == name then
				target_row = row
				break
			end
			row = row-1
		end
	end

	target_row = target_row or 1
	
	M.entries = entries

	ui.render(buf, M.entries)
	ui.set_cursor_row(win, target_row)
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
	if vim.api.nvim_win_is_valid(win) then
		vim.api.nvim_win_close(win, false)
	end

	if vim.api.nvim_win_is_valid(prev_win) and prev_win ~= win then
		vim.api.nvim_set_current_win(prev_win)
	end
end


local function create_file(buf, win)
	vim.ui.input({
		prompt = "New file: ",
	}, function(input)
		if not input or input == "" then
			return
		end

		local full_path = vim.fs.joinpath(M.current_path, input)

		local success, err = fs.create_file(full_path)

		if not success then 
			vim.notify("Error: " .. tostring(err), vim.log.levels.ERROR)
			return 
		end

		vim.notify("File created: " .. input, vim.log.levels.INFO)

		refresh(buf, win, input)
	end)
end


local function create_directory(buf, win)
	vim.ui.input({
		prompt = "New directory: ",
	}, function(input)
		if not input or input == "" then
			return
		end

		local full_path = vim.fs.joinpath(M.current_path, input)

		local success, err = fs.create_directory(full_path)

		if not success then 
			vim.notify("Error: " .. tostring(err), vim.log.levels.ERROR)
			return 
		end

		vim.notify("Directory created: " .. input, vim.log.levels.INFO)

		refresh(buf, win, input)
	end)
end

local function delete_file(buf, win)
	local row = vim.api.nvim_win_get_cursor(win)[1]

	local entry = M.entries[row]
	if not entry then
		return 
	end

	if entry.type ~= "file" then
		return 
	end

	vim.ui.select({ "Yes", "No" }, {
		prompt = "Delete this file: ",
	}, function(choice)
		if not (choice == "Yes") then
			return 
		end

		local full_path = vim.fs.joinpath(M.current_path, entry.name)

		local success, err = fs.delete_file(full_path)

		if not success then 
			vim.notify("Error: " .. tostring(err), vim.log.levels.ERROR)
			return 
		end

		vim.notify("File deleted: " .. entry.name, vim.log.levels.INFO)

		refresh(buf, win, nil)
	end)
end

local function delete_directory(buf, win)
	local row = vim.api.nvim_win_get_cursor(win)[1]

	local entry = M.entries[row]
	if not entry then
		return 
	end

	if entry.is_header then
		return 
	end

	if entry.type ~= "directory" then
		return 
	end

	vim.ui.select({ "Yes", "No" }, {
		prompt = "Delete this directory: ",
	}, function(choice)
		if not (choice == "Yes") then
			return 
		end

		local full_path = vim.fs.joinpath(M.current_path, entry.name)

		local success, err = fs.delete_directory(full_path)

		if not success then 
			vim.notify("Error: " .. tostring(err), vim.log.levels.ERROR)
			return 
		end

		vim.notify("Directory deleted: " .. entry.name, vim.log.levels.INFO)

		refresh(buf, win, nil)
	end)
end

function M.refresh(buf, win)
	refresh(buf, win, nil)
end



function M.setup_keymaps(buf, win, prev_win, keymaps)
	local function map(lhs, func)
		vim.keymap.set("n", lhs, func, { buffer = buf })
	end

	map(keymaps.open or "<CR>", function()
		open_entry(buf, win, prev_win)
	end)

	map(keymaps.parent or "<BS>", function()
		go_to_parent(buf, win)
	end)

	map(keymaps.refresh or "R", function()
		refresh(buf, win, nil)
	end)

	map(keymaps.toggle_hidden or ".", function()
		toggle_hidden(buf, win)
	end)

	map(keymaps.close or "q", function() 
		close_explorer(win, prev_win)
	end)

	map(keymaps.create_file or "a", function()
		create_file(buf, win)
	end)

	map(keymaps.create_directory or "A", function()
		create_directory(buf, win)
	end)

	map(keymaps.delete_file or "D", function()
		delete_file(buf, win)
	end)

	map(keymaps.delete_dirctory or "<C-d>", function()
		delete_directory(buf, win)
	end)

	local function autocmd(event, func)
		vim.api.nvim_create_autocmd(event, {
			buffer = buf, 
			callback = func,
		})
	end

	autocmd("WinLeave", function()
		M.row = ui.get_cursor_row(win)
	end)
end


function M.get_path_components()
	local res = vim.split(M.current_path, "/")
	res[1]="/"
	return res
end


return M
