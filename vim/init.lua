vim.loader.enable()

local IsWSL = vim.fn.has("wsl") == 1
local IsLightMode = vim.env.NVIM_LIGHT_MODE == "1"

local function is_light_mode()
    return IsLightMode
end

-----------------------------------------------------------
-- common options
-----------------------------------------------------------
vim.opt.termguicolors = true
-- sign column を常に1行表示する
vim.opt.signcolumn = 'yes'
-- fold を無効にする
vim.opt.foldenable = false
-- 常にステータスラインを表示する
vim.opt.laststatus = 3
-- swapファイルのディレクトリを変更
vim.opt.directory = vim.fn.stdpath('data') .. '/swp'
-- 保存せずにバッファを切り替えられる
vim.opt.hidden = true
-- 括弧の対応関係を一瞬表示する
vim.opt.showmatch = true
-- yank でクリップボードに入る
vim.opt.clipboard = 'unnamedplus'
if vim.env.TMUX then
  vim.g.clipboard = "tmux"
else
  vim.g.clipboard = "osc52"
end
-- UTF-8 で保存する
vim.opt.fileencoding = 'utf-8'
-- 読込み時に文字コードを自動で判別する(左優先)
vim.opt.fileencodings = 'ucs-bom,utf-8,euc-jp,cp932'
-- 改行コードの自動判別(左優先)
vim.opt.fileformats = 'unix,dos,mac'
-- 文字幅不明の文字に適応する文字幅
vim.opt.ambiwidth = 'single'
-- タブ入力を複数の空白入力に置き換える
vim.opt.expandtab = true
-- 改行時に前の行のインデントを継続する
vim.opt.autoindent = true
-- 改行時に前の行の構文をチェックし次の行のインデントを増減する
vim.opt.smartindent = true
-- tabを可視化
vim.opt.list = true
vim.opt.listchars = { tab = '<->' }
-- １文字入力毎に検索を行う
vim.opt.incsearch = true
-- 検索パターンに大文字小文字を区別しない
vim.opt.ignorecase = true
-- 検索パターンに大文字を含んでいたら大文字小文字を区別する
vim.opt.smartcase = true
-- 検索結果をハイライト
vim.opt.hlsearch = true
-- 行番号を表示
vim.opt.number = true
-- vim.opt.relativenumber = true
-- カーソルラインをハイライト
vim.opt.cursorline = true
-- popup を透過する
vim.opt.pumblend = 10
-- フローティングウィンドウ・ポップアップメニューの枠線
vim.opt.winborder = 'single'
vim.opt.pumborder = 'single'
-- マウスでカーソル移動とスクロール
vim.opt.mouse = 'a'
-- 画面上でタブ文字が占める幅
vim.opt.tabstop = 4
-- smartindentで増減する幅
vim.opt.shiftwidth = 4
-- 連続した空白に対してタブキーやバックスペースキーでカーソルが動く幅
vim.opt.softtabstop = 4
-- 新規ウィンドウを右/下に開く
vim.opt.splitbelow = true
vim.opt.splitright = true
-- CursorHold の時間
vim.opt.updatetime = 300
-- 矩形選択で行末以上に移動できる
vim.opt.virtualedit:append("block")
-- 画面の上下に常にxx行の余裕を持たせてスクロールする
vim.g.scrolloff_default = 10
vim.opt.scrolloff = vim.g.scrolloff_default

-- Tex の filetype を設定
vim.g.tex_flavor = 'latex'

-- [実験的] メッセージ・cmdline を新しい UI (ui2) で表示する
pcall(function() require('vim._core.ui2').enable({}) end)


-----------------------------------------------------------
-- Light mode settings
-----------------------------------------------------------
if IsLightMode then
    vim.g.loaded_python3_provider = 0
    vim.g.loaded_node_provider = 0
    vim.g.loaded_ruby_provider = 0
    vim.g.loaded_perl_provider = 0
end


-----------------------------------------------------------
-- non plugin keybindings
-----------------------------------------------------------
-- leader を space に割当
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

