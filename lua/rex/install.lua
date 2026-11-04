-- Add the Rex half of the pane navigation to the user's Rex config.
--
-- Rex keeps Cmd+Opt+arrows for itself, and only its own config can rebind
-- them, so the plugin can't do this from Neovim alone.
local M = {}

-- rex/navigate.lua in this plugin's checkout, wherever the plugin manager put it.
M.script = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":h:h:h") .. "/rex/navigate.lua"

-- Where the Rex server reads its config from, which honors REX_CONFIG.
function M.config_path()
    local result = vim.system({ "rex", "config", "check" }, { text = true }):wait()
    local path = (result.stdout or ""):match("path: ([^\n]+)")
    return path or vim.fs.joinpath(vim.env.XDG_CONFIG_HOME or vim.fn.expand("~/.config"), "rex", "init.lua")
end

local function is_install_line(line)
    return line:find("dofile(", 1, true) ~= nil and line:find('rex/navigate.lua"', 1, true) ~= nil
end

function M.run()
    if vim.fn.executable("rex") == 0 then
        vim.notify("rex.nvim: `rex` not found on PATH", vim.log.levels.ERROR)
        return
    end

    local path = M.config_path()
    local line = string.format("dofile(%q) -- rex.nvim: Cmd+Opt+arrows move between Rex panes and Neovim windows", M.script)
    local lines = vim.fn.filereadable(path) == 1 and vim.fn.readfile(path) or {}

    -- Replace an earlier install line, such as one from a previous checkout.
    local found = false
    for i, existing in ipairs(lines) do
        if is_install_line(existing) then
            lines[i] = line
            found = true
        end
    end
    if not found then
        table.insert(lines, line)
    end

    vim.fn.mkdir(vim.fs.dirname(path), "p")
    vim.fn.writefile(lines, path)

    local reload = vim.system({ "rex", "config", "reload" }, { text = true }):wait()
    if reload.code ~= 0 then
        vim.notify("rex.nvim: wrote " .. path .. ", but reloading Rex failed: " .. vim.trim(reload.stderr), vim.log.levels.WARN)
        return
    end
    vim.notify("rex.nvim: added the key bindings to " .. path .. " and reloaded Rex")
end

return M
