local M = {}

local function scan_filesystem(current_path, show_hidden)
	local handle, err = vim.uv.fs_scandir(current_path)

	if not handle then
		vim.notify("Error: " .. tostring(err), vim.log.levels.ERROR)
		return 
	end

	local entries = {}
	while true do
		local name, type = vim.uv.fs_scandir_next(handle)

		if not name then
			break
		end

		if not show_hidden and (name:sub(1,1) == ".") then
			-- Eat 5Star Do nothing
		else
			entries[#entries+1] = { 
				name=name, 
				display_name=name, 
				type=type,
				is_header=false,
			}
		end
	end

	return entries
end

local function sort_entries(entries)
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
end

local function is_safe_to_delete(path) 
	local abs_path = vim.fs.normalize(vim.fn.fnamemodify(path, ":p"))
	local home = vim.fs.normalize(vim.fn.expand("~"))
	local cwd = vim.fs.normalize(vim.fn.getcwd())

	if abs_path == "/" 
	or abs_path == home 
	or abs_path == cwd 
	or vim.fs.relpath(abs_path, cwd) ~= nil then
		return false;
	end

	return true;
end

function M.list_filesystem(current_path, show_hidden, path_display)
	local entries = scan_filesystem(current_path, show_hidden)

	if not entries then
		return  nil
	end

	sort_entries(entries)
	table.insert(entries, 1, { 
		name = current_path, 
		display_name = (path_display == "absolute"
                        and current_path 
                        or vim.fs.basename(current_path)), 
		type = "directory",
		is_header = true,
	})

	return entries 
end

function M.create_file(path)
	local fd, err = vim.uv.fs_open(path, "wx", 420, nil)
	
	if not fd then
		return nil, err
	end

	local success, err = vim.uv.fs_close(fd)

	if not success then
		return nil, err
	end

	return true
end

function M.create_directory(path)
	local success, err = vim.uv.fs_mkdir(path, 493, nil)
	
	if not success then
		return nil, err
	end

	return true
end

function M.delete_file(path)
	local success, err = vim.uv.fs_unlink(path)

	if not success then
		return nil, err
	end

	return true
end

function M.delete_directory(path)
	-- local success, err = vim.uv.fs_rmdir(path)
	local success = false
	is_safe_to_delete(path)

	if not success then
		return nil, err
	end

	return true
end

return M
