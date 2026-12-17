package.loaded["explorer"] = nil
package.loaded["explorer.filesystem"] = nil
package.loaded["explorer.ui"] = nil
package.loaded["explorer.navigation"] = nil

vim.opt.rtp:prepend(
    vim.fn.expand("~/Projects/lua/sexplorer")
)

require("explorer").setup({
    enabled = true,
    path_display = "basename",
    width = 10,
    -- position = "right",
    keymaps = {
        -- close = "x",
        -- open = "o",
        --
    },
    -- show_hidden = true,
})

require("explorer").open()

