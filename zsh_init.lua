-- ==========================================================================
-- 1. 네오빔 기본 설정
-- ==========================================================================
vim.g.mapleader = " "              -- 리더키(스페이스바) 설정

vim.opt.termguicolors = true
vim.opt.number = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.mouse = "a"                -- 마우스 조작 활성화

-- ==========================================================================
-- 2. lazy.nvim 자동 설치
-- ==========================================================================
local lazypath = vim.fs.joinpath(vim.fn.stdpath("data"), "lazy", "lazy.nvim")

if not vim.uv.fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable",
        lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

-- ==========================================================================
-- 3. 플러그인 설정
-- ==========================================================================
require("lazy").setup({

    -- GitHub 다크 테마 플러그인
    {
        "projekt0n/github-nvim-theme",
        name = "github-theme",
        lazy = false,
        priority = 1000,
        config = function()
            require("github-theme").setup({
                options = {
                    transparent = false,
                    styles = {
                        comments = "italic",
                        keywords = "bold",
                    },
                },
            })
            vim.cmd("colorscheme github_dark_high_contrast")
        end,
    },

    -- 작업 상황 자동 저장 및 복원 (Auto Session)
    {
        "rmagatti/auto-session",
        lazy = false,
        config = function()
            require("auto-session").setup({
                log_level = "error",
                auto_restore_enabled = true,
                auto_save_enabled = true,
                auto_session_enable_last_session = false,
                pre_save_cmds = { "Neotree close" },
                post_restore_cmds = { "Neotree show" },
            })
        end,
    },

    -- 구문 강조 엔진 (Treesitter)
    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate",
        config = function()
            local ok, configs = pcall(require, "nvim-treesitter.configs")
            if ok then
                configs.setup({
                    ensure_installed = { "c", "lua", "vim", "vimdoc", "python" },
                    highlight = { enable = true },
                })
            else
                require("nvim-treesitter").setup({
                    ensure_installed = { "c", "lua", "vim", "vimdoc", "python" },
                    highlight = { enable = true },
                })
            end
        end,
    },

    -- [사이드바] 좌측 폴더 트리 플러그인
    {
        "nvim-neo-tree/neo-tree.nvim",
        branch = "v3.x",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "MunifTanjim/nui.nvim",
        },
        config = function()
            require("neo-tree").setup({
                close_if_last_window = true,
                default_component_configs = {
                    icon = {
                        folder_closed = "[+]",
                        folder_open = "[-]",
                        folder_empty = "[ ]",
                        default = "-",
                    },
                    git_status = {
                        symbols = {
                            added     = "A",
                            modified  = "M",
                            deleted   = "D",
                            renamed   = "R",
                            untracked = "?",
                            ignored   = "I",
                            unstaged  = "U",
                            staged    = "S",
                            conflict  = "C",
                        },
                    },
                },
                window = {
                    width = 30,
                    mappings = {
                        ["<space>"] = "none",
                        ["<RightMouse>"] = function()
                            local keys = vim.api.nvim_replace_termcodes("<LeftMouse>m", true, false, true)
                            vim.api.nvim_feedkeys(keys, "m", true)
                        end,
                        ["<F2>"] = "rename",
                        ["<M-r>"] = "refresh",
                    },
                },
                filesystem = {
                    follow_current_file = { enabled = true },
                    filtered_items = { visible = true },
                    bind_to_cwd = false,
                },
            })
        end,
    },

    -- [상단 탭] 파일 탭 전환 플러그인 (Bufferline)
    {
        "akinsho/bufferline.nvim",
        version = "*",
        dependencies = { "projekt0n/github-nvim-theme" },
        config = function()
            require("bufferline").setup({
                options = {
                    mode = "buffers",
                    numbers = "none",
                    show_buffer_icons = false,
                    show_buffer_close_icons = false,
                    show_close_icon = false,
                    close_command = "bdelete! %d",
                    right_mouse_command = "bdelete! %d",
                    separator_style = "thin",
                    offsets = {
                        {
                            filetype = "neo-tree",
                            text = "EXPLORER",
                            text_align = "center",
                            separator = true,
                        },
                    },
                },
                highlights = {
                    buffer_selected = {
                        fg = "#ffffff",
                        bg = "#1e40af",
                        bold = true,
                    },
                    indicator_selected = {
                        fg = "#3b82f6",
                        bg = "#1e40af",
                    },
                    modified_selected = {
                        fg = "#f59e0b",
                        bg = "#1e40af",
                    },
                    separator_selected = {
                        fg = "#1e40af",
                        bg = "#1e40af",
                    },
                    background = {
                        fg = "#6b7280",
                        bg = "#111827",
                    },
                    buffer_visible = {
                        fg = "#a3a3a3",
                        bg = "#1f2937",
                    },
                },
            })
        end,
    },

}, {
    ui = {
        show = false,
    },
})

-- ==========================================================================
-- 4. 네오빔 시작 시 파일 트리 자동 실행
-- ==========================================================================
vim.api.nvim_create_autocmd("VimEnter", {
    callback = function()
        if vim.fn.argc() == 0 then
            vim.cmd("Neotree show")
        end
    end,
})

-- ==========================================================================
-- 5. 키맵핑 설정
-- ==========================================================================

-- 입력 모드 탈출: jk 및 kj 모두 Esc로 작동
vim.keymap.set("i", "jk", "<Esc>", { silent = true })
vim.keymap.set("i", "kj", "<Esc>", { silent = true })

-- 노멀 모드에서 ';' 만 눌러도 곧바로 명령어 입력(':') 창이 열리도록 설정
vim.keymap.set("n", ";", ":", { silent = false })

