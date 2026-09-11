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
      prettier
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

    # ── Diagnostics ─────────────────────────────────────────────────────
    diagnostic.settings = {
      underline = true;
      virtual_text = {
        spacing = 4;
        prefix = "●";
      };
      signs = true;
      update_in_insert = false;
      severity_sort = true;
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
        # Parsers managed by Nix — avoids runtime installs into the read-only store
        grammarPackages = with pkgs.vimPlugins.nvim-treesitter.builtGrammars; [
          bash c dart diff dockerfile
          html javascript jsdoc
          json json5
          lua luadoc luap
          markdown markdown-inline
          python query regex
          rust scss toml
          tsx typescript
          vim vimdoc xml yaml
        ];
        settings = {
          highlight.enable = true;
          indent.enable = true;
        };
      };

      # ── LSP ───────────────────────────────────────────────────────────
      lsp = {
        enable = true;

        keymaps = {
          silent = true;
          # Actions map to vim.lsp.buf.<action>
          lspBuf = {
            "gd"  = { action = "definition";      desc = "Goto Definition"; };
            "gr"  = { action = "references";      desc = "References"; };
            "gI"  = { action = "implementation";  desc = "Goto Implementation"; };
            "gy"  = { action = "type_definition"; desc = "Goto T[y]pe Definition"; };
            "gD"  = { action = "declaration";     desc = "Goto Declaration"; };
            "K"   = { action = "hover";           desc = "Hover"; };
            "gK"  = { action = "signature_help";  desc = "Signature Help"; };
            "gai" = { action = "incoming_calls";  desc = "C[a]lls Incoming"; };
            "gao" = { action = "outgoing_calls";  desc = "C[a]lls Outgoing"; };
          };
          diagnostic = {
          };
        };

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
            "<C-n>".__raw = "cmp.mapping.select_next_item()";
            "<C-p>".__raw = "cmp.mapping.select_prev_item()";
            "<Down>".__raw = "cmp.mapping.select_next_item()";
            "<Up>".__raw = "cmp.mapping.select_prev_item()";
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

      # ── Snacks (picker, scratch, zen, terminal, git browse) ──────────
      snacks = {
        enable = true;
        settings = {
          picker.enabled = true;
          scratch.enabled = true;
          zen.enabled = true;
          terminal.enabled = true;
          gitbrowse.enabled = true;
          git.enabled = true;
          bigfile.enabled = true;
          quickfile.enabled = true;
          words.enabled = true;
          # notifier disabled — using nvim-notify + noice instead
          notifier.enabled = false;
          dashboard.enabled = false;
        };
      };

      # ── grug-far (search and replace) ────────────────────────────────
      "grug-far".enable = true;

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
      # ── j / k: handle wrapped lines ─────────────────────────────────
      { mode = ["n" "x"]; key = "j";      action.__raw = "function() return vim.v.count == 0 and 'gj' or 'j' end"; options = { desc = "Down";  expr = true; silent = true; }; }
      { mode = ["n" "x"]; key = "<Down>"; action.__raw = "function() return vim.v.count == 0 and 'gj' or 'j' end"; options = { desc = "Down";  expr = true; silent = true; }; }
      { mode = ["n" "x"]; key = "k";      action.__raw = "function() return vim.v.count == 0 and 'gk' or 'k' end"; options = { desc = "Up";    expr = true; silent = true; }; }
      { mode = ["n" "x"]; key = "<Up>";   action.__raw = "function() return vim.v.count == 0 and 'gk' or 'k' end"; options = { desc = "Up";    expr = true; silent = true; }; }

      # ── Centred n / N ────────────────────────────────────────────────
      { mode = ["n" "x" "o"]; key = "n"; action.__raw = "function() return (vim.v.searchforward == 1 and 'n' or 'N') .. 'zv' end"; options = { desc = "Next Search Result"; expr = true; silent = true; }; }
      { mode = ["n" "x" "o"]; key = "N"; action.__raw = "function() return (vim.v.searchforward == 1 and 'N' or 'n') .. 'zv' end"; options = { desc = "Prev Search Result"; expr = true; silent = true; }; }

      # ── Save file ────────────────────────────────────────────────────
      { mode = ["i" "x" "n" "s"]; key = "<C-s>";      action = "<cmd>w<cr><esc>"; options.desc = "Save File"; }
      { mode = "n";               key = "<leader>w"; action = "<cmd>w<cr>";      options.desc = "Save File"; }

      # ── Redraw / clear hlsearch / diff update ───────────────────────
      { mode = "n"; key = "<leader>ur"; action = "<cmd>nohlsearch<bar>diffupdate<bar>normal! <C-l><cr>"; options.desc = "Redraw / Clear hlsearch / Diff Update"; }

      # ── Keywordprg ───────────────────────────────────────────────────
      { mode = "n"; key = "<leader>K"; action = "<cmd>norm! K<cr>"; options.desc = "Keywordprg"; }

      # ── Add comment below / above ────────────────────────────────────
      { mode = "n"; key = "gco"; action = "o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>"; options.desc = "Add Comment Below"; }
      { mode = "n"; key = "gcO"; action = "O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>"; options.desc = "Add Comment Above"; }

      # ── New file ─────────────────────────────────────────────────────
      { mode = "n"; key = "<leader>fn"; action = "<cmd>enew<cr>"; options.desc = "New File"; }

      # ── Location list / Quickfix ─────────────────────────────────────
      { mode = "n"; key = "<leader>xl"; action = "<cmd>lopen<cr>"; options.desc = "Location List"; }
      { mode = "n"; key = "<leader>xq"; action = "<cmd>copen<cr>"; options.desc = "Quickfix List"; }
      # [q / ]q — trouble-aware versions defined below in the Trouble section

      # ── Switch to other buffer ───────────────────────────────────────
      { mode = "n"; key = "<leader>bb"; action = "<cmd>e #<cr>"; options.desc = "Switch to Other Buffer"; }
      { mode = "n"; key = "<leader>`";  action = "<cmd>e #<cr>"; options.desc = "Switch to Other Buffer"; }

      # ── Delete other / delete+window buffers ─────────────────────────
      { mode = "n"; key = "<leader>bo"; action = "<cmd>BufferLineCloseOthers<cr>"; options.desc = "Delete Other Buffers"; }
      { mode = "n"; key = "<leader>bD";
        action.__raw = ''
          function()
            require("mini.bufremove").delete(0, false)
            vim.cmd.close()
          end
        '';
        options.desc = "Delete Buffer and Window"; }

      # ── Tab management ───────────────────────────────────────────────
      { mode = "n"; key = "<leader><tab>l";     action = "<cmd>tablast<cr>";     options.desc = "Last Tab"; }
      { mode = "n"; key = "<leader><tab>o";     action = "<cmd>tabonly<cr>";     options.desc = "Close Other Tabs"; }
      { mode = "n"; key = "<leader><tab>f";     action = "<cmd>tabfirst<cr>";    options.desc = "First Tab"; }
      { mode = "n"; key = "<leader><tab><tab>"; action = "<cmd>tabnew<cr>";      options.desc = "New Tab"; }
      { mode = "n"; key = "<leader><tab>]";     action = "<cmd>tabnext<cr>";     options.desc = "Next Tab"; }
      { mode = "n"; key = "<leader><tab>d";     action = "<cmd>tabclose<cr>";    options.desc = "Close Tab"; }
      { mode = "n"; key = "<leader><tab>[";     action = "<cmd>tabprevious<cr>"; options.desc = "Previous Tab"; }

      # ── LSP extras (not in lsp.keymaps structured block) ────────────
      { mode = "i"; key = "<C-k>"; action.__raw = "vim.lsp.buf.signature_help"; options.desc = "Signature Help"; }
      { mode = "n"; key = "<leader>cl"; action = "<cmd>LspInfo<cr>"; options.desc = "Lsp Info"; }
      { mode = ["n" "x"]; key = "<leader>ca"; action.__raw = "vim.lsp.buf.code_action"; options.desc = "Code Action"; }
      { mode = ["n" "x"]; key = "<leader>cc"; action.__raw = "vim.lsp.codelens.run";    options.desc = "Run Codelens"; }
      { mode = "n"; key = "<leader>cC";
        action.__raw = "function() vim.lsp.codelens.refresh() end";
        options.desc = "Refresh & Display Codelens"; }
      { mode = "n"; key = "<leader>cr"; action.__raw = "vim.lsp.buf.rename"; options.desc = "Rename"; }
      { mode = ["n" "x"]; key = "<leader>cA";
        action.__raw = "function() vim.lsp.buf.code_action({ context = { only = { 'source' }, diagnostics = {} } }) end";
        options.desc = "Source Action"; }
      { mode = "n"; key = "<leader>cR";
        action.__raw = ''
          function()
            local old = vim.api.nvim_buf_get_name(0)
            local new = vim.fn.input("Rename file: ", old, "file")
            if new ~= "" and new ~= old then
              vim.lsp.util.rename(old, new, {})
            end
          end
        '';
        options.desc = "Rename File"; }

      # ── Diagnostics extras ───────────────────────────────────────────
      { mode = "n"; key = "<leader>cd";
        action.__raw = "function() vim.diagnostic.open_float() end";
        options.desc = "Line Diagnostics"; }
      { mode = "n"; key = "]d";
        action.__raw = "function() vim.diagnostic.jump({ count = 1, float = true }) end";
        options.desc = "Next Diagnostic"; }
      { mode = "n"; key = "[d";
        action.__raw = "function() vim.diagnostic.jump({ count = -1, float = true }) end";
        options.desc = "Prev Diagnostic"; }
      { mode = "n"; key = "]e";
        action.__raw = "function() vim.diagnostic.jump({ count = 1, float = true, severity = vim.diagnostic.severity.ERROR }) end";
        options.desc = "Next Error"; }
      { mode = "n"; key = "[e";
        action.__raw = "function() vim.diagnostic.jump({ count = -1, float = true, severity = vim.diagnostic.severity.ERROR }) end";
        options.desc = "Prev Error"; }
      { mode = "n"; key = "]w";
        action.__raw = "function() vim.diagnostic.jump({ count = 1, float = true, severity = vim.diagnostic.severity.WARN }) end";
        options.desc = "Next Warning"; }
      { mode = "n"; key = "[w";
        action.__raw = "function() vim.diagnostic.jump({ count = -1, float = true, severity = vim.diagnostic.severity.WARN }) end";
        options.desc = "Prev Warning"; }

      # ── UI toggles ───────────────────────────────────────────────────
      { mode = "n"; key = "<leader>uf";
        action.__raw = "function() vim.g.autoformat = not vim.g.autoformat end";
        options.desc = "Toggle Auto Format (Global)"; }
      { mode = "n"; key = "<leader>uF";
        action.__raw = "function() vim.b.autoformat = not vim.b.autoformat end";
        options.desc = "Toggle Auto Format (Buffer)"; }
      { mode = "n"; key = "<leader>us";
        action.__raw = "function() vim.opt.spell = not vim.opt.spell:get() end";
        options.desc = "Toggle Spelling"; }
      { mode = "n"; key = "<leader>uw";
        action.__raw = "function() vim.opt.wrap = not vim.opt.wrap:get() end";
        options.desc = "Toggle Wrap"; }
      { mode = "n"; key = "<leader>uL";
        action.__raw = "function() vim.opt.relativenumber = not vim.opt.relativenumber:get() end";
        options.desc = "Toggle Relative Number"; }
      { mode = "n"; key = "<leader>ud";
        action.__raw = "function() vim.diagnostic.enable(not vim.diagnostic.is_enabled()) end";
        options.desc = "Toggle Diagnostics"; }
      { mode = "n"; key = "<leader>ul";
        action.__raw = "function() vim.opt.number = not vim.opt.number:get() end";
        options.desc = "Toggle Line Numbers"; }
      { mode = "n"; key = "<leader>uc";
        action.__raw = "function() vim.opt.conceallevel = vim.opt.conceallevel:get() == 0 and 2 or 0 end";
        options.desc = "Toggle Conceal Level"; }
      { mode = "n"; key = "<leader>uT";
        action.__raw = ''
          function()
            if vim.b.ts_highlight then vim.treesitter.stop() else vim.treesitter.start() end
          end
        '';
        options.desc = "Toggle Treesitter Highlight"; }
      { mode = "n"; key = "<leader>ub";
        action.__raw = "function() vim.opt.background = vim.opt.background:get() == 'dark' and 'light' or 'dark' end";
        options.desc = "Toggle Dark Background"; }
      { mode = "n"; key = "<leader>ui"; action = "<cmd>Inspect<cr>";     options.desc = "Inspect Pos"; }
      { mode = "n"; key = "<leader>uI"; action = "<cmd>InspectTree<cr>"; options.desc = "Inspect Tree"; }
      { mode = "n"; key = "<leader>uz";
        action.__raw = "function() Snacks.zen() end";
        options.desc = "Toggle Zen Mode"; }
      { mode = "n"; key = "<leader>uZ";
        action.__raw = "function() Snacks.zen.zoom() end";
        options.desc = "Toggle Zoom Mode"; }
      { mode = "n"; key = "<leader>wm";
        action.__raw = "function() Snacks.zen.zoom() end";
        options.desc = "Toggle Zoom Mode"; }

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

      # ── Trouble ──────────────────────────────────────────────────────
      { mode = "n"; key = "<leader>xx"; action = "<cmd>Trouble diagnostics toggle<cr>";               options.desc = "Diagnostics (Trouble)"; }
      { mode = "n"; key = "<leader>xX"; action = "<cmd>Trouble diagnostics toggle filter.buf=0<cr>"; options.desc = "Buffer Diagnostics (Trouble)"; }
      { mode = "n"; key = "<leader>cs"; action = "<cmd>Trouble symbols toggle<cr>";                  options.desc = "Symbols (Trouble)"; }
      { mode = "n"; key = "<leader>cS"; action = "<cmd>Trouble lsp toggle<cr>";                      options.desc = "LSP references/definitions/... (Trouble)"; }
      { mode = "n"; key = "<leader>xL"; action = "<cmd>Trouble loclist toggle<cr>";                  options.desc = "Location List (Trouble)"; }
      { mode = "n"; key = "<leader>xQ"; action = "<cmd>Trouble qflist toggle<cr>";                   options.desc = "Quickfix List (Trouble)"; }
      # Trouble-aware [q / ]q
      { mode = "n"; key = "[q";
        action.__raw = ''
          function()
            if require("trouble").is_open() then
              require("trouble").prev({ skip_groups = true, jump = true })
            else
              local ok, err = pcall(vim.cmd.cprev)
              if not ok then vim.notify(err, vim.log.levels.ERROR) end
            end
          end
        '';
        options.desc = "Previous Trouble/Quickfix Item"; }
      { mode = "n"; key = "]q";
        action.__raw = ''
          function()
            if require("trouble").is_open() then
              require("trouble").next({ skip_groups = true, jump = true })
            else
              local ok, err = pcall(vim.cmd.cnext)
              if not ok then vim.notify(err, vim.log.levels.ERROR) end
            end
          end
        '';
        options.desc = "Next Trouble/Quickfix Item"; }

      # ── Todo comments ────────────────────────────────────────────────
      { mode = "n"; key = "[t";
        action.__raw = "function() require('todo-comments').jump_prev() end";
        options.desc = "Previous Todo Comment"; }
      { mode = "n"; key = "]t";
        action.__raw = "function() require('todo-comments').jump_next() end";
        options.desc = "Next Todo Comment"; }
      { mode = "n"; key = "<leader>st"; action = "<cmd>TodoTelescope<cr>";                            options.desc = "Todo"; }
      { mode = "n"; key = "<leader>sT"; action = "<cmd>TodoTelescope keywords=TODO,FIX,FIXME<cr>";    options.desc = "Todo/Fix/Fixme"; }
      { mode = "n"; key = "<leader>xt"; action = "<cmd>Trouble todo toggle<cr>";                      options.desc = "Todo (Trouble)"; }
      { mode = "n"; key = "<leader>xT";
        action = "<cmd>Trouble todo toggle filter = {tag = {TODO,FIX,FIXME}}<cr>";
        options.desc = "Todo/Fix/Fixme (Trouble)"; }

      # ── Persistence (session management) ─────────────────────────────
      { mode = "n"; key = "<leader>qs";
        action.__raw = "function() require('persistence').load() end";
        options.desc = "Restore Session"; }
      { mode = "n"; key = "<leader>ql";
        action.__raw = "function() require('persistence').load({ last = true }) end";
        options.desc = "Restore Last Session"; }
      { mode = "n"; key = "<leader>qd";
        action.__raw = "function() require('persistence').stop() end";
        options.desc = "Don't Save Current Session"; }
      { mode = "n"; key = "<leader>qS";
        action.__raw = "function() require('persistence').select() end";
        options.desc = "Select Session"; }

      # ── Bufferline extras ────────────────────────────────────────────
      { mode = "n"; key = "<leader>bj"; action = "<cmd>BufferLinePick<cr>";              options.desc = "Pick Buffer"; }
      { mode = "n"; key = "<leader>bl"; action = "<cmd>BufferLineCloseLeft<cr>";         options.desc = "Delete Buffers to the Left"; }
      { mode = "n"; key = "<leader>br"; action = "<cmd>BufferLineCloseRight<cr>";        options.desc = "Delete Buffers to the Right"; }
      { mode = "n"; key = "<leader>bp"; action = "<cmd>BufferLineTogglePin<cr>";         options.desc = "Toggle Pin"; }
      { mode = "n"; key = "<leader>bP"; action = "<cmd>BufferLineGroupClose ungrouped<cr>"; options.desc = "Delete Non-Pinned Buffers"; }
      { mode = "n"; key = "[B"; action = "<cmd>BufferLineMovePrev<cr>"; options.desc = "Move Buffer Prev"; }
      { mode = "n"; key = "]B"; action = "<cmd>BufferLineMoveNext<cr>"; options.desc = "Move Buffer Next"; }

      # ── Conform format ───────────────────────────────────────────────
      { mode = ["n" "x"]; key = "<leader>cf";
        action.__raw = "function() require('conform').format({ async = true, lsp_fallback = true }) end";
        options.desc = "Format"; }
      { mode = ["n" "x"]; key = "<leader>cF";
        action.__raw = "function() require('conform').format({ async = true, lsp_fallback = true, formatters = { 'injected' } }) end";
        options.desc = "Format Injected Langs"; }

      # ── Gitsigns ─────────────────────────────────────────────────────
      { mode = "n"; key = "<leader>gb";
        action.__raw = "function() require('gitsigns').blame_line() end";
        options.desc = "Git Blame Line"; }
      { mode = "n"; key = "]c";
        action.__raw = ''
          function()
            if vim.wo.diff then vim.cmd.normal({ ']c', bang = true })
            else require('gitsigns').next_hunk() end
          end
        '';
        options = { desc = "Next Hunk"; expr = true; }; }
      { mode = "n"; key = "[c";
        action.__raw = ''
          function()
            if vim.wo.diff then vim.cmd.normal({ '[c', bang = true })
            else require('gitsigns').prev_hunk() end
          end
        '';
        options = { desc = "Prev Hunk"; expr = true; }; }
      { mode = ["n" "v"]; key = "<leader>ghs"; action = "<cmd>Gitsigns stage_hunk<cr>";  options.desc = "Stage Hunk"; }
      { mode = ["n" "v"]; key = "<leader>ghr"; action = "<cmd>Gitsigns reset_hunk<cr>";  options.desc = "Reset Hunk"; }
      { mode = "n"; key = "<leader>ghS";
        action.__raw = "function() require('gitsigns').stage_buffer() end";
        options.desc = "Stage Buffer"; }
      { mode = "n"; key = "<leader>ghR";
        action.__raw = "function() require('gitsigns').reset_buffer() end";
        options.desc = "Reset Buffer"; }
      { mode = "n"; key = "<leader>ghp";
        action.__raw = "function() require('gitsigns').preview_hunk() end";
        options.desc = "Preview Hunk"; }
      { mode = "n"; key = "<leader>ghu";
        action.__raw = "function() require('gitsigns').undo_stage_hunk() end";
        options.desc = "Undo Stage Hunk"; }

      # ── Noice ────────────────────────────────────────────────────────
      { mode = ["i" "n" "s"]; key = "<c-b>";
        action.__raw = ''
          function() if not require("noice.lsp").scroll(-1) then return "<c-b>" end end
        '';
        options = { silent = true; expr = true; desc = "Scroll Backward"; }; }
      { mode = ["i" "n" "s"]; key = "<c-f>";
        action.__raw = ''
          function() if not require("noice.lsp").scroll(1) then return "<c-f>" end end
        '';
        options = { silent = true; expr = true; desc = "Scroll Forward"; }; }
      { mode = "n"; key = "<leader>n";    action = "<cmd>Noice history<cr>";  options.desc = "Notification History"; }
      { mode = "n"; key = "<leader>un";   action = "<cmd>Noice dismiss<cr>";  options.desc = "Dismiss All Notifications"; }
      { mode = "n"; key = "<leader>sna";  action = "<cmd>Noice all<cr>";      options.desc = "Noice All"; }
      { mode = "n"; key = "<leader>snd";  action = "<cmd>Noice dismiss<cr>";  options.desc = "Dismiss All"; }
      { mode = "n"; key = "<leader>snh";  action = "<cmd>Noice history<cr>";  options.desc = "Noice History"; }
      { mode = "n"; key = "<leader>snl";  action = "<cmd>Noice last<cr>";     options.desc = "Noice Last Message"; }
      { mode = "n"; key = "<leader>snt";  action = "<cmd>Noice telescope<cr>"; options.desc = "Noice Picker (Telescope)"; }

      # ── Terminal (via snacks) ─────────────────────────────────────────
      { mode = "n"; key = "<leader>ft";
        action.__raw = "function() Snacks.terminal() end";
        options.desc = "Terminal (Root Dir)"; }
      { mode = "n"; key = "<leader>fT";
        action.__raw = "function() Snacks.terminal(nil, { cwd = vim.loop.cwd() }) end";
        options.desc = "Terminal (cwd)"; }
      { mode = ["n" "t"]; key = "<c-/>";
        action.__raw = "function() Snacks.terminal() end";
        options.desc = "Terminal (Root Dir)"; }
      { mode = ["n" "t"]; key = "<c-_>";
        action.__raw = "function() Snacks.terminal() end";
        options.desc = "which_key_ignore"; }

      # ── Flash ────────────────────────────────────────────────────────
      { mode = ["n" "o" "x"]; key = "s"; action.__raw = "function() require('flash').jump() end";              options.desc = "Flash"; }
      { mode = ["n" "o" "x"]; key = "S"; action.__raw = "function() require('flash').treesitter() end";        options.desc = "Flash Treesitter"; }
      { mode = "o";           key = "r"; action.__raw = "function() require('flash').remote() end";            options.desc = "Remote Flash"; }
      { mode = ["o" "x"];     key = "R"; action.__raw = "function() require('flash').treesitter_search() end"; options.desc = "Treesitter Search"; }
      { mode = "c";           key = "<c-s>"; action.__raw = "function() require('flash').toggle() end";        options.desc = "Toggle Flash Search"; }

      # ── Snacks git pickers ───────────────────────────────────────────
      { mode = "n"; key = "<leader>gs"; action.__raw = "function() Snacks.picker.git_status() end"; options.desc = "Git Status"; }
      { mode = "n"; key = "<leader>gS"; action.__raw = "function() Snacks.picker.git_stash() end";  options.desc = "Git Stash"; }
      { mode = "n"; key = "<leader>gl"; action.__raw = "function() Snacks.picker.git_log() end";    options.desc = "Git Log"; }
      { mode = "n"; key = "<leader>gL";
        action.__raw = "function() Snacks.picker.git_log({ cwd = vim.fn.expand('%:p:h') }) end";
        options.desc = "Git Log (cwd)"; }
      { mode = "n"; key = "<leader>gf"; action.__raw = "function() Snacks.picker.git_log_file() end"; options.desc = "Git Current File History"; }
      { mode = "n"; key = "<leader>gd"; action.__raw = "function() Snacks.picker.git_diff() end";     options.desc = "Git Diff (hunks)"; }
      { mode = "n"; key = "<leader>gD"; action.__raw = "function() Snacks.gitbrowse() end";           options.desc = "Git Diff (origin)"; }
      { mode = ["n" "x"]; key = "<leader>gB";
        action.__raw = "function() Snacks.gitbrowse() end";
        options.desc = "Git Browse (open)"; }
      { mode = ["n" "x"]; key = "<leader>gY";
        action.__raw = "function() Snacks.gitbrowse({ open = function(url) vim.fn.setreg('+', url) end, notify = false }) end";
        options.desc = "Git Browse (copy)"; }
      # GitHub issues / PRs (requires gh CLI)
      { mode = "n"; key = "<leader>gi";
        action.__raw = "function() Snacks.picker.github({ state = 'open', type = 'issue' }) end";
        options.desc = "GitHub Issues (open)"; }
      { mode = "n"; key = "<leader>gI";
        action.__raw = "function() Snacks.picker.github({ type = 'issue' }) end";
        options.desc = "GitHub Issues (all)"; }
      { mode = "n"; key = "<leader>gp";
        action.__raw = "function() Snacks.picker.github({ state = 'open', type = 'pr' }) end";
        options.desc = "GitHub Pull Requests (open)"; }
      { mode = "n"; key = "<leader>gP";
        action.__raw = "function() Snacks.picker.github({ type = 'pr' }) end";
        options.desc = "GitHub Pull Requests (all)"; }

      # ── Snacks file / search pickers ──────────────────────────────────
      { mode = "n"; key = "<leader><space>"; action.__raw = "function() Snacks.picker.files() end";           options.desc = "Find Files (Root Dir)"; }
      { mode = "n"; key = "<leader>,";       action.__raw = "function() Snacks.picker.buffers() end";         options.desc = "Buffers"; }
      { mode = "n"; key = "<leader>.";       action.__raw = "function() Snacks.scratch() end";                options.desc = "Toggle Scratch Buffer"; }
      { mode = "n"; key = "<leader>/";       action.__raw = "function() Snacks.picker.grep() end";            options.desc = "Grep (Root Dir)"; }
      { mode = "n"; key = "<leader>:";       action.__raw = "function() Snacks.picker.command_history() end"; options.desc = "Command History"; }
      { mode = "n"; key = "<leader>S";       action.__raw = "function() Snacks.scratch.select() end";         options.desc = "Select Scratch Buffer"; }
      { mode = "n"; key = "<leader>fb";
        action.__raw = "function() Snacks.picker.buffers() end"; options.desc = "Buffers"; }
      { mode = "n"; key = "<leader>fB";
        action.__raw = "function() Snacks.picker.buffers({ filter = { hidden = true, nofile = true } }) end";
        options.desc = "Buffers (all)"; }
      { mode = "n"; key = "<leader>fc";
        action.__raw = "function() Snacks.picker.files({ cwd = vim.fn.stdpath('config') }) end";
        options.desc = "Find Config File"; }
      { mode = "n"; key = "<leader>ff"; action.__raw = "function() Snacks.picker.files() end";                              options.desc = "Find Files (Root Dir)"; }
      { mode = "n"; key = "<leader>fF"; action.__raw = "function() Snacks.picker.files({ cwd = vim.loop.cwd() }) end";      options.desc = "Find Files (cwd)"; }
      { mode = "n"; key = "<leader>fg"; action.__raw = "function() Snacks.picker.git_files() end";                          options.desc = "Find Files (git-files)"; }
      { mode = "n"; key = "<leader>fp"; action.__raw = "function() Snacks.picker.projects() end";                           options.desc = "Projects"; }
      { mode = "n"; key = "<leader>fr"; action.__raw = "function() Snacks.picker.recent() end";                             options.desc = "Recent"; }
      { mode = "n"; key = "<leader>fR"; action.__raw = "function() Snacks.picker.recent({ filter = { cwd = true } }) end";  options.desc = "Recent (cwd)"; }
      { mode = "n"; key = "<leader>s\""; action.__raw = "function() Snacks.picker.registers() end";           options.desc = "Registers"; }
      { mode = "n"; key = "<leader>s/";  action.__raw = "function() Snacks.picker.search_history() end";      options.desc = "Search History"; }
      { mode = "n"; key = "<leader>sa";  action.__raw = "function() Snacks.picker.autocmds() end";            options.desc = "Autocmds"; }
      { mode = "n"; key = "<leader>sb";  action.__raw = "function() Snacks.picker.lines() end";               options.desc = "Buffer Lines"; }
      { mode = "n"; key = "<leader>sB";  action.__raw = "function() Snacks.picker.grep_buffers() end";        options.desc = "Grep Open Buffers"; }
      { mode = "n"; key = "<leader>sc";  action.__raw = "function() Snacks.picker.command_history() end";     options.desc = "Command History"; }
      { mode = "n"; key = "<leader>sC";  action.__raw = "function() Snacks.picker.commands() end";            options.desc = "Commands"; }
      { mode = "n"; key = "<leader>sd";  action.__raw = "function() Snacks.picker.diagnostics() end";         options.desc = "Diagnostics"; }
      { mode = "n"; key = "<leader>sD";  action.__raw = "function() Snacks.picker.diagnostics_buffer() end";  options.desc = "Buffer Diagnostics"; }
      { mode = "n"; key = "<leader>sg";  action.__raw = "function() Snacks.picker.grep() end";                options.desc = "Grep (Root Dir)"; }
      { mode = "n"; key = "<leader>sG";  action.__raw = "function() Snacks.picker.grep({ cwd = vim.loop.cwd() }) end"; options.desc = "Grep (cwd)"; }
      { mode = "n"; key = "<leader>sh";  action.__raw = "function() Snacks.picker.help() end";                options.desc = "Help Pages"; }
      { mode = "n"; key = "<leader>sH";  action.__raw = "function() Snacks.picker.highlights() end";          options.desc = "Highlights"; }
      { mode = "n"; key = "<leader>si";  action.__raw = "function() Snacks.picker.icons() end";               options.desc = "Icons"; }
      { mode = "n"; key = "<leader>sj";  action.__raw = "function() Snacks.picker.jumps() end";               options.desc = "Jumps"; }
      { mode = "n"; key = "<leader>sk";  action.__raw = "function() Snacks.picker.keymaps() end";             options.desc = "Keymaps"; }
      { mode = "n"; key = "<leader>sl";  action.__raw = "function() Snacks.picker.loclist() end";             options.desc = "Location List"; }
      { mode = "n"; key = "<leader>sm";  action.__raw = "function() Snacks.picker.marks() end";               options.desc = "Marks"; }
      { mode = "n"; key = "<leader>sM";  action.__raw = "function() Snacks.picker.man() end";                 options.desc = "Man Pages"; }
      { mode = "n"; key = "<leader>sp";  action.__raw = "function() Snacks.picker.lazy() end";                options.desc = "Search for Plugin Spec"; }
      { mode = "n"; key = "<leader>sq";  action.__raw = "function() Snacks.picker.qflist() end";              options.desc = "Quickfix List"; }
      { mode = "n"; key = "<leader>sR";  action.__raw = "function() Snacks.picker.resume() end";              options.desc = "Resume"; }
      { mode = "n"; key = "<leader>su";  action.__raw = "function() Snacks.picker.undo() end";                options.desc = "Undotree"; }
      { mode = ["n" "x"]; key = "<leader>sw";
        action.__raw = "function() Snacks.picker.grep_word() end";
        options.desc = "Visual selection or word (Root Dir)"; }
      { mode = ["n" "x"]; key = "<leader>sW";
        action.__raw = "function() Snacks.picker.grep_word({ cwd = vim.loop.cwd() }) end";
        options.desc = "Visual selection or word (cwd)"; }
      { mode = "n"; key = "<leader>ss";  action.__raw = "function() Snacks.picker.lsp_symbols() end";           options.desc = "LSP Symbols"; }
      { mode = "n"; key = "<leader>sS";  action.__raw = "function() Snacks.picker.lsp_workspace_symbols() end"; options.desc = "LSP Workspace Symbols"; }
      { mode = "n"; key = "<leader>uC";  action.__raw = "function() Snacks.picker.colorschemes() end";           options.desc = "Colorschemes"; }

      # ── grug-far (search and replace) ────────────────────────────────
      { mode = ["n" "x"]; key = "<leader>sr"; action = "<cmd>GrugFar<cr>"; options.desc = "Search and Replace"; }

    ];
  };
}

