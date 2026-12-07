local api = vim.api

local NAME = "explorer"

local ns = api.nvim_create_namespace(NAME) -- create namespace
api.nvim_set_hl(0, "ExplorerDirectory", {
	bold = true,
})

local prev_win = api.nvim_get_current_win()

-- Create new buffer ( NOT Listed, Scratch buffer )
local listed = false
local scratch = true 
local buf = api.nvim_create_buf(listed, scratch)

-- Open new window and enter
local enter_win = true
local win = api.nvim_open_win(buf, enter_win, { 
	split = "left",
	win = 0, 
})

-- Configure Options for buffer
local bufOpts = {
	-- readonly = true, 
	buftype = "nofile",			-- Don't link buffer to file on disk
	bufhidden = "wipe",         -- Deletes buffer when closed
	swapfile = false,			-- No Swap file (tracks unsaved changes for crash)
	modifiable = false,			-- Restricts modification
	filetype = NAME, 			-- 
}
-- Apply Options to buffer
for k,v in pairs(bufOpts) do
	api.nvim_set_option_value(k, v, { buf = buf })  -- same as vim.bo[buf][k] = v
end

-- Set NAME to buffer
api.nvim_buf_set_name(buf, NAME)

-- Read filesystem and Write to explorer buffer
local line_map = {}									-- maps buffer line to table indices
local show_hidden = false
local function listFilesystem(current_path)
	local handle, err = vim.uv.fs_scandir(current_path)
	local lines = {}
	line_map = {}
	if handle then
		-- Read filesystem
		local entries = {}
		while true do
			local name, type = vim.uv.fs_scandir_next(handle)
			if not name then
				break
			end
			if not show_hidden and (name:sub(1,1) == ".") then
				-- Eat kitkat Do nothing
			else
				entries[#entries+1] = { name=name, type=type }
			end
		end

		-- Organize entries (Sorting)
		table.sort(entries, 
			function(a, b)
				local a_name, b_name = string.lower(a.name), string.lower(b.name)
				local a_type, b_type = string.lower(a.type), string.lower(b.type)
				if a_type ~= b_type then
					return a_type == "directory"
				end
				return a_name < b_name
			end
		)

		lines = {current_path}
		for i, a in ipairs(entries) do
			line_map[i+1] = a
			lines[#lines+1] = a.name
		end

	else 
		lines = {err}
		print("Error: ",err)  -- Replace with vim.notify()
	end
	-- Render entries
	vim.bo[buf].modifiable = true
	api.nvim_buf_set_lines(buf, 0, -1, false, lines)
	vim.bo[buf].modifiable = false

	api.nvim_buf_clear_namespace(buf, ns, 0, -1)
	for row, entry in pairs(line_map) do
		if entry.type == "directory" then
			api.nvim_buf_set_extmark(buf, ns, row-1, 0, {
				line_hl_group = "ExplorerDirectory",
			})
		end
	end
end

local current_path = vim.fn.getcwd()
listFilesystem(current_path)

local pos_hist = {}
local function goToParent()
	local parent_path = vim.fs.dirname(current_path)
	if parent_path == current_path then 
		return 
	end
	print("Exiting to: ", parent_path)
	current_path = parent_path
	listFilesystem(current_path)
	local row = 1
	if #pos_hist > 0 then
		local name = pos_hist[#pos_hist]
		for line, entry in pairs(line_map) do -- O(n) for searching row
			if entry.name == name then
				row = line 
				break 
			end
		end                                   -- O(n) for searching row
		pos_hist[#pos_hist] = nil
	end
	api.nvim_win_set_cursor(win, {row, 0})
	return 
end


-- Keymaps
-- Opening file/dir
vim.keymap.set("n", "<CR>", function() 
	-- Get cursor position (row, col)
	local row = api.nvim_win_get_cursor(win)[1]

	if row == 1 then
		goToParent()
	end


	local entry = line_map[row]
	if not entry then
		return 
	end
	local next_path = vim.fs.joinpath(current_path, entry.name)
	if entry.type == "directory" then
		pos_hist[#pos_hist+1] = entry.name
		print("Entering dir: ", next_path)
		current_path = next_path
		listFilesystem(current_path)
	else
		print("Opening file: ", next_path)
		api.nvim_set_current_win(prev_win)
		api.nvim_cmd({
			cmd = "edit",
			args = { next_path },
		}, {})
	end
end, { buffer = buf })

-- Movin to parent dir
vim.keymap.set("n", "<BS>", function()
	goToParent()
end, { buffer = buf })

local function refreshFilesystem() 
	print("Reloading...")
	local row = api.nvim_win_get_cursor(win)[1]
	local item = line_map[row]
	if not item then 
		listFilesystem(current_path)
		return
	end
	listFilesystem(current_path)
	local name = item.name
	row = 1
	for line, entry in pairs(line_map) do -- O(n) for searching row
		if entry.name == name then
			row = line 
			break 
		end
	end                                   -- O(n) for searching row
	api.nvim_win_set_cursor(win, {row, 0})
end

-- Reload filesystem
vim.keymap.set("n", "R", refreshFilesystem, { buffer = buf })

-- Toggle Hidden file
vim.keymap.set("n", ".", function()
	show_hidden = not show_hidden
	refreshFilesystem()
end, { buffer = buf })


