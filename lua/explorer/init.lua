local M = {}

M.config = {
    path_display = "basename",
    width = 30,
    position = "left",
    keymaps = {
        open = "<CR>",
        parent = "<BS>",
        refresh = "R",
        toggle_hidden = ".",
        close = "q",
        create_file = "a",
        create_directory = "A",
        delete_file = "D",
    },
}

function M.setup(opts)
    opts = opts or {}

    if type(opts) ~= "table" then
        error("Options must be a table.")
    end

    if not (opts.path_display == "absolute" 
        or opts.path_display == "basename" 
        or opts.path_display == nil) then
        error("Invalid path_display: " .. tostring(opts.path_display) .. ". Expected 'absolute' or 'basename'.")
    end

    if opts.width ~= nil 
        and not (
            type(opts.width) == "number" 
            and opts.width > 0 
            and opts.width == math.floor(opts.width)
        ) 
    then
        error("Invalid width: " .. tostring(opts.width) .. ". Expected a positive integer.")
    end

    if opts.position ~= nil
        and not (
            opts.position == "left"
            or opts.position == "right"
        )
    then 
        error("Invalid position: " .. tostring(opts.position) .. ". Expected 'left' or 'right'.")
    end

    if opts.keymaps ~= nil then
        if type(opts.keymaps) ~= "table" then
            error("Invalid keymaps. Keymaps must be a table.")
        end
    end

    M.config = vim.tbl_deep_extend("force", M.config, opts) 
end

local ui = require("explorer.ui")
local nav = require("explorer.navigation")

function M.open()
	local buf = ui.create_buffer()
	local prev_win = vim.api.nvim_get_current_win()	
	local win, is_existing = ui.open_window(buf, M.config)

	if is_existing then 
		return 
	end


	ui.setup_highlights()

	nav.init(M.config)
	nav.setup_keymaps(buf, win, prev_win, M.config.keymaps)
	nav.refresh(buf, win)
end

return M
