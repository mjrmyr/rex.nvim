-- Run from the repository root: nvim --headless -u NONE -l tests/theme.lua
vim.opt.rtp:prepend(vim.fn.getcwd())

local preferences = vim.fn.tempname()
vim.fn.mkdir(preferences, "p")
local system, open, expand = vim.system, io.open, vim.fn.expand
local appearance, system_dark = "light", true
local system_reads, applications = 0, 0
local colors = { "#000000", "#ff0000", "#00ff00", "#ffff00", "#0000ff", "#ff00ff", "#00ffff", "#ffffff" }
vim.list_extend(colors, vim.deepcopy(colors))
local catalog = vim.json.encode({
    { id = "day", appearance = "light", source = { background = "#ffffff", foreground = "#000000", ansi = colors } },
    { id = "night", appearance = "dark", source = { background = "#000000", foreground = "#ffffff", ansi = colors } },
})

vim.system = function(command)
    assert(command[1] == "defaults", "Unexpected external command")
    local value
    if command[3] == "-g" then
        system_reads = system_reads + 1
        value = system_dark and "Dark" or nil
    elseif command[4] == "Workspace.appearance" then
        value = appearance
    elseif command[4] == "Workspace.lightThemeID" then
        value = "day"
    elseif command[4] == "Workspace.darkThemeID" then
        value = "night"
    else
        error("Unexpected preference: " .. table.concat(command, " "))
    end
    return { wait = function() return { code = value and 0 or 1, stdout = value and value .. "\n" or "" } end }
end
io.open = function(path, mode)
    if path:match("/themes%.json$") then
        return { read = function() return catalog end, close = function() end }
    end
    return open(path, mode)
end
vim.fn.expand = function(path)
    return path == "~/Library/Preferences" and preferences or expand(path)
end
package.loaded["mini.base16"] = { setup = function(opts)
    applications = applications + 1
    assert(opts.palette.base00 == (vim.o.background == "light" and "#ffffff" or "#000000"))
end }

local ok, err = xpcall(function()
    local theme = require("rex.theme")
    assert(select(2, theme.current()) == "day", "Rex light must override macOS dark")
    appearance, system_dark = "dark", false
    assert(select(2, theme.current()) == "night", "Rex dark must override macOS light")
    assert(system_reads == 0, "Explicit Rex appearance must not query macOS")

    for _, value in ipairs({ "system", false }) do
        appearance = value or nil
        system_dark = true
        assert(select(2, theme.current()) == "night", "Auto/unset must follow macOS dark")
        system_dark = false
        assert(select(2, theme.current()) == "day", "Auto/unset must follow macOS light")
    end

    appearance = "light"
    theme.setup()
    assert(vim.o.background == "light")
    local initial_applications = applications
    theme.apply()
    assert(applications == initial_applications, "Unchanged theme must not reapply")

    appearance = "dark"
    vim.api.nvim_exec_autocmds("FocusGained", {})
    assert(vim.o.background == "dark", "FocusGained must pick up changes")

    -- Repeated setup must keep one live watcher and one set of autocmds.
    theme.setup()
    assert(#vim.api.nvim_get_autocmds({ group = "rex.theme", event = "FocusGained" }) == 1)
    appearance = "light"
    vim.fn.writefile({ "changed" }, preferences .. "/com.superlogical.rex.plist")
    assert(vim.wait(2000, function() return vim.o.background == "light" end), "Preferences change must update an open editor")

    appearance = "dark"
    vim.fn.writefile({ "replacement" }, preferences .. "/replacement.plist")
    assert(vim.uv.fs_rename(preferences .. "/replacement.plist", preferences .. "/com.superlogical.rex.plist"))
    assert(vim.wait(2000, function() return vim.o.background == "dark" end), "Atomic preference replacement must update the editor")
end, debug.traceback)

vim.api.nvim_exec_autocmds("VimLeavePre", { group = "rex.theme" })
vim.system, io.open, vim.fn.expand = system, open, expand
vim.fn.delete(preferences, "rf")
if not ok then
    error(err)
end
print("PASS: Rex overrides, Auto fallback, focus refresh, live preferences updates, repeated setup")
