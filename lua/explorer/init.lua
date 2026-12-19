local M = {}

M.config = {
    enabled = true,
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
		delete_directory = "<C-d>",
    },
    show_hidden = false,
}

function M.setup(opts)
    opts = opts or {}

    if type(opts) ~= "table" then
        error("Options must be a table.")
    end

    if opts.enabled ~= nil and not (type(opts.enabled) == "boolean") then
        error("Not a Boolean : " .. tostring(opts.enabled) .. ". Expected 'true' or 'false'.")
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

        if type(opts.keymaps) == "table" then
            valid_keymaps = {
                open = true,
                parent = true,
                refresh = true,
                toggle_hidden = true,
                close = true,
                create_file = true,
                create_directory = true,
                delete_file = true,
            }
            for k, v in pairs(opts.keymaps) do
                if not valid_keymaps[k] then
                    error("Unknown key: " .. tostring(k))
                end

                if type(v) ~= "string" then
                    error("Invalid value: " .. k .. ". Value of keymap should be a string.")
                elseif v == "" then
                    error("Invalid value: " .. k .. ". Empty string not allowed.")
                end
            end
        end
    end

    if opts.show_hidden ~= nil and not (type(opts.show_hidden) == "boolean") then
        error("Not a Boolean : " .. tostring(opts.show_hidden) .. ". Expected 'true' or 'false'.")
    end

    M.config = vim.tbl_deep_extend("force", M.config, opts) 
end

local ui = require("explorer.ui")
local nav = require("explorer.navigation")

function M.open()

    if not M.config.enabled then
        return 
    end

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
