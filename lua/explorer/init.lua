vim.opt.rtp:prepend(
	vim.fn.expand("~/Projects/lua/sexplorer")
)

package.loaded["explorer.filesystem"] = nil
package.loaded["explorer.ui"] = nil
package.loaded["explorer.navigation"] = nil

local fs = require("explorer.filesystem")
local ui = require("explorer.ui")
local nav = require("explorer.navigation")

local prev_win = vim.api.nvim_get_current_win()	-- should always be executed before ui.create_buffer and ui.open_window

local buf = ui.create_buffer()
local win = ui.open_window(buf)

nav.setup_keymaps(buf, win, prev_win)

nav.entries = fs.list_filesystem(nav.current_path, nav.show_hidden)

ui.render(buf, nav.entries)





-- local prev_win = vim.api.nvim_get_current_win()
-- print(nav.current_path)
-- print(nav.parent_path(nav.current_path))
-- local path = nav.get_history()
-- for i, dir in ipairs(path) do
-- 	print(i, dir)
-- end
