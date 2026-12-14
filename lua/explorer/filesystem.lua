local M = {}

local function scanFs(current_path, show_hidden)
	local handle, err = vim.uv.fs_scandir(current_path)

	if not handle then
		vim.notify("Error: " .. tostring(err), vim.log.levels.ERROR)
		return 
	end

	-- local parent_dir = vim.fs.dirname(current_path)
	local entries = {}
	while true do
		local name, type = vim.uv.fs_scandir_next(handle)

		if not name then
			break
		end

		if not show_hidden and (name:sub(1,1) == ".") then
			-- Eat 5Star Do nothing
		else
			entries[#entries+1] = { name=name, type=type }
		end
	end

	return entries
end

local function sortFs(entries)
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

function M.list_filesystem(current_path, show_hidden)
	local entries = scanFs(current_path, show_hidden)

	if not entries then
		return  nil
	end

	sortFs(entries)
	table.insert(entries, 1, { name=current_path, type="directory" })

	return entries 
end

return M
