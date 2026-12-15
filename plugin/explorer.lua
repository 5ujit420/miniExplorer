vim.api.nvim_create_user_command("Explorer", function()
    require("explorer").open()
end, {})

