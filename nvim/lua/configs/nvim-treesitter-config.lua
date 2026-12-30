-- nvim-treesitter (`main` branch): installs parsers and ships queries.
-- Highlighting and indentation are enabled per buffer at the bottom.
local M = {}

local languages = {
    'tsx', 'json', 'html', 'css', 'lua', 'vim', 'vimdoc',
    'typescript', 'javascript', 'astro', 'svelte',
    'markdown', 'markdown_inline',
    'c_sharp', 'c', 'cpp', 'rust', 'zig', 'go', 'gomod', 'gowork', 'gosum',
    'blood'
}

-- Parallel builds; the plugin's default of 100 can exhaust memory.
local max_jobs = 4

-- nvim-treesitter does not know Blood, so register its parser. The queries come
-- from the `anomalyco/blood` plugin. This runs on require, before any install or
-- update, because both reload the parser table and then fire `User TSUpdate`.
vim.api.nvim_create_autocmd("User", {
    group = vim.api.nvim_create_augroup("treesitter_custom_parsers", { clear = true }),
    pattern = "TSUpdate",
    callback = function()
        require("nvim-treesitter.parsers").blood = {
            install_info = { url = "https://github.com/anomalyco/tree-sitter-blood" },
        }
    end,
})

-- nvim-treesitter has no option for the compiler or download host, so adjust
-- only its own `tree-sitter build` and `curl` calls. Setting CC/CFLAGS through
-- vim.env instead would leak into every :terminal (cargo, cgo, ...).
local function patch_windows_commands()
    local system = vim.system

    ---@diagnostic disable-next-line: duplicate-set-field
    vim.system = function(cmd, opts, on_exit)
        if cmd[1] == "tree-sitter" and cmd[2] == "build" and vim.fn.executable("zig") == 1 then
            -- The CLI asks for `x86_64-pc-windows-msvc`, which zig cannot
            -- parse. CFLAGS come later on the command line, so this one wins.
            opts = vim.tbl_deep_extend("force", opts or {}, {
                env = { CC = "zig cc", CFLAGS = "--target=x86_64-windows-gnu" },
            })
        elseif cmd[1] == "curl" then
            -- TLS inspection on the office network re-signs github.com without
            -- revocation info, which curl rejects. codeload.github.com (where
            -- GitHub redirects archives anyway) is not affected.
            cmd = vim.tbl_map(function(arg)
                return (arg:gsub(
                    "^https://github%.com/([^/]+/[^/]+)/archive/(.+)%.tar%.gz$",
                    "https://codeload.github.com/%1/tar.gz/%2"
                ))
            end, cmd)
        end
        return system(cmd, opts, on_exit)
    end
end

-- Used as the lazy.nvim `build` step, after the plugin is installed or updated.
function M.update()
    require("nvim-treesitter").update(nil, { max_jobs = max_jobs, summary = true }):wait(600000)
end

function M.setup()
    if vim.fn.has("win32") == 1 then
        patch_windows_commands()
    end

    local treesitter = require("nvim-treesitter")
    -- Passing install_dir puts it first in 'runtimepath'.
    treesitter.setup({ install_dir = vim.fn.stdpath("data") .. "/site" })

    if vim.fn.executable("tree-sitter") == 1 then
        treesitter.install(languages, { max_jobs = max_jobs }) -- skips installed ones
    else
        vim.notify("tree-sitter CLI not found: parsers cannot be installed", vim.log.levels.WARN)
    end

    vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("treesitter_features", { clear = true }),
        callback = function(args)
            local lang = vim.treesitter.language.get_lang(args.match)
            if not lang or not vim.treesitter.language.add(lang) then
                return
            end
            if vim.treesitter.query.get(lang, "highlights") then
                vim.treesitter.start(args.buf, lang)
            end
            if vim.treesitter.query.get(lang, "indents") then
                vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end
        end,
    })
end

return M
