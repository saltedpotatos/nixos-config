# nvim.nix — nixvim home-manager module
# Translated from LazyVim starter + custom plugins.
# Test standalone with: nix run .
{ pkgs, ... }:
{
  programs.nixvim = {
    enable = true;

    # Tools used by formatters (conform) and other plugins
    extraPackages = with pkgs; [
      stylua
      prettierd
      nodePackages.prettier
      ripgrep # for telescope live_grep
    ];

    globals = {
      mapleader = " ";
      maplocalleader = "\\";
    };

    # ── Vim options (mirrors LazyVim defaults) ──────────────────────────
    opts = {
      autowrite = true;
      clipboard = "unnamedplus";
      completeopt = "menu,menuone,noselect";
      conceallevel = 2;
      confirm = true;
      expandtab = true;
      formatoptions = "jcroqlnt";
      grepformat = "%f:%l:%c:%m";
      grepprg = "rg --vimgrep";
      ignorecase = true;
      inccommand = "nosplit";
      laststatus = 3;
      list = true;
      number = true;
      relativenumber = true;
      pumblend = 10;
      pumheight = 10;
      scrolloff = 4;
      sessionoptions = "buffers,curdir,tabpages,winsize,help,globals,skiprtp,folds";
      shiftround = true;
      shiftwidth = 2;
      showmode = false;
      sidescrolloff = 8;
      signcolumn = "yes";
      smartcase = true;
      smartindent = true;
      spelllang = "en";
      splitbelow = true;
      splitkeep = "screen";
      splitright = true;
      tabstop = 2;
      termguicolors = true;
      timeoutlen = 300;
      undofile = true;
      undolevels = 10000;
      updatetime = 200;
      virtualedit = "block";
      wildmode = "longest:full,full";
      wrap = false;
    };

    # ── Colorscheme (LazyVim default) ─────────────────────────────────
    colorschemes.tokyonight = {
      enable = true;
      settings.style = "moon";
    };

    plugins = {

      # ── UI ────────────────────────────────────────────────────────────
      lualine.enable = true;
      bufferline.enable = true;

      noice = {
        enable = true;
        settings = {
          lsp.override = {
            "vim.lsp.util.convert_input_to_markdown_lines" = true;
            "vim.lsp.util.stylize_markdown" = true;
            "cmp.entry.get_documentation" = true;
          };
          presets = {
            bottom_search = true;
            command_palette = true;
            long_message_to_split = true;
          };
        };
      };

      notify = {
        enable = true;
        settings.timeout = 3000;
      };

      # ui.treesitter-context extra
      treesitter-context = {
        enable = true;
        settings.max_lines = 3;
      };

      # ── Editor ────────────────────────────────────────────────────────
      telescope = {
        enable = true;
        extensions.fzf-native.enable = true;
        settings.defaults = {
          layout_strategy = "horizontal";
          layout_config.prompt_position = "top";
          sorting_strategy = "ascending";
          winblend = 0;
        };
      };

      which-key.enable = true;
      gitsigns.enable = true;
      flash.enable = true;
      todo-comments.enable = true;

      trouble.enable = true;

      # Session management
      persistence.enable = true;

      # editor.harpoon2 extra
      harpoon = {
        enable = true;
        enableTelescope = true;
        settings.settings = {
          save_on_toggle = true;
          sync_on_ui_close = true;
        };
      };

      # ── Treesitter ────────────────────────────────────────────────────
      treesitter = {
        enable = true;
        settings = {
          highlight.enable = true;
          indent.enable = true;
          # Covers all lazyvim.json lang extras + LazyVim defaults
          ensure_installed = [
            "bash" "c" "dart" "diff" "dockerfile"
            "html" "javascript" "jsdoc"
            "json" "json5" "jsonc"
            "lua" "luadoc" "luap"
            "markdown" "markdown_inline"
            "python" "query" "regex"
            "rust" "scss" "toml"
            "tsx" "typescript"
            "vim" "vimdoc" "xml" "yaml"
          ];
        };
      };

      # ── LSP ───────────────────────────────────────────────────────────
      lsp = {
        enable = true;
        servers = {
          # lang.typescript extra
          ts_ls.enable = true;

          # lang.docker extra
          dockerls.enable = true;
          docker_compose_language_service.enable = true;

          # lang.json extra (schema provided by schemastore plugin below)
          jsonls = {
            enable = true;
            settings.json = {
              schemas.__raw = "require('schemastore').json.schemas()";
              validate.enable = true;
            };
          };

          # lang.markdown extra
          marksman.enable = true;

          # lang.tailwind extra
          tailwindcss.enable = true;

          # lang.toml extra
          taplo.enable = true;

          # lang.yaml extra
          yamlls = {
            enable = true;
            settings.yaml = {
              schemaStore.enable = false;
              schemaStore.url = "";
              schemas.__raw = "require('schemastore').yaml.schemas()";
            };
          };

          # NOTE: rust_analyzer is intentionally omitted — rustaceanvim handles it.
          # NOTE: dartls is intentionally omitted — flutter-tools handles it.
        };
      };

      # Schemastore for jsonls + yamlls (lang.json / lang.yaml extras)
      schemastore = {
        enable = true;
        json.enable = true;
        yaml.enable = true;
      };

      # lang.rust extra — rustaceanvim replaces lspconfig rust_analyzer
      rustaceanvim.enable = true;

      # lang.dart extra — flutter-tools replaces lspconfig dartls
      # Mirrors your lua/plugins/flutter-tools.lua
      flutter-tools = {
        enable = true;
        settings = {
          # Exclude pub-cache and puro from dart analysis
          # (mirrors `settings.analysisExcludedFolders` in your flutter-tools.lua)
          settings.analysisExcludedFolders.__raw = ''
            {
              vim.fn.expand("$HOME/.pub-cache"),
              vim.fn.expand("$HOME/.puro"),
            }
          '';
        };
      };

      # ── Completion (coding.nvim-cmp extra) ────────────────────────────
      cmp = {
        enable = true;
        autoEnableSources = true;
        settings = {
          snippet.expand.__raw = ''
            function(args)
              require("luasnip").lsp_expand(args.body)
            end
          '';
          sources = [
            { name = "nvim_lsp"; priority = 1000; }
            { name = "luasnip"; priority = 750; }
            { name = "buffer"; priority = 500; }
            { name = "path"; priority = 250; }
          ];
          # Tab/S-Tab supertab behaviour from lazyvim.json coding.nvim-cmp extra
          mapping = {
            "<C-b>".__raw = "cmp.mapping.scroll_docs(-4)";
            "<C-f>".__raw = "cmp.mapping.scroll_docs(4)";
            "<C-Space>".__raw = "cmp.mapping.complete()";
            "<C-e>".__raw = "cmp.mapping.abort()";
            "<CR>".__raw = "cmp.mapping.confirm({ select = true })";
            "<Tab>".__raw = ''
              cmp.mapping(function(fallback)
                local has_words_before = function()
                  local line, col = unpack(vim.api.nvim_win_get_cursor(0))
                  return col ~= 0
                    and vim.api.nvim_buf_get_lines(0, line - 1, line, true)[1]:sub(col, col):match("%s") == nil
                end
                if cmp.visible() then
                  cmp.select_next_item()
                elseif vim.snippet.active({ direction = 1 }) then
                  vim.schedule(function() vim.snippet.jump(1) end)
                elseif has_words_before() then
                  cmp.complete()
                else
                  fallback()
                end
              end, { "i", "s" })
            '';
            "<S-Tab>".__raw = ''
              cmp.mapping(function(fallback)
                if cmp.visible() then
                  cmp.select_prev_item()
                elseif vim.snippet.active({ direction = -1 }) then
                  vim.schedule(function() vim.snippet.jump(-1) end)
                else
                  fallback()
                end
              end, { "i", "s" })
            '';
          };
        };
      };

      luasnip = {
        enable = true;
        settings = {
          history = true;
          delete_check_events = "TextChanged";
        };
        # Load snippets from friendly-snippets
        fromVscode = [ { } ];
      };

      friendly-snippets.enable = true;

      # ── Formatting ────────────────────────────────────────────────────
      conform-nvim = {
        enable = true;
        settings = {
          format_on_save = {
            timeout_ms = 500;
            lsp_fallback = true;
          };
          formatters_by_ft = {
            lua = [ "stylua" ];
            javascript = [ "prettierd" "prettier" ];
            typescript = [ "prettierd" "prettier" ];
            javascriptreact = [ "prettierd" "prettier" ];
            typescriptreact = [ "prettierd" "prettier" ];
            json = [ "prettierd" ];
            markdown = [ "prettierd" ];
            yaml = [ "prettierd" ];
            rust = [ "rustfmt" ];
          };
        };
      };

      # ── Mini plugins ──────────────────────────────────────────────────
      # neo-tree is intentionally absent — mirrors your disabled.lua.
      mini = {
        enable = true;
        mockDevIcons = true;
        modules = {
          # coding.mini-surround extra
          surround = { };

          # editor.mini-files extra — config from your extend-mini-files.lua
          files = {
            windows = {
              width_nofocus = 20;
              width_focus = 50;
              width_preview = 100;
            };
            options.use_as_default_explorer = true;
          };

          # util.mini-hipatterns extra
          hipatterns = { };

          # LazyVim defaults
          ai = { };
          pairs = { };
          icons = { };
          bufremove = { };
          indentscope = {
            symbol = "│";
            options.try_as_border = true;
          };
        };
      };

      # ── DAP (dap.core extra) ──────────────────────────────────────────
      dap.enable = true;
      dap-ui.enable = true;
      dap-virtual-text.enable = true;

      # ── Testing (test.core extra) ─────────────────────────────────────
      neotest = {
        enable = true;
        # Add language adapters here as needed, e.g.:
        #   adapters.vitest.enable = true;
        #   adapters.rust.enable = true;
      };
    };

    # ── Keymaps ────────────────────────────────────────────────
    keymaps = [
    # ── Window navigation ────────────────────────────────────────────
    { mode = "n"; key = "<C-h>"; action = "<C-w>h"; options.desc = "Go to left window"; }
    { mode = "n"; key = "<C-j>"; action = "<C-w>j"; options.desc = "Go to lower window"; }
    { mode = "n"; key = "<C-k>"; action = "<C-w>k"; options.desc = "Go to upper window"; }
    { mode = "n"; key = "<C-l>"; action = "<C-w>l"; options.desc = "Go to right window"; }
    
    # ── Window resize ────────────────────────────────────────────────
    { mode = "n"; key = "<C-Up>";    action = "<cmd>resize +2<cr>";          options.desc = "Increase window height"; }
    { mode = "n"; key = "<C-Down>";  action = "<cmd>resize -2<cr>";          options.desc = "Decrease window height"; }
    { mode = "n"; key = "<C-Left>";  action = "<cmd>vertical resize -2<cr>"; options.desc = "Decrease window width"; }
    { mode = "n"; key = "<C-Right>"; action = "<cmd>vertical resize +2<cr>"; options.desc = "Increase window width"; }
    
    # ── Window management ────────────────────────────────────────────
    { mode = "n"; key = "<leader>ww"; action = "<C-w>p";        options.desc = "Other window"; }
    { mode = "n"; key = "<leader>wd"; action = "<C-w>c";        options.desc = "Delete window"; }
    { mode = "n"; key = "<leader>-";  action = "<C-w>s";        options.desc = "Split window below"; }
    { mode = "n"; key = "<leader>|";  action = "<C-w>v";        options.desc = "Split window right"; }
    
    # ── Buffer navigation ────────────────────────────────────────────
    { mode = "n"; key = "<S-h>"; action = "<cmd>bprevious<cr>"; options.desc = "Prev buffer"; }
    { mode = "n"; key = "<S-l>"; action = "<cmd>bnext<cr>";     options.desc = "Next buffer"; }
    { mode = "n"; key = "[b";    action = "<cmd>bprevious<cr>"; options.desc = "Prev buffer"; }
    { mode = "n"; key = "]b";    action = "<cmd>bnext<cr>";     options.desc = "Next buffer"; }
    
    # ── Buffer management ────────────────────────────────────────────
    {
      mode = "n";
      key = "<leader>bd";
      action.__raw = "function() require('mini.bufremove').delete(0, false) end";
      options.desc = "Delete buffer";
    }
    {
      mode = "n";
      key = "<leader>bD";
      action.__raw = "function() require('mini.bufremove').delete(0, true) end";
      options.desc = "Delete buffer (force)";
    }
    
    # ── Move lines ───────────────────────────────────────────────────
    { mode = "n"; key = "<A-j>"; action = "<cmd>m .+1<cr>==";       options.desc = "Move line down"; }
    { mode = "n"; key = "<A-k>"; action = "<cmd>m .-2<cr>==";       options.desc = "Move line up"; }
    { mode = "i"; key = "<A-j>"; action = "<esc><cmd>m .+1<cr>==gi"; options.desc = "Move line down"; }
    { mode = "i"; key = "<A-k>"; action = "<esc><cmd>m .-2<cr>==gi"; options.desc = "Move line up"; }
    { mode = "v"; key = "<A-j>"; action = ":m '>+1<cr>gv=gv";       options.desc = "Move line down"; }
    { mode = "v"; key = "<A-k>"; action = ":m '<-2<cr>gv=gv";       options.desc = "Move line up"; }
    
    # ── Misc (LazyVim defaults) ───────────────────────────────────────
    { mode = "n"; key = "<leader>qq"; action = "<cmd>qa<cr>";        options.desc = "Quit all"; }
    { mode = "n"; key = "<esc>";      action = "<cmd>noh<cr><esc>";  options.desc = "Clear search highlight"; }
    # Better indenting — stay in visual mode after indent
    { mode = "v"; key = "<"; action = "<gv"; options.desc = "Indent left"; }
    { mode = "v"; key = ">"; action = ">gv"; options.desc = "Indent right"; }
      {
        mode = "n";
        key = "<leader>e";
        action.__raw = ''
          function()
            require("mini.files").open(vim.api.nvim_buf_get_name(0), true)
          end
        '';
        options = {
          desc = "Open mini.files (directory of current file)";
          silent = true;
        };
      }
      {
        mode = "n";
        key = "<leader>E";
        action.__raw = ''
          function()
            require("mini.files").open(vim.loop.cwd(), true)
          end
        '';
        options = {
          desc = "Open mini.files (cwd)";
          silent = true;
        };
      }
      {
        mode = "n";
        key = "<leader>fm";
        action.__raw = ''
          function()
            -- LazyVim.root() equivalent: find project root via common markers
            local root = vim.fs.root(0, { ".git", "package.json", "Cargo.toml", "pubspec.yaml" })
            require("mini.files").open(root or vim.loop.cwd(), true)
          end
        '';
        options = {
          desc = "Open mini.files (root)";
          silent = true;
        };
      }
    ];
  };
}

