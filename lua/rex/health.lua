-- :checkhealth rex
local M = {}

local health = vim.health

local function check_theme()
    health.start("rex.nvim: theme")
    if not pcall(require, "mini.base16") then
        health.error("mini.base16 not found", { "Install nvim-mini/mini.nvim" })
        return
    end

    local theme, id = require("rex.theme").current()
    if not id then
        health.warn("Rex has no theme set for the current appearance", { "Is the Rex app installed?" })
    elseif not theme then
        health.error("Rex theme '" .. id .. "' not found in the app's theme catalog", {
            "Themes imported into Rex aren't supported yet",
        })
    else
        health.ok("Using Rex theme '" .. theme.name .. "' (" .. theme.appearance .. ")")
    end
end

local function check_navigation()
    health.start("rex.nvim: navigation")
    local script = require("rex.install").script
    local keymap = vim.system({ "rex", "keymap" }, { text = true }):wait().stdout or ""

    for _, direction in ipairs({ "left", "right", "up", "down" }) do
        local key = "alt+cmd+" .. direction
        local source = keymap:match("\n" .. vim.pesc(key) .. "%s+nvim_focus%s+%S+%s+(%S+)")
        if not source then
            health.error(key .. " isn't bound to rex.nvim", { "Run :RexInstallKeys" })
        elseif source:sub(1, #script) ~= script then
            health.warn(key .. " comes from another copy of rex.nvim: " .. source, { "Run :RexInstallKeys" })
        else
            health.ok(key .. " moves between Rex panes and Neovim windows")
        end
    end
end

function M.check()
    health.start("rex.nvim")
    if vim.fn.executable("rex") == 0 then
        health.error("`rex` not found on PATH", { "Install the Rex app, which includes the CLI" })
        return
    end
    health.ok("`rex` found")
    if require("rex.navigate").rex_session() then
        health.ok("Running inside Rex")
    else
        health.warn("Not running inside Rex, so navigation stops at Neovim's own windows")
    end

    check_theme()
    check_navigation()
end

return M
