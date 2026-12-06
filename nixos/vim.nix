
{ config, pkgs, lib, ... }:

let
  # Python interpreter with debugpy included
  debugpyPython = pkgs.python3.withPackages (ps: [
    ps.debugpy
  ]);

  # LLVM debugger adapter for C and C++
  lldbDap = lib.getExe' pkgs.lldb "lldb-dap";

in
{
  programs.neovim = {
    enable = true;
    package = pkgs.neovim-unwrapped;

    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    vimdiffAlias = true;

    withPython3 = true;
    withNodeJs = true;

    plugins = with pkgs.vimPlugins; [

      # ==============================
      # CORE / DEPENDENCIES
      # ==============================

      plenary-nvim
      nui-nvim
      nvim-web-devicons

      # ==============================
      # START SCREEN
      # ==============================

      alpha-nvim

      # ==============================
      # SEARCH / NAVIGATION
      # ==============================

      telescope-nvim
      telescope-fzf-native-nvim
      project-nvim
      neo-tree-nvim

      # ==============================
      # UI
      # ==============================

      lualine-nvim
      bufferline-nvim
      which-key-nvim

      # ==============================
      # TREESITTER
      # ==============================

      (nvim-treesitter.withPlugins (p: with p; [
        bash
        c
        cpp
        lua
        nix
        python
        rust
        toml
        yaml
        json
        markdown
        markdown_inline
        cmake
        make
        diff
        vim
        vimdoc
      ]))

      nvim-treesitter-context
      rainbow-delimiters-nvim

      # ==============================
      # LSP
      # ==============================

      nvim-lspconfig

      # ==============================
      # COMPLETION
      # ==============================

      nvim-cmp
      cmp-nvim-lsp
      cmp-buffer
      cmp-path
      cmp-cmdline
      luasnip
      cmp_luasnip
      friendly-snippets

      # ==============================
      # EDITING
      # ==============================

      nvim-autopairs
      comment-nvim
      conform-nvim

      # ==============================
      # GIT
      # ==============================

      gitsigns-nvim
      diffview-nvim

      # ==============================
      # SESSIONS
      # ==============================

      persistence-nvim

      # ==============================
      # DEBUGGING
      # ==============================

      nvim-dap
      nvim-dap-ui
      nvim-dap-virtual-text

      # ==============================
      # EXTRA TOOLS
      # ==============================

      trouble-nvim
      toggleterm-nvim
      todo-comments-nvim
    ];

    extraPackages = with pkgs; [

      # Search
      ripgrep
      fd

      # Bash
      bash-language-server
      shellcheck
      shfmt

      # C / C++
      clang-tools

      # Python
      basedpyright
      ruff
      debugpyPython

      # Rust
      rust-analyzer
      rustfmt

      # Debuggers
      lldb
      gdb

      # General
      git
    ];

    initLua = ''

      --------------------------------------------------
      -- GLOBALS
      --------------------------------------------------

      vim.g.mapleader = " "
      vim.g.maplocalleader = "\\"

      vim.g.have_nerd_font = true

      --------------------------------------------------
      -- OPTIONS
      --------------------------------------------------

      local opt = vim.opt

      opt.number = true
      opt.relativenumber = true
      opt.signcolumn = "yes"
      opt.cursorline = true

      opt.termguicolors = true
      opt.mouse = "a"

      opt.expandtab = true
      opt.shiftwidth = 4
      opt.tabstop = 4
      opt.softtabstop = 4

      opt.smartindent = true
      opt.wrap = false

      opt.ignorecase = true
      opt.smartcase = true

      opt.hlsearch = true
      opt.incsearch = true

      opt.scrolloff = 8
      opt.sidescrolloff = 8

      opt.updatetime = 250
      opt.timeoutlen = 400

      opt.splitright = true
      opt.splitbelow = true

      opt.hidden = true
      opt.undofile = true

      opt.swapfile = false
      opt.backup = false
      opt.writebackup = false

      opt.clipboard = "unnamedplus"

      opt.laststatus = 3
      opt.showtabline = 2

      opt.completeopt = {
        "menu",
        "menuone",
        "noselect"
      }

      opt.sessionoptions = {
        "buffers",
        "curdir",
        "folds",
        "help",
        "tabpages",
        "winsize",
        "localoptions"
      }

      opt.viewoptions = {
        "cursor",
        "folds",
        "slash",
        "unix"
      }

      --------------------------------------------------
      -- KEYMAPS
      --------------------------------------------------

      local map = vim.keymap.set

      map("n", "<Esc>", "<cmd>nohlsearch<CR>")

      map("n", "<leader>w", "<cmd>write<CR>",
        { desc = "Save file" })

      map("n", "<leader>q", "<cmd>quit<CR>",
        { desc = "Quit" })

      map("n", "<leader>Q", "<cmd>qa<CR>",
        { desc = "Quit all" })

      map("n", "<leader>e", "<cmd>Neotree toggle<CR>",
        { desc = "File explorer" })

      -- Real Neovim tabpages (not buffers).
      map("n", "gt", "<cmd>tabnext<CR>",
        { desc = "Next tab" })
      map("n", "gT", "<cmd>tabprevious<CR>",
        { desc = "Previous tab" })
      map("n", "<leader>tn", "<cmd>tabnext<CR>",
        { desc = "Next tab" })
      map("n", "<leader>tp", "<cmd>tabprevious<CR>",
        { desc = "Previous tab" })
      map("n", "<leader>tc", "<cmd>tabclose<CR>",
        { desc = "Close tab" })
      map("n", "<leader>to", "<cmd>tabonly<CR>",
        { desc = "Close other tabs" })

      map("n", "<leader>ff", "<cmd>Telescope find_files<CR>",
        { desc = "Find files" })

      map("n", "<leader>fg", "<cmd>Telescope live_grep<CR>",
        { desc = "Live grep" })

      map("n", "<leader>fb", "<cmd>Telescope buffers<CR>",
        { desc = "Buffers" })

      map("n", "<leader>fr", "<cmd>Telescope oldfiles<CR>",
        { desc = "Recent files" })

      map("n", "<leader>fp", "<cmd>Telescope projects<CR>",
        { desc = "Projects" })

      map("n", "<leader>fh", "<cmd>Telescope help_tags<CR>",
        { desc = "Help" })

      map("n", "<leader>fd", "<cmd>Telescope diagnostics<CR>",
        { desc = "Diagnostics" })

      map("n", "<leader>fw", "<cmd>Telescope lsp_workspace_symbols<CR>",
        { desc = "Workspace symbols" })

      map("n", "<leader>ca", vim.lsp.buf.code_action,
        { desc = "Code action" })

      map("n", "<leader>rn", vim.lsp.buf.rename,
        { desc = "Rename symbol" })

      map("n", "gd", vim.lsp.buf.definition,
        { desc = "Go to definition" })

      map("n", "gD", vim.lsp.buf.declaration,
        { desc = "Go to declaration" })

      map("n", "gr", vim.lsp.buf.references,
        { desc = "References" })

      map("n", "gi", vim.lsp.buf.implementation,
        { desc = "Implementation" })

      map("n", "K", vim.lsp.buf.hover,
        { desc = "Documentation" })

      map("n", "<leader>lf", function()
        require("conform").format({
          async = true,
          lsp_format = "fallback"
        })
      end, { desc = "Format buffer" })

      map("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>",
        { desc = "Diagnostics list" })

      map("n", "<leader>xt", "<cmd>TodoTrouble<CR>",
        { desc = "TODO list" })

      map("n", "<leader>tt", "<cmd>ToggleTerm<CR>",
        { desc = "Toggle terminal" })

      map("n", "<leader>gd", "<cmd>DiffviewOpen<CR>",
        { desc = "Git diff" })

      map("n", "<leader>gD", "<cmd>DiffviewClose<CR>",
        { desc = "Close Git diff" })

      --------------------------------------------------
      -- PROJECT ROOT
      --------------------------------------------------

      local function project_root()
        return vim.fs.root(0, {
          ".git",
          "Cargo.toml",
          "pyproject.toml",
          "CMakeLists.txt",
          "Makefile",
          "flake.nix",
          "package.json"
        }) or vim.fn.getcwd()
      end

      vim.api.nvim_create_user_command("ProjectRoot", function()
        local root = project_root()
        vim.cmd.cd(vim.fn.fnameescape(root))
        print("Project root: " .. root)
      end, {})

      --------------------------------------------------
      -- PROJECT MANAGEMENT
      --------------------------------------------------

      require("project").setup({
        detection_methods = {
          "lsp",
          "pattern"
        },

        patterns = {
          ".git",
          "Cargo.toml",
          "pyproject.toml",
          "CMakeLists.txt",
          "Makefile",
          "flake.nix",
          "package.json"
        },

        silent_chdir = true,
        scope_chdir = "global"
      })

      --------------------------------------------------
      -- TELESCOPE
      --------------------------------------------------

      require("telescope").setup({
        defaults = {
          prompt_prefix = "   ",
          selection_caret = "  ",
          path_display = {
            "smart"
          },

          sorting_strategy = "ascending",

          layout_config = {
            horizontal = {
              prompt_position = "top",
              preview_width = 0.55
            }
          }
        },

        extensions = {
          fzf = {
            fuzzy = true,
            override_generic_sorter = true,
            override_file_sorter = true,
            case_mode = "smart_case"
          }
        }
      })

      pcall(require("telescope").load_extension, "fzf")
      pcall(require("telescope").load_extension, "projects")

      --------------------------------------------------
      -- NEO-TREE
      --------------------------------------------------

      require("neo-tree").setup({
        close_if_last_window = true,

        filesystem = {
          filtered_items = {
            visible = true,
            hide_dotfiles = false,
            hide_gitignored = false
          },

          follow_current_file = {
            enabled = true
          }
        },

        window = {
          position = "left",
          width = 32,

          -- Enter opens in the current tab; t opens in a new tabpage.
          mappings = {
            ["<cr>"] = "open",
            ["t"] = "open_tabnew"
          }
        }
      })

      --------------------------------------------------
      -- LUALINE
      --------------------------------------------------

      require("lualine").setup({
        options = {
          theme = "auto",
          globalstatus = true,
          component_separators = {
            left = "",
            right = ""
          },
          section_separators = {
            left = "",
            right = ""
          }
        },

        sections = {
          lualine_a = {
            "mode"
          },

          lualine_b = {
            "branch",
            "diff",
            "diagnostics"
          },

          lualine_c = {
            {
              "filename",
              path = 1
            }
          },

          lualine_x = {
            "encoding",
            "fileformat",
            "filetype"
          },

          lualine_y = {
            "progress"
          },

          lualine_z = {
            "location"
          }
        }
      })

      --------------------------------------------------
      -- BUFFERLINE
      --------------------------------------------------

      require("bufferline").setup({
        options = {
          mode = "tabs",
          diagnostics = "nvim_lsp",
          separator_style = "slant",
          show_buffer_close_icons = true,
          show_close_icon = false,
          always_show_bufferline = true
        }
      })

      --------------------------------------------------
      -- WHICH-KEY
      --------------------------------------------------

      require("which-key").setup({
        delay = 400,
        preset = "modern"
      })

      --------------------------------------------------
      -- TREESITTER
      --------------------------------------------------

      local ts_group = vim.api.nvim_create_augroup(
        "UserTreesitter",
        { clear = true }
      )

      vim.api.nvim_create_autocmd("FileType", {
        group = ts_group,

        callback = function(args)
          pcall(vim.treesitter.start, args.buf)
        end
      })

      --------------------------------------------------
      -- RAINBOW DELIMITERS
      --------------------------------------------------

      require("rainbow-delimiters.setup").setup({
        strategy = {
          [""] = "rainbow-delimiters.strategy.global"
        },

        query = {
          [""] = "rainbow-delimiters",
          lua = "rainbow-blocks"
        },

        highlight = {
          "RainbowDelimiterRed",
          "RainbowDelimiterYellow",
          "RainbowDelimiterBlue",
          "RainbowDelimiterOrange",
          "RainbowDelimiterGreen",
          "RainbowDelimiterViolet",
          "RainbowDelimiterCyan"
        }
      })

      --------------------------------------------------
      -- LSP
      --------------------------------------------------

      local capabilities =
        require("cmp_nvim_lsp").default_capabilities()

      local function lsp_config(opts)
        opts.capabilities = capabilities
        return opts
      end

      vim.lsp.config("bashls", lsp_config({
        cmd = {
          "bash-language-server",
          "start"
        },

        filetypes = {
          "sh"
        },

        root_markers = {
          ".git",
          ".bashrc",
          ".bash_profile"
        }
      }))

      vim.lsp.config("clangd", lsp_config({
        cmd = {
          "clangd",
          "--background-index",
          "--clang-tidy"
        },

        filetypes = {
          "c",
          "cpp",
          "objc",
          "objcpp"
        },

        root_markers = {
          "compile_commands.json",
          "compile_flags.txt",
          ".clangd",
          ".git"
        }
      }))

      vim.lsp.config("basedpyright", lsp_config({
        cmd = {
          "basedpyright-langserver",
          "--stdio"
        },

        filetypes = {
          "python"
        },

        root_markers = {
          "pyproject.toml",
          "setup.py",
          "setup.cfg",
          "requirements.txt",
          ".git"
        },

        settings = {
          basedpyright = {
            analysis = {
              typeCheckingMode = "standard",
              autoSearchPaths = true,
              useLibraryCodeForTypes = true,
              diagnosticMode = "workspace"
            }
          }
        }
      }))

      vim.lsp.config("rust_analyzer", lsp_config({
        cmd = {
          "rust-analyzer"
        },

        filetypes = {
          "rust"
        },

        root_markers = {
          "Cargo.toml",
          "rust-project.json"
        },

        settings = {
          ["rust-analyzer"] = {
            check = {
              command = "clippy"
            },

            cargo = {
              allFeatures = true
            },

            procMacro = {
              enable = true
            }
          }
        }
      }))

      vim.lsp.enable({
        "bashls",
        "clangd",
        "basedpyright",
        "rust_analyzer"
      })

      --------------------------------------------------
      -- LSP DIAGNOSTICS
      --------------------------------------------------

      vim.diagnostic.config({
        virtual_text = {
          spacing = 4,
          prefix = "●"
        },

        signs = true,
        underline = true,
        update_in_insert = false,
        severity_sort = true,

        float = {
          border = "rounded",
          source = "if_many"
        }
      })

      --------------------------------------------------
      -- COMPLETION
      --------------------------------------------------

      local cmp = require("cmp")
      local luasnip = require("luasnip")

      require("luasnip.loaders.from_vscode").lazy_load()

      cmp.setup({
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end
        },

        window = {
          completion = cmp.config.window.bordered(),
          documentation = cmp.config.window.bordered()
        },

        mapping = cmp.mapping.preset.insert({
          ["<C-b>"] = cmp.mapping.scroll_docs(-4),
          ["<C-f>"] = cmp.mapping.scroll_docs(4),

          ["<C-Space>"] = cmp.mapping.complete(),

          ["<C-e>"] = cmp.mapping.abort(),

          ["<CR>"] = cmp.mapping.confirm({
            select = true
          }),

          ["<Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_next_item()
            elseif luasnip.expand_or_jumpable() then
              luasnip.expand_or_jump()
            else
              fallback()
            end
          end, {
            "i",
            "s"
          }),

          ["<S-Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item()
            elseif luasnip.jumpable(-1) then
              luasnip.jump(-1)
            else
              fallback()
            end
          end, {
            "i",
            "s"
          })
        }),

        sources = cmp.config.sources({
          {
            name = "nvim_lsp"
          },

          {
            name = "luasnip"
          },

          {
            name = "path"
          }
        }, {
          {
            name = "buffer"
          }
        })
      })

      cmp.setup.cmdline("/", {
        mapping = cmp.mapping.preset.cmdline(),

        sources = {
          {
            name = "buffer"
          }
        }
      })

      cmp.setup.cmdline(":", {
        mapping = cmp.mapping.preset.cmdline(),

        sources = cmp.config.sources({
          {
            name = "path"
          }
        }, {
          {
            name = "cmdline"
          }
        })
      })

      --------------------------------------------------
      -- AUTOPAIRS
      --------------------------------------------------

      require("nvim-autopairs").setup({
        check_ts = true,
        enable_check_bracket_line = true
      })

      local cmp_autopairs =
        require("nvim-autopairs.completion.cmp")

      cmp.event:on(
        "confirm_done",
        cmp_autopairs.on_confirm_done()
      )

      --------------------------------------------------
      -- COMMENT
      --------------------------------------------------

      require("Comment").setup()

      --------------------------------------------------
      -- FORMATTER
      --------------------------------------------------

      require("conform").setup({
        formatters_by_ft = {
          bash = {
            "shfmt"
          },

          sh = {
            "shfmt"
          },

          c = {
            "clang_format"
          },

          cpp = {
            "clang_format"
          },

          python = {
            "ruff_format"
          },

          rust = {
            "rustfmt"
          },

          nix = {
            "nixfmt"
          }
        },

        format_on_save = {
          timeout_ms = 1000,
          lsp_format = "fallback"
        }
      })

      --------------------------------------------------
      -- GITSIGNS
      --------------------------------------------------

      require("gitsigns").setup({
        signs = {
          add = {
            text = "│"
          },

          change = {
            text = "│"
          },

          delete = {
            text = "_"
          },

          topdelete = {
            text = "‾"
          },

          changedelete = {
            text = "~"
          }
        }
      })

      --------------------------------------------------
      -- TODO COMMENTS
      --------------------------------------------------

      require("todo-comments").setup()

      --------------------------------------------------
      -- TOGGLETERM
      --------------------------------------------------

      require("toggleterm").setup({
        size = 15,
        open_mapping = nil,
        direction = "horizontal",
        shade_terminals = false,
        persist_size = true
      })

      --------------------------------------------------
      -- TROUBLE
      --------------------------------------------------

      require("trouble").setup({
        auto_close = false,
        auto_preview = true,
        focus = true,
        warn_no_results = false
      })


      --------------------------------------------------
      -- PERSISTENCE / PROJECT SESSIONS
      --------------------------------------------------

      local persistence = require("persistence")

      persistence.setup({
        dir = vim.fn.stdpath("state") .. "/sessions/",
        need = 1,
        branch = true
      })

      -- Save the current project's session before changing directory.
      local function save_project_session()
        local ok, err = pcall(function()
          persistence.save()
        end)

        if not ok then
          vim.notify(
            "Could not save project session: " .. tostring(err),
            vim.log.levels.WARN
          )
        end
      end

      -- Load a session belonging to the current project.
      local function load_project_session()
        local session = persistence.current()

        if not session then
          return
        end

        if vim.fn.filereadable(session) ~= 1 then
          return
        end

        if vim.g.loaded_project_session == session then
          return
        end

        local ok, err = pcall(function()
          persistence.load()
        end)

        if ok then
          vim.g.loaded_project_session = session
          vim.notify(
            "Restored project session",
            vim.log.levels.INFO
          )
        else
          vim.notify(
            "Could not restore project session: " .. tostring(err),
            vim.log.levels.ERROR
          )
        end
      end

      -- Automatically restore the project session on startup.
      vim.api.nvim_create_autocmd("VimEnter", {
        group = vim.api.nvim_create_augroup(
          "UserProjectSessions",
          { clear = true }
        ),

        callback = function()
          -- Do not overwrite files explicitly passed to Neovim.
          if vim.fn.argc() > 0 then
            return
          end

          vim.schedule(load_project_session)
        end
      })

      -- Save the previous project before changing its working directory.
      vim.api.nvim_create_autocmd("DirChangedPre", {
        group = "UserProjectSessions",

        callback = function()
          save_project_session()
        end
      })

      -- Restore the session belonging to the new project.
      vim.api.nvim_create_autocmd("DirChanged", {
        group = "UserProjectSessions",

        callback = function()
          vim.schedule(load_project_session)
        end
      })

      -- Save session manually.
      map("n", "<leader>qs", function()
        save_project_session()

        print("Project session saved")
      end, {
        desc = "Save project session"
      })

      -- Restore current project session.
      map("n", "<leader>ql", function()
        vim.g.loaded_project_session = nil
        load_project_session()
      end, {
        desc = "Restore project session"
      })

      -- Select a session from the available sessions.
      map("n", "<leader>qL", function()
        persistence.select()
      end, {
        desc = "Select project session"
      })

      -- Disable automatic session saving.
      map("n", "<leader>qd", function()
        persistence.stop()

        print("Automatic session saving disabled")
      end, {
        desc = "Disable session saving"
      })

      -- Re-enable automatic session saving.
      map("n", "<leader>qa", function()
        persistence.start()

        print("Automatic session saving enabled")
      end, {
        desc = "Enable session saving"
      })


      --------------------------------------------------
      -- PROJECT BOOKMARKS
      --------------------------------------------------

      local bookmark_dir =
        vim.fn.stdpath("state") .. "/bookmarks"

      vim.fn.mkdir(bookmark_dir, "p")

      local function bookmark_file()
        local root = project_root()

        return bookmark_dir
          .. "/"
          .. vim.fn.sha256(root)
          .. ".json"
      end

      local function read_bookmarks()
        local path = bookmark_file()

        if vim.fn.filereadable(path) == 0 then
          return {}
        end

        local content = table.concat(
          vim.fn.readfile(path),
          "\n"
        )

        local ok, result = pcall(vim.json.decode, content)

        if ok and type(result) == "table" then
          return result
        end

        return {}
      end

      local function save_bookmarks(bookmarks)
        local path = bookmark_file()

        vim.fn.writefile({
          vim.json.encode(bookmarks)
        }, path)
      end

      local function add_bookmark()
        local file = vim.api.nvim_buf_get_name(0)

        if file == "" then
          print("No file to bookmark")
          return
        end

        local bookmarks = read_bookmarks()

        local entry = {
          file = file,
          line = vim.api.nvim_win_get_cursor(0)[1]
        }

        table.insert(bookmarks, entry)
        save_bookmarks(bookmarks)

        print(
          "Bookmark added: "
          .. vim.fn.fnamemodify(file, ":t")
          .. ":"
          .. entry.line
        )
      end

      local function jump_bookmark(entry)
        if not entry then
          return
        end

        if vim.fn.filereadable(entry.file) == 0 then
          print("Bookmark file does not exist")
          return
        end

        vim.cmd("edit " .. vim.fn.fnameescape(entry.file))

        local line = math.max(
          1,
          math.min(entry.line, vim.api.nvim_buf_line_count(0))
        )

        vim.api.nvim_win_set_cursor(0, {
          line,
          0
        })
      end

      local function list_bookmarks()
        local bookmarks = read_bookmarks()

        if #bookmarks == 0 then
          print("No bookmarks in this project")
          return
        end

        vim.ui.select(bookmarks, {
          prompt = "Project bookmarks",

          format_item = function(entry)
            return string.format(
              "%s:%d",
              vim.fn.fnamemodify(entry.file, ":~:."),
              entry.line
            )
          end
        }, function(choice)
          jump_bookmark(choice)
        end)
      end

      local bookmark_index = 0

      local function cycle_bookmark(direction)
        local bookmarks = read_bookmarks()

        if #bookmarks == 0 then
          print("No bookmarks")
          return
        end

        bookmark_index =
          ((bookmark_index - 1 + direction) % #bookmarks) + 1

        jump_bookmark(bookmarks[bookmark_index])
      end

      vim.api.nvim_create_user_command(
        "BookmarkAdd",
        add_bookmark,
        {}
      )

      vim.api.nvim_create_user_command(
        "BookmarkList",
        list_bookmarks,
        {}
      )

      vim.api.nvim_create_user_command(
        "BookmarkNext",
        function()
          cycle_bookmark(1)
        end,
        {}
      )

      vim.api.nvim_create_user_command(
        "BookmarkPrev",
        function()
          cycle_bookmark(-1)
        end,
        {}
      )

      map("n", "<leader>ba", add_bookmark, {
        desc = "Add project bookmark"
      })

      map("n", "<leader>bm", list_bookmarks, {
        desc = "List project bookmarks"
      })

      map("n", "<leader>bn", function()
        cycle_bookmark(1)
      end, {
        desc = "Next bookmark"
      })

      map("n", "<leader>bp", function()
        cycle_bookmark(-1)
      end, {
        desc = "Previous bookmark"
      })

      --------------------------------------------------
      -- DAP / DEBUGGING
      --------------------------------------------------

      local dap = require("dap")
      local dapui = require("dapui")

      dapui.setup()

      require("nvim-dap-virtual-text").setup({
        enabled = true,
        enabled_commands = true,
        highlight_changed_variables = true,
        show_stop_reason = true
      })

      -- C / C++ / Rust adapter

      dap.adapters.lldb = {
        type = "executable",
        command = "${lldbDap}",
        name = "lldb"
      }

      local cpp_config = {
        name = "Launch executable",
        type = "lldb",
        request = "launch",

        program = function()
          return vim.fn.input(
            "Executable: ",
            vim.fn.getcwd() .. "/",
            "file"
          )
        end,

        cwd = vim.fn.getcwd(),
        stopOnEntry = false
      }

      dap.configurations.cpp = {
        cpp_config
      }

      dap.configurations.c = {
        cpp_config
      }

      dap.configurations.rust = {
        cpp_config
      }

      -- Python adapter

      dap.adapters.python = {
        type = "executable",
        command = "${debugpyPython}/bin/python",
        args = {
          "-m",
          "debugpy.adapter"
        }
      }

      dap.configurations.python = {
        {
          name = "Launch current file",
          type = "python",
          request = "launch",

          program = function()
            return vim.fn.expand("%:p")
          end,

          pythonPath = function()
            local cwd = vim.fn.getcwd()

            if vim.fn.executable(
              cwd .. "/.venv/bin/python"
            ) == 1 then
              return cwd .. "/.venv/bin/python"
            end

            if vim.fn.executable(
              cwd .. "/venv/bin/python"
            ) == 1 then
              return cwd .. "/venv/bin/python"
            end

            return "${debugpyPython}/bin/python"
          end,

          justMyCode = false
        }
      }

      -- Automatically open and close DAP UI

      dap.listeners.after.event_initialized["dapui_config"] =
        function()
          dapui.open()
        end

      dap.listeners.before.event_terminated["dapui_config"] =
        function()
          dapui.close()
        end

      dap.listeners.before.event_exited["dapui_config"] =
        function()
          dapui.close()
        end

      -- Debug keymaps

      map("n", "<F5>", dap.continue, {
        desc = "Debug: Continue"
      })

      map("n", "<F9>", dap.toggle_breakpoint, {
        desc = "Debug: Toggle breakpoint"
      })

      map("n", "<F10>", dap.step_over, {
        desc = "Debug: Step over"
      })

      map("n", "<F11>", dap.step_into, {
        desc = "Debug: Step into"
      })

      map("n", "<F12>", dap.step_out, {
        desc = "Debug: Step out"
      })

      map("n", "<leader>db", dap.toggle_breakpoint, {
        desc = "Debug: Breakpoint"
      })

      map("n", "<leader>dc", dap.continue, {
        desc = "Debug: Continue"
      })

      map("n", "<leader>du", dapui.toggle, {
        desc = "Debug: Toggle UI"
      })

      map("n", "<leader>dr", dap.repl.open, {
        desc = "Debug: REPL"
      })

      map("n", "<leader>dt", dap.terminate, {
        desc = "Debug: Terminate"
      })

      --------------------------------------------------
      -- DASHBOARD
      --------------------------------------------------

      local alpha = require("alpha")
      local dashboard = require("alpha.themes.dashboard")

      dashboard.section.header.val = {
        " ",
        "  ███╗   ██╗██╗   ██╗██╗███╗   ███╗",
        "  ████╗  ██║██║   ██║██║████╗ ████║",
        "  ██╔██╗ ██║██║   ██║██║██╔████╔██║",
        "  ██║╚██╗██║╚██╗ ██╔╝██║██║╚██╔╝██║",
        "  ██║ ╚████║ ╚████╔╝ ██║██║ ╚═╝ ██║",
        "  ╚═╝  ╚═══╝  ╚═══╝  ╚═╝╚═╝     ╚═╝",
        " ",
        "          ONE EDITOR TO RULE THEM ALL",
        " "
      }

      dashboard.section.buttons.val = {
        dashboard.button(
          "n",
          "  New file",
          "<cmd>ene | startinsert<CR>"
        ),

        dashboard.button(
          "f",
          "  Find file",
          "<cmd>Telescope find_files<CR>"
        ),

        dashboard.button(
          "p",
          "  Open project",
          "<cmd>Telescope projects<CR>"
        ),

        dashboard.button(
          "r",
          "  Recent files",
          "<cmd>Telescope oldfiles<CR>"
        ),

        dashboard.button(
          "g",
          "  Search in project",
          "<cmd>Telescope live_grep<CR>"
        ),

        dashboard.button(
          "s",
          "  Restore project session",
          "<cmd>lua require('persistence').load()<CR>"
        ),

        dashboard.button(
          "q",
          "  Quit",
          "<cmd>qa<CR>"
        )
      }

      dashboard.section.footer.val = function()
        return {
          "",
          "Have a productive day."
        }
      end

      dashboard.config.opts.noautocmd = true

      alpha.setup(dashboard.config)


      --------------------------------------------------
      -- WINDOW NAVIGATION
      --------------------------------------------------

      map("n", "<C-h>", "<C-w>h")
      map("n", "<C-j>", "<C-w>j")
      map("n", "<C-k>", "<C-w>k")
      map("n", "<C-l>", "<C-w>l")

      map("n", "<leader>sv", "<cmd>vsplit<CR>", {
        desc = "Vertical split"
      })

      map("n", "<leader>sh", "<cmd>split<CR>", {
        desc = "Horizontal split"
      })

      --------------------------------------------------
      -- FINAL AUTOCMDS
      --------------------------------------------------

      local general_group = vim.api.nvim_create_augroup(
        "UserGeneral",
        { clear = true }
      )

      -- Return to the last edit position for files.

      vim.api.nvim_create_autocmd("BufReadPost", {
        group = general_group,

        callback = function(args)
          local mark = vim.api.nvim_buf_get_mark(
            args.buf,
            '"'
          )

          local line_count = vim.api.nvim_buf_line_count(
            args.buf
          )

          if mark[1] > 0 and mark[1] <= line_count then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
          end
        end
      })

      -- Remove trailing whitespace on save.

      vim.api.nvim_create_autocmd("BufWritePre", {
        group = general_group,

        pattern = "*",

        callback = function()
          local view = vim.fn.winsaveview()

          vim.cmd([[%s/\s\+$//e]])

          vim.fn.winrestview(view)
        end
      })

    '';
  };
}