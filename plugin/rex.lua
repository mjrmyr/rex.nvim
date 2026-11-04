vim.api.nvim_create_user_command("RexInstallKeys", function()
    require("rex.install").run()
end, { desc = "Add rex.nvim's key bindings to the Rex config" })
