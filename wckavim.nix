{ pkgs, lib, ... }:
{
  diagnostic.settings = {
    virtual_text = false;
    signs = true;
    underline = true;
    update_in_insert = false;
    float = {
      border = "rounded";
      source = true;
      header = "";
      prefix = "";
    };
  };
  globals = {
    mapleader = " ";
    maplocalleader = " ";
  };
  clipboard = {
    register = "unnamedplus";
    providers = {
      # Wayland clipboard (wl-copy / wl-paste)
      wl-copy.enable = true;
    };
  };
  autoCmd = [
    {
      # CD into opened file's dir only when nvim launched with a file arg
      command = ''
        lua if vim.fn.argc() > 0 and vim.fn.isdirectory(vim.fn.argv(0)) == 0 then vim.cmd.cd(vim.fn.expand('%:p:h')) end
      '';
      event = [ "VimEnter" ];
    }
  ];
  opts = {
    number = true;
    mouse = "a";
    cursorline = true;
    undofile = true;
  };
  colorschemes.onedark.enable = true;
  plugins = {
    web-devicons.enable = true; # Warning wants this explicitly
    which-key.enable = true;
    bufferline.enable = true;
    markview.enable = true;
    dashboard.enable = true;
    dashboard.settings = {
      config = {
        footer = [
          "The only winning move is not to play"
        ];
        header = [
          "▗▖ ▗▖ ▗▄▄▖▗▖ ▗▖ ▗▄▖     ▗▖  ▗▖▗▄▄▄▖▗▖  ▗▖"
          "▐▌ ▐▌▐▌   ▐▌▗▞▘▐▌ ▐▌    ▐▌  ▐▌  █  ▐▛▚▞▜▌"
          "▐▌ ▐▌▐▌   ▐▛▚▖ ▐▛▀▜▌    ▐▌  ▐▌  █  ▐▌  ▐▌"
          "▐▙█▟▌▝▚▄▄▖▐▌ ▐▌▐▌ ▐▌     ▝▚▞▘ ▗▄█▄▖▐▌  ▐▌"
        ];
        mru = {
          limit = 20;
        };
        project = {
          enable = false;
        };
        week_header = {
          enable = false;
        };
      };
      theme = "hyper";
    };
    undotree.enable = true;
    # Grep
    telescope = {
      enable = true;
      extensions = {
        file-browser.enable = true;
        fzf-native.enable = true;
        live-grep-args.enable = true;
        ui-select.enable = true;
        undo.enable = true;
        media-files.enable = true;
        #Nix fuzzy search
        manix = {
          enable = true;
          settings.cword = true;
        };
      };
      keymaps = {

        "<Leader>fg" = {
          action = "live_grep";
          options.desc = "Find w grep";
        };

        "<Leader>ff" = {
          action = "find_files";
          options.desc = "Find files";
        };
        "<Leader>fn" = {
          action = "manix";
          options.desc = "Find in nix doc";
        };
      };
    };
    # Filebrowser
    nvim-tree.enable = true;
    # Language Higlighting etc.
    treesitter = {
      enable = true;
      grammarPackages = pkgs.vimPlugins.nvim-treesitter.allGrammars;

      settings = {
        highlight.enable = true;
        # allGrammars already pulled via grammarPackages; no runtime fetching
        auto_install = false;
        # Mark Code Blocks
        incremental_selection = {
          enable = true;
          keymaps = {
            init_selection = "gnn";
            node_incremental = "grn";
            scope_incremental = "grc";
            node_decremental = "grm";
          };
        };
        # indent.enable = true;
      };
    };

    # Show Head of current function on top
    treesitter-context = {
      enable = true;
      settings = {
        max_lines = 10;
      };

    };

    # Floating definitions, etc.:
    treesitter-textobjects = {
      enable = true;
      settings = {
        lsp_interop.enable = true;
        move.enable = true;
      };
    };
    # Language Server:
    lsp = {
      enable = true;
      inlayHints = true;
      servers = {
        ts_ls.enable = false;
        prismals = {
          enable = true;
          package = pkgs.prisma-language-server;
        };
        vue_ls = {
          enable = true;
          package = pkgs.vue-language-server;
          vtslsIntegration = true;
          filetypes = [ "vue" ];
          extraOptions = {
            init_options = {
              typescript = {
                tsdk = "${pkgs.typescript}/lib/node_modules/typescript/lib";
              };
            };
          };
        };
        vtsls = {
          enable = true;
          package = pkgs.vtsls;
          settings = {
            vtsls = {
              autoUseWorkspaceTsdk = true;
              experimental.completion.enableServerSideFuzzyMatch = true;
              tsserver.globalPlugins = [
                {
                  name = "@vue/typescript-plugin";
                  location = "${pkgs.vue-language-server}/lib/node_modules/@vue/language-server";
                  languages = [ "vue" ];
                  configNamespace = "typescript";
                  enableForWorkspaceTypeScriptVersions = true;
                }
              ];
            };
            typescript = {
              tsserver.maxTsServerMemory = 8192;
              preferences.includePackageJsonAutoImports = "auto";
              updateImportsOnFileMove.enabled = "always";
              # Disable project-wide diagnostics (big perf win on monorepos)
              tsserver.experimental.enableProjectDiagnostics = false;
              # Inlay hints — enable selectively, not all
              inlayHints = {
                parameterNames.enabled = "literals";
                parameterTypes.enabled = false;
                variableTypes.enabled = false;
                propertyDeclarationTypes.enabled = true;
                functionLikeReturnTypes.enabled = false;
                enumMemberValues.enabled = true;
              };
            };
            javascript = {
              updateImportsOnFileMove.enabled = "always";
            };
          };
          filetypes = [
            "javascript"
            "javascriptreact"
            "javascript.jsx"
            "typescript"
            "typescriptreact"
            "typescript.tsx"
            "vue"
          ];
        };
        eslint = {
          enable = true;
          package = pkgs.vscode-langservers-extracted;
          # Keep formatting capability, but ESLint only runs on save (see settings)
          onAttach.function = ''
            client.server_capabilities.documentFormattingProvider = true;
            client.server_capabilities.documentRangeFormattingProvider = true;
          '';
          settings = {
            # Run lint only on save instead of every keystroke
            run = "onSave";
            # Fix on save (replaces the LspFormat round-trip for ESLint)
            codeActionOnSave = {
              enable = false;
              mode = "problems";
            };
            format = true;
            workingDirectories = [ { mode = "auto"; } ];
            # Honor project config, don't walk up filesystem
            experimental.useFlatConfig = false;
          };
          filetypes = [
            "javascript"
            "javascriptreact"
            "javascript.jsx"
            "typescript"
            "typescriptreact"
            "typescript.tsx"
            "vue"
          ];
        };
        bashls.enable = true;
        postgres_lsp.enable = true;
        lemminx.enable = true;
        jsonls.enable = true;
        yamlls.enable = true;
        html.enable = true;
        nixd = {
          enable = true;
          settings =
            let
              # Guard against missing system flake; fall back to channel nixpkgs
              flakePath = "/etc/nixos";
              nixpkgsExpr =
                if builtins.pathExists "${flakePath}/flake.nix" then
                  ''import (builtins.getFlake "${flakePath}").inputs.nixpkgs { }''
                else
                  "import <nixpkgs> { }";
            in
            {
              nixpkgs.expr = nixpkgsExpr;
              formatting.command = [ "${lib.getExe pkgs.nixfmt}" ];
            };
        };
      };
    };

    lspsaga = {
      enable = true;
      settings = {
        lightbulb.sign = false;
        ui.codeAction = "󰴺";
        diagnostic = {
          extend_relatedInformation = true;
          show_layout = "float";
          max_width = 0.8;
          text_hl_follow = true;
          border_follow = true;
        };
        finder = {
          keys = {
            tabe = "<CR>";
          };
        };
      };
    };
    # Floating signature help while typing (replaces cmp-nvim-lsp-signature-help)
    lsp-signature.enable = true;
    # Icons in cmp menu
    lspkind.enable = true;
    # Autocompletion
    cmp = {
      enable = true;
      autoEnableSources = false;
      settings = {

        # Perf: throttle cmp + keep heavy sources behind keyword_length
        performance = {
          debounce = 60;
          throttle = 30;
          fetching_timeout = 200;
          max_view_entries = 50;
        };
        sources = [
          { name = "nvim_lsp"; keyword_length = 1; }
          { name = "luasnip"; keyword_length = 2; }
          { name = "path"; }
          {
            name = "buffer";
            keyword_length = 3;
            option.get_bufnrs.__raw = ''
              function()
                local bufs = {}
                for _, win in ipairs(vim.api.nvim_list_wins()) do
                  local buf = vim.api.nvim_win_get_buf(win)
                  -- Skip big buffers (>1MB) to keep buffer source cheap
                  local ok, stats = pcall(vim.loop.fs_stat, vim.api.nvim_buf_get_name(buf))
                  if not ok or not stats or stats.size < 1024 * 1024 then
                    bufs[buf] = true
                  end
                end
                return vim.tbl_keys(bufs)
              end
            '';
            entry_filter = ''
              function(entry, ctx)
                return require("cmp").lsp.CompletionItemKind.Text ~= entry:get_kind()
              end
            '';
          }
        ];
        experimental = {
          ghost_text = true;
        };
        mapping = {
          "<Tab>" = ''
            cmp.mapping(function(fallback)
              local luasnip = require("luasnip")
              if cmp.visible() then
                cmp.select_next_item()
              elseif luasnip.expand_or_jumpable() then
                luasnip.expand_or_jump()
              else
                fallback()
              end
            end, { "i", "s" })
          '';
          "<S-Tab>" = ''
            cmp.mapping(function(fallback)
              local luasnip = require("luasnip")
              if cmp.visible() then
                cmp.select_prev_item()
              elseif luasnip.jumpable(-1) then
                luasnip.jump(-1)
              else
                fallback()
              end
            end, { "i", "s" })
          '';

          "<C-Space>" = "cmp.mapping.complete()";
          "<CR>" = "cmp.mapping.confirm({ behavior = cmp.ConfirmBehavior.Replace, select = false })";
        };
      };
    };
    cmp-nvim-lsp = {
      enable = true;
    }; # lsp
    cmp-buffer = {
      enable = true;
    };
    cmp-path = {
      enable = true;
    }; # file system paths
    cmp-cmdline = {
      enable = true;
    }; # autocomplete for cmdline
    cmp-nvim-lsp-document-symbol = {
      enable = true;
    }; # docs
    cmp_luasnip = {
      enable = true;
    }; # snippets
    luasnip = {
      enable = true;
      settings.enable_autosnippets = true;
    };

  };
  extraPlugins = [
    (pkgs.vimUtils.buildVimPlugin {
      pname = "ts-error-translator.nvim";
      version = "latest";
      src = pkgs.fetchFromGitHub {
        owner = "dmmulroy";
        repo = "ts-error-translator.nvim";
        rev = "558abff11b9e8f4cefc0de09df780c56841c7a4b";
        sha256 = "sha256-kjZwfvb0B7GC4dBBSdgC/zRmCUCfCm4H5J+8SFzANJ4=";
      };
    })
  ];
  extraConfigLua = ''
    require("ts-error-translator").setup({
      auto_attach = true,
    })

    function FormatCode()
      local ft = vim.bo.filetype

      if ft == "typescript" or ft == "javascript" or ft == "vue" then
        vim.lsp.buf.format({
          filter = function(client)
            return client.name == "eslint"
          end,
        })
      else
        vim.lsp.buf.format()
      end
    end
  '';
  keymaps = [
    {
      key = "<F1>";
      action = "<Nop>";
      options.desc = "Disable Helpfile";
    }

    {
      key = "<c-n>";
      action = "<cmd>NvimTreeToggle<CR>";
      options.desc = "Toggle File browser";
    }
    {
      key = "<Leader>F";
      action = "<cmd>lua FormatCode()<CR>";
      options.desc = "Format Code";
    }
    {
      key = "<Leader>fs";
      action = "<cmd>Lspsaga finder<CR>";
      options.desc = "Find symbol";
    }
    {
      key = "<c-t>";
      action = "<cmd>Lspsaga term_toggle<CR>";
      options.desc = "Open Terminal";
    }
    {
      key = "<F2>";
      action = "<cmd>Lspsaga rename<CR>";
      options.desc = "Rename Symbol";
    }
    {
      key = "<Leader>id";
      action = "<cmd>lua vim.api.nvim_put({io.popen('uuidgen'):read():sub(1, -2)}, 'c', true, true)<CR>";
      options.desc = "Insert UUID";
    }
    {
      key = "<Leader>ca";
      action = "<cmd>Lspsaga code_action<CR>";
      options.desc = "Apply Code Action";
    }

    {
      key = "<Leader>e";
      action = "<cmd>Lspsaga show_line_diagnostics<CR>";
      options.desc = "Open full error/warning";
    }
    # Paste in visual mode without yanking the replaced selection
    {
      mode = "x";
      key = "p";
      action = "\"_dP";
      options.desc = "Paste without overwriting register";
    }
    {
      mode = "x";
      key = "P";
      action = "\"_dP";
      options.desc = "Paste without overwriting register";
    }
    # Optional: delete to black hole (keeps register when using <Leader>d)
    {
      mode = [ "n" "x" ];
      key = "<Leader>d";
      action = "\"_d";
      options.desc = "Delete without yanking";
    }
  ];

}
