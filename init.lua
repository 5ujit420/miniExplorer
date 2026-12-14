vim.opt.rtp:prepend(
	vim.fn.expand("~/Projects/lua/sexplorer")
)

package.loaded["explorer.filesystem"] = nil
package.loaded["explorer.ui"] = nil
package.loaded["explorer.navigation"] = nil

local fs = require("explorer.filesystem")
local ui = require("explorer.ui")
local nav = require("explorer.navigation")

local buf = ui.create_buffer()
local win = ui.open_window(buf)

local entries = fs.listFs(nav.current_path, nav.show_hidden)

local line_map = {}
ui.render(buf, nav.current_path, entries, line_map)




local arr = {1, 2, 3, 4, 5}
print(#arr)
arr[#arr]=nil
print(#arr)


-- local prev_win = vim.api.nvim_get_current_win()
-- print(nav.current_path)
-- print(nav.parent_path(nav.current_path))
-- local path = nav.get_history()
-- for i, dir in ipairs(path) do
-- 	print(i, dir)
-- end
