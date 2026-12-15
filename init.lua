package.loaded["explorer.filesystem"] = nil
package.loaded["explorer.ui"] = nil
package.loaded["explorer.navigation"] = nil

vim.opt.rtp:prepend(
    vim.fn.expand("~/Projects/lua/sexplorer")
)

require("explorer").open()