local function set_keymap(...)
    vim.api.nvim_set_keymap(...)
end
local opts = { noremap = true, silent = true }
-- jk でインサートモードを抜ける
set_keymap('i', 'jk', '<ESC>', opts)
-- ESC 2回でサーチのハイライトを消す
set_keymap('n', '<ESC><ESC>', '<CMD>nohlsearch<CR>', opts)
-- 行が折り返し表示されていた場合、行単位ではなく表示行単位でカーソルを移動する
set_keymap('n', 'j', 'gj', opts)
set_keymap('n', 'k', 'gk', opts)
-- 検索結果が画面中央に来るようにする
set_keymap('n', 'n', 'nzz', opts)
set_keymap('n', 'N', 'Nzz', opts)
-- カーソルが常に画面中央に来るようにする
set_keymap('n', 'zx', '<CMD>CenterCursorToggle<CR>zz', opts)
-- visual mode で paste しても register を更新しない
set_keymap("x", "p", [["_dP]], opts)
set_keymap('v', 'P', 'p', opts)
-- insert, command mode 中にカーソル移動する
set_keymap('i', '<C-h>', '<Left>', opts)
set_keymap('i', '<C-l>', '<Right>', opts)
set_keymap('c', '<C-h>', '<Left>', opts)
set_keymap('c', '<C-l>', '<Right>', opts)
-- BS, Del の remap
set_keymap('i', '<C-j>', '<BS>', opts)
set_keymap('i', '<C-k>', '<Del>', opts)
-- buffer の切替
set_keymap('n', '<C-Tab>', ':bn<CR>', opts)
set_keymap('n', '<C-S-Tab>', ':bp<CR>', opts)
set_keymap('n', 'H', ':bp<CR>', opts)
set_keymap('n', 'L', ':bn<CR>', opts)
-- Windows を閉じる
set_keymap('n', '<leader>q', '<C-w>q', opts)

-- LightMode の場合は q で全てのウィンドウを閉じる
if IsLightMode then
    set_keymap('n', 'q', '<Cmd>qa!<CR>', opts)
else
    -- マクロ用キーバインド
    --   q: 記録の開始/終了，@: 再生，cq: 内容の確認
    local macro_reg = 'q'
    vim.keymap.set('n', 'q', function()
        return vim.fn.reg_recording() == '' and ('q' .. macro_reg) or 'q'
    end, { expr = true, desc = 'Macro: start/stop recording' })
    vim.keymap.set('n', '@', '@' .. macro_reg, { desc = 'Macro: play' })
    vim.keymap.set('n', 'cq', function()
        vim.notify(vim.fn.keytrans(vim.fn.getreg(macro_reg)), vim.log.levels.INFO, { title = 'Macro @' .. macro_reg })
    end, { desc = 'Macro: show content' })

    -- キーバインド上書きのため退避
    vim.keymap.set('n', '<leader>@', '@:', { desc = 'Repeat last Ex command' })

    -- マクロの開始・終了を通知
    local macro_group = vim.api.nvim_create_augroup('MacroNotify', { clear = true })
    vim.api.nvim_create_autocmd('RecordingEnter', {
        group = macro_group,
        callback = function()
            vim.notify('Recording @' .. vim.fn.reg_recording(), vim.log.levels.INFO, { title = 'Macro' })
        end,
    })
    vim.api.nvim_create_autocmd('RecordingLeave', {
        group = macro_group,
        callback = function()
            local ev = vim.v.event
            vim.notify(('Recorded @%s: %s'):format(ev.regname, vim.fn.keytrans(ev.regcontents)),
                vim.log.levels.INFO, { title = 'Macro' })
        end,
    })
end

-- LSP 用の Keybindings
local lsp_keybindings = function(client, bufnr)
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { buffer = bufnr, silent = true, desc = 'LSP: go to definition' })
    vim.keymap.set('n', 'gs', vim.lsp.buf.hover, { buffer = bufnr, silent = true, desc = 'LSP: hover' })
    -- diagnostic の内容は virtual_lines (current_line) で表示されるので float は開かない
    vim.keymap.set('n', 'g]', function()
      vim.diagnostic.jump({ count = 1 })
    end, { buffer = bufnr, silent = true, desc = 'Diagnostic: next' })
    vim.keymap.set('n', 'g[', function()
      vim.diagnostic.jump({ count = -1 })
    end, { buffer = bufnr, silent = true, desc = 'Diagnostic: previous' })
end


-----------------------------------------------------------
-- my command
-----------------------------------------------------------
-- カーソルが常に画面の中心になるようにする
vim.api.nvim_create_user_command('CenterCursorToggle', function()
    if vim.o.scrolloff == 999 then
        vim.opt.scrolloff = vim.g.scrolloff_default
    else
        vim.opt.scrolloff = 999
    end
end, {})

-- ファイルを開いたときに最後に編集していたときの位置に戻す
vim.api.nvim_create_autocmd('BufRead', {
    callback = function(opts)
        vim.api.nvim_create_autocmd('BufWinEnter', {
            once = true,
            buffer = opts.buf,
            callback = function()
                local ft = vim.bo[opts.buf].filetype
                local last_known_line = vim.api.nvim_buf_get_mark(opts.buf, '"')[1]
                if
                    not (ft:match('commit') or ft:match('rebase'))
                    and last_known_line > 1
                    and last_known_line <= vim.api.nvim_buf_line_count(opts.buf)
                then
                    vim.api.nvim_feedkeys([[g`"]], 'nx', false)
                end
            end,
        })
    end,
})

-- Darkmode と Lightmode を入れ替える
local is_dark = true
vim.api.nvim_create_user_command(
    'ColorSchemeToggle',
    function()
        if is_dark then
            vim.cmd('colorscheme tokyonight-day')
            is_dark = false
        else
            vim.cmd('colorscheme onedark_dark')
            is_dark = true
        end
    end,
    {}
)


-----------------------------------------------------------
-- plugin settings
-----------------------------------------------------------
local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
    vim.fn.system({
        'git',
        'clone',
        '--filter=blob:none',
        'https://github.com/folke/lazy.nvim.git',
        '--branch=stable',
        lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)


-----------------------------------------------------------
-- lazy setting
-----------------------------------------------------------
local lazy_opt = {
    ui = { border = 'single' },
    checker = {
        enabled = true,
        notify = false,
    },
}

require('lazy').setup({
    -----------------------------------------------------------
    -- Plugin Development
    -----------------------------------------------------------
    {
        dir = "~/git/rapper",
        build = "cargo build --release",
        opts = {
            -- rapper の実行ファイル（nil なら自動で探す）
            cmd = nil,
            -- 規定幅（バッファごとに vim.b.rapper_width で上書き可）
            width = 70,
            -- 句読点のぶら下げ: "over" | "off"
            hang = "over",
            -- 曖昧幅文字（○ ※ … など）の幅
            ambiwidth = 2,
            -- 項目記号や禁則文字を変える JSON（下記）
            config_file = nil,
            -- 自動で有効化するファイル
            filetypes = { "mail", "text" },
            -- <CR> で詰め直す
            auto_reflow_on_newline = true,
            -- 入力中に詰め直す
            auto_wrap = true,
            -- 自動で検査する
            lint = true,
            -- 自動検査をトリガーするイベント
            lint_events = { "BufWritePost", "TextYankPost" },
        }
    },

    -----------------------------------------------------------
    -- colorscheme
    -----------------------------------------------------------
    {
        -- colorscheme
        'olimorris/onedarkpro.nvim',
        lazy = false,
        priority = 1000,
        config = function()
            require('onedarkpro').setup({
                colors = {
                    fg = '#f0f0f0',
                    bg = '#101010',
                },
                options = { cursorline = true },
            })
            vim.cmd("colorscheme onedark_dark")
            vim.api.nvim_set_hl(0, "@punctuation.special.latex", { link = 'Special' })
        end
    }, {
        -- light mode 用 colorscheme
        -- :colorscheme で指定されたときに lazy.nvim が自動で読み込む
        -- (cmd で ColorSchemeToggle を指定すると自作コマンドが上書きされて消える)
        "folke/tokyonight.nvim",
        lazy = true,
        opts = {},
    },
    -----------------------------------------------------------
    -- status line
    -----------------------------------------------------------
    {
        -- lua 製 status line
        'nvim-lualine/lualine.nvim',
        event = 'VeryLazy',
        dependencies = {
            'nvim-tree/nvim-web-devicons'
        },
        opts = { sections = {
            lualine_a = {
                {
                    function() return 'Light' end,
                    cond = is_light_mode,
                },
                'mode',
            },
            lualine_b = {
                'branch',
                'diff',
                'diagnostics',
            },
            lualine_c = {
                {
                    'filename',
                    file_status = true,
                    path = 4,
                },
                'selectioncount',
            },
            lualine_x = {
                {
                    require('lazy.status').updates,
                    cond = require('lazy.status').has_updates,
                },
                'lsp_status'
            },
            lualine_y = {
                'encoding',
                'fileformat',
                'filetype',
            },
            lualine_z = {
                '%c',
                '%l/%L:%2p%%',
            }
        }
    }
    },
    -----------------------------------------------------------
    -- non lua plugins
    -----------------------------------------------------------
    {
        -- 囲い文字をテキストオブジェクトとして扱う
        'machakann/vim-sandwich',
        cond = not IsLightMode,
        event = 'VeryLazy',
    }, {
        -- Whitespace を強調
        'ntpeters/vim-better-whitespace',
        cond = not IsLightMode,
        -- BufWinEnter/FileType で有効化されるので，それより前の BufReadPre で読み込む
        -- (VeryLazy だと起動時に開いたファイルが強調されない)
        event = { 'BufReadPre', 'BufNewFile' },
        init = function()
            vim.g.better_whitespace_filetypes_blacklist = {
                'diff', 'qf', 'help', 'snacks_dashboard'
            }
            -- colorscheme 変更時の HL 変更を防止
            vim.g.better_whitespace_guicolor = '#CF572D'
        end
    }, {
        -- latex 用エコシステム
        'lervag/vimtex',
        lazy = false, -- 公式の推奨
        init = function()
            -- tex ファイルコンパイル時に pdf を開くビューワー
            if IsWSL then
                vim.g.vimtex_view_general_viewer = 'wsl-open'
            else
                vim.g.vimtex_view_method = 'zathura'
            end
            -- tex ファイルをコンパイルするコマンド
            vim.g.vimtex_compiler_method = 'generic'
            vim.g.vimtex_compiler_generic = { command = 'make all' }
            -- VimTex のハイライトを無効にする
            vim.g.vimtex_syntax_enabled = 0
        end
    }, {
        -- not Writable なファイルを変更できるようにする
        'lambdalisue/vim-suda',
        cond = not IsLightMode,
        lazy = false, -- 読込権限不足への対応に必須
        init = function()
            vim.g.suda_smart_edit = 1
        end,
    }, {
        -- tmux と連携してウィンドウを移動する
        "christoomey/vim-tmux-navigator",
        keys = {
            { "<C-h>", "<cmd><C-U>TmuxNavigateLeft<cr>" },
            { "<C-j>", "<cmd><C-U>TmuxNavigateDown<cr>" },
            { "<C-k>", "<cmd><C-U>TmuxNavigateUp<cr>" },
            { "<C-l>", "<cmd><C-U>TmuxNavigateRight<cr>" },
        },
    },
    -----------------------------------------------------------
    -- lua plugins
    -----------------------------------------------------------
    {
        -- Insert mode から抜けると IME を無効にする
        'keaising/im-select.nvim',
        event = 'InsertEnter',
        cond = not IsLightMode and vim.env.SSH_CLIENT == nil,
        config = function()
            local opt = {}
            if IsWSL then
                opt['default_im_select'] = '0'
                opt['default_command'] = 'spzenhan.exe'
            else
                opt['default_im_select'] = 'keyboard-jp'
                opt['default_command'] = 'fcitx5-remote'
            end
            require('im_select').setup(opt)
        end,
    }, {
        'nmac427/guess-indent.nvim',
        cond = not IsLightMode,
        event = { "BufReadPost", "BufNewFile" },
        opts = {}
    }, {
        -- 括弧の補完
        "windwp/nvim-autopairs",
        cond = not IsLightMode,
        event = "InsertEnter",
        opts = {
            check_ts = true,
            enable_check_bracket_line = true,
        },
    }, {
        -- 言語ごとの閉じ記号を自動で補完する
        "RRethy/nvim-treesitter-endwise",
        cond = not IsLightMode,
        event = { 'BufReadPre', 'BufNewFile' },
    }, {
        -- 1行/複数行の関数引数を展開/折りたたむ
        'Wansmer/treesj',
        keys = {{
            '<leader>m',
            ':TSJToggle<CR>',
            desc = "Extract/Fold argument",
            mode = { 'n' },
        }},
        opts = { use_default_keymaps = false, },
    }, {
        -- markdown のプレビューを表示する
        'iamcco/markdown-preview.nvim',
        ft = { 'markdown' },
        cmd = { 'MarkdownPreview', 'MarkdownPreviewStop', 'MarkdownPreviewToggle' },
        build = function()
            vim.fn["mkdp#util#install"]()
        end,
        init = function()
            vim.g.mkdp_filetypes = { "markdown" }
        end,
    }, {
        -- カラーコードに色をつける
        "catgoose/nvim-colorizer.lua",
        cond = not IsLightMode,
        event = { "BufReadPre", "BufNewFile" },
        opts = {
            lazy_load = true,
            options = { tailwind = { enable = false } }
        },
    }, {
        -- TODO などを目立たせる
        'folke/todo-comments.nvim',
        cond = not IsLightMode,
        event = { 'BufReadPre', 'BufNewFile' },
        dependencies = { 'nvim-lua/plenary.nvim' },
        opts = {},
    }, {
        -- タイムアウトするとマッピング一覧を表示する
        'folke/which-key.nvim',
        event = 'VeryLazy',
        opts = {},
    }, {
        -- Git の状態を表示
        'lewis6991/gitsigns.nvim',
        event = 'VeryLazy',
        opts = {
            signcolumn = true,
            numhl = false,
        }
    }, {
        -- 構文解析ツールを管理
        "nvim-treesitter/nvim-treesitter",
        cond = not IsLightMode,
        lazy = false,
        build = ":TSUpdate",

        config = function()
            vim.api.nvim_create_autocmd("FileType", {
                callback = function()
                    pcall(vim.treesitter.start)
                end,
            })
        end,
    }, {
        -- funny plugins
        'eandrju/cellular-automaton.nvim',
        cmd = 'CellularAutomaton',
    }, {
        -- f を高機能にする
        'smoka7/hop.nvim',
        -- f/F/t/T を最初に押したときに読み込む
        keys = (function()
            local function hint(after, current_line_only)
                return function()
                    local directions = require('hop.hint').HintDirection
                    require('hop').hint_char1({
                        direction = after and directions.AFTER_CURSOR or directions.BEFORE_CURSOR,
                        current_line_only = current_line_only,
                    })
                end
            end
            local modes = { 'n', 'x', 'o' }
            return {
                { 'f', hint(true, true), mode = modes, desc = 'Hop: char (line, forward)' },
                { 'F', hint(false, true), mode = modes, desc = 'Hop: char (line, backward)' },
                { 't', hint(true, false), mode = modes, desc = 'Hop: char (forward)' },
                { 'T', hint(false, false), mode = modes, desc = 'Hop: char (backward)' },
            }
        end)(),
        opts = {},
    }, {
        -- buffer line プラグイン
        'akinsho/bufferline.nvim',
        cond = not IsLightMode,
        event = 'VeryLazy',
        dependencies = { 'nvim-tree/nvim-web-devicons' },
        opts = {
            options = { separator_style = 'padded_slant' }
        },
    }, {
        -- 行番号を打つと peek する
        'nacro90/numb.nvim',
        -- コマンドラインでしか使わない
        event = 'CmdlineEnter',
        opts = {},
    }, {
        -- vim 上で翻訳する
        'uga-rosa/translate.nvim',
        opts = {},
        keys = {
            { '<leader>t', ':Translate ja -output=floating<CR>', mode = { 'n', 'v' }, desc = 'Translate', silent = true }
        },
    }, {
        -- Markdown ファイルの見た目を豪華に
        'MeanderingProgrammer/render-markdown.nvim',
        ft = { "markdown" },
        opts = {
            file_types = { "markdown" },
            code = {
                border = 'thin',
            },
            heading = {
                show_underline = true,
            },
            pipe_table = {
                wrap = false,
            },
            -- カーソル行も描画したままにする (スクロールバグ対策)
            anti_conceal = {
                enabled = false,
            },
            win_options = {
                concealcursor = {
                    rendered = 'nc',
                },
            },
        },
    }, {
        -- mode にあわせて CursorLineNr の highlight を変更する
        'mawkler/modicator.nvim',
        event = 'VeryLazy',
        opts = {},
    }, {
        -- terminal の見た目をよくする
        'akinsho/toggleterm.nvim',
        keys = {
            { '<C-t>', '<CMD>ToggleTerm direction=float<CR>', mode = {'n', 'v', 'i', 't'}, desc = 'Open Term: Float' },
            { '<leader>yt', '<CMD>ToggleTerm direction=horizontal size=10<CR>', mode = {'n'}, desc = 'Open Term: Horizontal' },
            { '<leader>yy', '<CMD>ToggleTerm direction=vertical size=50<CR>', mode = {'n'}, desc = 'Open Term: Vertical' },
        },
        opts = {
            on_open = function(term)
                vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]], {
                    buffer = term.bufnr,
                    silent = true,
                    desc = "Enter normal mode",
                })
            end,
        }
    },
    -----------------------------------------------------------
    -- Snacks: All-in-One Utility Plugin
    -----------------------------------------------------------
    {
        -- utility plugin
        "folke/snacks.nvim",
        lazy = false,
        opts = {
            dashboard = { enabled = true },
            bigfile = {
                enabled = true,
                notify = false,
            },
            quickfile = { enabled = true },
            scratch = {
                enabled = true,
                ft = "markdown",
                autowrite = true,
                filekey = {
                    id = "Inbox",
                    cwd = false,
                    branch = false,
                    count = false,
                },
            },
            styles = {
                scratch = {
                    width = 200,
                    height = 50,
                },
            },
            indent = { enabled = true },
            scope = { enabled = true },
            words = { enabled = true },
            picker = { enabled = true },
            scroll = { enabled = true },
            explorer = { enabled = true },
            input = { enabled = true },
            notifier = {
                enabled = true,
                timeout = 3000,
            },

            terminal = { enabled = false },
            statuscolumn = { enabled = false },
        },
        keys = {
            -- bufdelete
            { "<C-q>", function() Snacks.bufdelete.delete() end, desc = "Delete current buffer", mode = { "n", "v" }},
            -- Git Blame
            { "gb", function() Snacks.git.blame_line() end, desc = "Show Git log of this line", mode = { "n" }},
            -- Lazygit
            { "<leader>g", function() Snacks.lazygit() end, desc = "Open Lazygit", mode = { "n" }},
            -- Scratch
            { "<leader>,", function() Snacks.scratch.select() end, desc = "Select Scratch", mode = { "n" }},
            {
                "<leader>.",
                function()
                   Snacks.scratch({filekey = { id = os.date("%Y-%m-%d ") }})
                end,
                desc = "Open Today Memo",
                mode = { "n" }
            },
            {
                "<leader>/",
                function()
                   Snacks.scratch({filekey = { id = "Inbox" }})
                end,
                desc = "Open Shared Memo",
                mode = { "n" }
            },
            -- Picker (Telescope alternative)
            { "<leader>ff", function() Snacks.picker.files() end, desc = "Find files" },
            { "<leader>fg", function() Snacks.picker.grep() end, desc = "Live grep" },
            { "<leader><space>", function() Snacks.picker.smart() end, desc = "Live grep" },
            -- Explorer
            { "<leader>o", function() Snacks.explorer() end, desc = "File explorer" },
        },
    },
    -----------------------------------------------------------
    -- completion plugins
    -----------------------------------------------------------
    {
        -- Completion
        'saghen/blink.cmp',
        cond = not IsLightMode,
        version = '1.*',
        event = { 'InsertEnter', 'CmdlineEnter' },
        dependencies = { 'rafamadriz/friendly-snippets' },
        ---@module 'blink.cmp'
        ---@type blink.cmp.Config
        opts = {
            keymap = {
                preset = 'none',
                ['<Tab>'] = { 'select_next', 'snippet_forward', 'show', 'fallback' },
                ['<S-Tab>'] = { 'select_prev', 'snippet_backward', 'fallback' },
                ['<C-s>'] = { 'show', 'show_documentation', 'hide_documentation' },
                ['<C-c>'] = { 'cancel', 'fallback' },
                -- 候補を選択しているときだけ確定する
                ['<CR>'] = { 'accept', 'fallback' },
                -- 未選択なら先頭の候補で確定する
                ['<S-CR>'] = { 'select_and_accept', 'fallback' },
                ['<C-n>'] = { 'select_next', 'fallback' },
                ['<C-p>'] = { 'select_prev', 'fallback' },
                ['<C-b>'] = { 'scroll_documentation_up', 'fallback' },
                ['<C-f>'] = { 'scroll_documentation_down', 'fallback' },
            },
            completion = {
                list = { selection = { preselect = false, auto_insert = true } },
                menu = {
                    border = 'single',
                    draw = {
                        columns = { { 'kind_icon' }, { 'label', 'label_description', gap = 1 }, { 'kind' } },
                    },
                },
                documentation = {
                    auto_show = true,
                    auto_show_delay_ms = 200,
                    window = { border = 'single' },
                },
            },
            signature = { enabled = true, window = { border = 'single' } },
            snippets = { preset = 'default' },
            sources = {
                default = { 'lazydev', 'lsp', 'path', 'snippets', 'buffer' },
                providers = {
                    lazydev = {
                        name = 'LazyDev',
                        module = 'lazydev.integrations.blink',
                        score_offset = 100,
                    },
                    buffer = { min_keyword_length = 3 },
                    snippets = {
                        opts = {
                            -- 自作スニペット (dotfile の vim/snip へのリンク)
                            search_paths = { vim.fn.stdpath('data') .. '/snip' },
                            -- global.json を全 filetype で使う
                            global_snippets = { 'all', 'global' },
                        },
                    },
                },
            },
            cmdline = {
                keymap = { preset = 'cmdline' },
                completion = { menu = { auto_show = true } },
            },
        },
        opts_extend = { 'sources.default' },
    },
    -----------------------------------------------------------
    -- Adapter Plugins
    -----------------------------------------------------------
    {
        -- LSP 用のデータセット
        'neovim/nvim-lspconfig',
        cond = not IsLightMode,
        event = { 'BufReadPre', 'BufNewFile'},
        config = function()
            vim.lsp.config("*", {
                capabilities = require("blink.cmp").get_lsp_capabilities(),
            })
        end,
    }, {
        -- LSP ツールをインストール&セットアップ
        'mason-org/mason.nvim',
        cond = not IsLightMode,
        cmd = "Mason",
        opts = { ui = { border = 'single' } }
    }, {
        -- Mason と LSPConfig を連携させる
        'mason-org/mason-lspconfig.nvim',
        cond = not IsLightMode,
        dependencies = {
            'mason-org/mason.nvim',
            'neovim/nvim-lspconfig',
        },
        event = { 'BufReadPre', 'BufNewFile'},
        opts = {
            automatic_enable = {
                exclude = {
                    "rust_analyzer",
                }
            },
        },
    }, {
        -- LSP のセットアップ状態を表示する
        'j-hui/fidget.nvim',
        cond = not IsLightMode,
        event = 'LspAttach',
        opts = {},
    }, {
        -- Rust 用 LSP
        'mrcjkb/rustaceanvim',
        cond = not IsLightMode,
        lazy = false, -- 公式の推奨
    }, {
        -- Flutter 用統合開発環境
        'nvim-flutter/flutter-tools.nvim',
        cond = not IsLightMode,
        ft = {'dart'},
        dependencies = {
            'nvim-lua/plenary.nvim',
        },
        opts = {},
    }, {
        -- init.lua 用 LSP
        "folke/lazydev.nvim",
        cond = not IsLightMode,
        ft = "lua",
        opts = {
          library = {
            { path = "${3rd}/luv/library", words = { "vim%.uv" } },
          },
        },
    }, {
        -- formatter を設定
        "stevearc/conform.nvim",
        cond = not IsLightMode,
        event = {'BufReadPre', 'BufNewFile'},
        config = function()
            require("conform").setup({
                formatters_by_ft = {
                    lua = { "stylua" },
                    python = { "ruff_format" },
                    rust = { "rustfmt" },

                    javascript = { "prettier" },
                    typescript = { "prettier" },
                    javascriptreact = { "prettier" },
                    typescriptreact = { "prettier" },
                    json = { "prettier" },
                    yaml = { "prettier" },
                    markdown = { "prettier" },

                    sh = { "shfmt" },
                },

                -- save 時に自動でフォーマットする
                format_on_save = function(bufnr)
                    if not vim.b[bufnr].format_on_save_enabled then
                        return
                    end

                    return {
                        timeout_ms = 500,
                        lsp_format = "fallback",
                    }
                end,
            })

            -- format コマンド
            vim.api.nvim_create_user_command(
                "Format",
                    function()
                        require("conform").format({
                            async = true,
                            lsp_format = "fallback",
                        })
                    end,
                { desc = "Format current buffer", }
            )

            vim.keymap.set("n", "<leader>f", "<cmd>Format<CR>", {
                desc = "Format current buffer",
            })

            -- format on save を切り替えるコマンド
            vim.api.nvim_create_user_command("FormatOnSaveToggle", function()
                vim.b.format_on_save_enabled = not vim.b.format_on_save_enabled

                vim.notify(
                    "Format on save: "
                    .. (vim.b.format_on_save_enabled and "enabled" or "disabled")
                    .. " for current buffer"
                )
            end, { desc = "Toggle format on save for current buffer", })

            vim.keymap.set("n", "<leader>tf", "<cmd>FormatOnSaveToggle<CR>", {
                desc = "Toggle format on save",
            })

        end
    }
    },
lazy_opt
)


-----------------------------------------------------------
-- LSP Settings
-----------------------------------------------------------

if not IsLightMode then
    -- 型情報を補足する
    vim.lsp.inlay_hint.enable()
    vim.api.nvim_create_user_command('InlayHintToggle', function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
        vim.notify(string.format("Inlay Hint: %s", vim.lsp.inlay_hint.is_enabled()))
    end, {})

    -- diagnostic の行末表示を無効，カーソル行の diagnostic のみ virtual_lines で表示
    local diagnostic_virtual_lines = { current_line = true }
    vim.diagnostic.config({
        virtual_text = false,
        virtual_lines = diagnostic_virtual_lines,
        float = { focusable = false },
    })

    -- diagnostic の virtual_lines 表示を切り替える
    vim.keymap.set("n", "<leader>d", function()
        local enabled = vim.diagnostic.config().virtual_lines ~= false
        vim.diagnostic.config({ virtual_lines = (not enabled) and diagnostic_virtual_lines or false })
        vim.notify(string.format("Show Diagnostic: %s", not enabled))
    end, {
        desc = "Toggle diagnostic virtual lines",
    })

    -- LSP がアタッチされたときに keybindings を設定
    vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('LspAttachSettings', {}),
        callback = function(args)
            local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
            local bufnr = args.buf

            lsp_keybindings(client, bufnr)
        end,
    })
end