-- 노멀 모드에서 u(되돌리기), r(다시 실행)
vim.keymap.set("n", "u", "u", { silent = true })
vim.keymap.set("n", "r", "<C-r>", { silent = true })

-- 버퍼(탭) 전환: Ctrl + h, Ctrl + l
vim.keymap.set("n", "<C-h>", ":BufferLineCyclePrev<CR>", { silent = true })
vim.keymap.set("n", "<C-l>", ":BufferLineCycleNext<CR>", { silent = true })

-- 단어 이동: H(b), L(w)
vim.keymap.set("n", "H", "b", { silent = true })
vim.keymap.set("n", "L", "w", { silent = true })

-- 스페이스바 + e : 좌측 폴더 트리 사이드바 토글
vim.keymap.set("n", "<leader>e", ":Neotree toggle left<CR>", { silent = true })

-- 안전한 버퍼 닫기
vim.keymap.set("n", "<leader>q", function()
    local bd = function(buf)
        buf = buf or vim.api.nvim_get_current_buf()
        local buffers = vim.tbl_filter(function(b)
            return vim.api.nvim_buf_is_valid(b)
            and vim.bo[b].buflisted
            and vim.bo[b].buftype == ""
        end, vim.api.nvim_list_bufs())

        if #buffers <= 1 then
            vim.cmd("enew")
            vim.cmd("bdelete! " .. buf)
        else
            vim.cmd("BufferLineCycleNext")
            vim.cmd("bdelete! " .. buf)
        end
    end

    if vim.bo.filetype == "neo-tree" then
        vim.cmd("wincmd l")
    end
    bd()
end, { silent = true })

-- Normal 모드에서 Tab 키로 코드 창 <-> Neo-tree 파일 트리 포커스 전환
vim.keymap.set("n", "<Tab>", function()
    if vim.bo.filetype == "neo-tree" then
        vim.cmd("wincmd p")
    else
        local neo_tree_win = nil
        for _, win in ipairs(vim.api.nvim_list_wins()) do
            local buf = vim.api.nvim_win_get_buf(win)
            if vim.bo[buf].filetype == "neo-tree" then
                neo_tree_win = win
                break
            end
        end

        if neo_tree_win then
            vim.api.nvim_set_current_win(neo_tree_win)
        else
            vim.cmd("Neotree focus left")
        end
    end
end, { silent = true })

-- 대문자 T (Shift + t) : 현재 파일 경로에서 새 탭에 기본 셸 터미널 실행
vim.keymap.set("n", "T", function()
    local current_dir = vim.fn.expand("%:p:h")
    if current_dir == "" then
        current_dir = vim.fn.getcwd()
    end
    vim.cmd("tabnew")
    vim.cmd("lcd " .. vim.fn.fnameescape(current_dir))
    vim.cmd("terminal")
    vim.cmd("startinsert")
end, { silent = true })

-- Alt + h / Alt + l : 현재 탭 위치 이동
vim.keymap.set("n", "<M-h>", ":BufferLineMovePrev<CR>", { silent = true })
vim.keymap.set("n", "<M-l>", ":BufferLineMoveNext<CR>", { silent = true })

-- ==========================================================================
-- 터미널 모드(Terminal mode) 전용 탈출 및 조작 설정
-- ==========================================================================
vim.keymap.set("t", "jk", [[<C-\><C-n>]], { silent = true })
vim.keymap.set("t", "kj", [[<C-\><C-n>]], { silent = true })
vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]], { silent = true })
vim.keymap.set("t", "<C-l>", "<C-l>", { silent = true })

-- ==========================================================================
-- 6. 클립보드 연동 설정 (X11 xclip)
-- ==========================================================================
if vim.fn.executable("xclip") == 1 then
    vim.g.clipboard = {
        name = "xclip",
        copy = {
            ["+"] = { "xclip", "-quiet", "-selection", "clipboard" },
            ["*"] = { "xclip", "-quiet", "-selection", "primary" },
        },
        paste = {
            ["+"] = { "xclip", "-o", "-selection", "clipboard" },
            ["*"] = { "xclip", "-o", "-selection", "primary" },
        },
        cache_enabled = 0,
    }
end

vim.opt.clipboard = "unnamedplus"

-- ==========================================================================
-- 7. Kitty 전용 LM Mono 폰트 자동 전환 (nvim 진입/종료 및 포커스 기준)
-- ==========================================================================
if vim.env.KITTY_WINDOW_ID and vim.fn.executable("kitty") == 1 then
    local lm_mono_font = "Latin Modern Mono" -- `kitty +list-fonts` 출력 폰트명으로 조정
    local kitty_font_group = vim.api.nvim_create_augroup("KittyNvimFont", { clear = true })
    local font_applied = false

    local function apply_lm_mono()
        if font_applied then
            return
        end
        font_applied = true
        vim.fn.jobstart({
            "kitty",
            "@",
            "--to",
            vim.env.KITTY_LISTEN_ON or "",
            "load-config",
            "-o",
            "font_family=" .. lm_mono_font,
        }, { detach = true })
    end

    local function restore_kitty_font()
        if not font_applied then
            return
        end
        font_applied = false
        vim.fn.jobstart({
            "kitty",
            "@",
            "--to",
            vim.env.KITTY_LISTEN_ON or "",
            "load-config",
        }, { detach = true })
    end

    vim.api.nvim_create_autocmd({ "VimEnter", "FocusGained" }, {
        group = kitty_font_group,
        callback = apply_lm_mono,
    })

    vim.api.nvim_create_autocmd({ "VimLeavePre", "FocusLost" }, {
        group = kitty_font_group,
        callback = restore_kitty_font,
    })
end
