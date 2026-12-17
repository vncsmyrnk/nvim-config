local tabline = require("lib.tabline")

return {
  {
    "stevearc/oil.nvim",
    cmd = "Oil",
    opts = {
      columns = {
        "icon",
        "permissions",
        "size",
      },
      float = {
        border = "rounded",
      },
      confirmation = {
        border = "rounded",
      },
      keymaps = {
        ["<C-o>"] = function()
          local oil = require("oil")
          local dir = oil.get_current_dir()
          local entry = oil.get_cursor_entry()
          vim.cmd(string.format("tabp | e %s%s", dir, entry.name))
        end,
      },
    },
    keys = {
      {
        "<leader>of",
        "<cmd>Oil --float<cr>",
        desc = "Oil: opens current dir in a float window",
      },
      {
        "<leader>ot",
        "<cmd>tab Oil<cr>",
        desc = "Oil: opens current dir in a new tab",
      },
      {
        "<leader>ov",
        "<cmd>vertical Oil<cr>",
        desc = "Oil: opens current dir in a vertical split",
      },
    },
    lazy = false,
  },

  {
    "ibhagwan/fzf-lua",
    lazy = false,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    init = function()
      local fzf = require("fzf-lua")
      fzf.register_ui_select()
    end,
    opts = {
      "border-fused",
      "hide",
      keymap = {
        builtin = {
          true,
          ["<C-d>"] = "preview-page-down",
          ["<C-u>"] = "preview-page-up",
        },
        fzf = {
          true,
          ["ctrl-q"] = "select-all+accept",
        },
      },
      grep = {
        follow = true,
        rg_opts = "--column --line-number --no-heading --color=always --smart-case --max-columns=4096 --multiline --pcre2 -e", -- luacheck: ignore 631
      },
      files = {
        follow = true,
      },
      actions = {
        files = {
          true,
          ["alt-."] = function(_, opts)
            require("fzf-lua").actions.toggle_hidden(_, opts)
          end,
          ["alt-,"] = function(_, opts)
            require("fzf-lua").actions.toggle_ignore(_, opts)
          end,
          ["alt-;"] = function(_, opts)
            require("fzf-lua").actions.toggle_follow(_, opts)
          end,
        },
      },
    },
    keys = {
      {
        "<M-p>",
        function()
          require("fzf-lua").git_files()
        end,
        desc = "fzf: git files",
      },
      {
        "<M-g>",
        function()
          local fzf = require("fzf-lua")
          local sep = package.config:sub(1, 1)
          fzf.live_grep({
            cwd_only = vim.fn.getcwd() .. sep,
          })
        end,
        desc = "fzf: live grep in cwd",
      },
      {
        "<M-y>",
        function()
          local entries = {}
          local lookup = {}

          for _, tab_item in ipairs(tabline.get_tab_items()) do
            table.insert(entries, tab_item.text)
            lookup[tab_item.text] = tab_item.tabid
          end

          require("fzf-lua").fzf_exec(entries, {
            prompt = "Tabs> ",
            actions = {
              ["default"] = function(selected)
                local tabid = lookup[selected[1]]
                if tabid and vim.api.nvim_tabpage_is_valid(tabid) then
                  vim.api.nvim_set_current_tabpage(tabid)
                end
              end,
            },
            winopts = { height = 0.55, width = 0.30 },
          })
        end,
        desc = "fzf: tabs",
      },
      {
        "<M-f>",
        function()
          local f = require("fzf-lua").files
          local bcd = vim.fn.getcwd(-1, -1, 0)
          if vim.fn.getcwd(-1, -1) ~= bcd then
            -- best effort to files files relative to a buffer with a specific bcd
            return f({ cwd = bcd })
          end
          f()
        end,
        desc = "fzf: project files",
      },
      {
        "<M-i>",
        function()
          require("fzf-lua").buffers({
            cwd_only = true,
          })
        end,
        desc = "fzf: open buffers for the cwd",
      },
      {
        "<M-u>",
        function()
          require("fzf-lua").buffers()
        end,
        desc = "fzf: list all opened buffers",
      },
      {
        "<M-o>",
        function()
          local paths = os.getenv("UTILS_PROJECTS_DIR")
            or string.format("%s/%s", os.getenv("HOME"), "workspace")
          local cmd = string.format(
            "fd . %s --max-depth 1 --type d; fd . $HOME --max-depth 1 --type d",
            paths
          )

          local select_action = function(selected)
            local fzf_path = require("fzf-lua.path")
            local file = fzf_path.entry_to_file(selected[1], {}, false)
            vim.cmd(string.format("tcd %s", file.path))
          end
          local new_tab_action = function(selected)
            local fzf_path = require("fzf-lua.path")
            local file = fzf_path.entry_to_file(selected[1], {}, false)
            vim.cmd(string.format("tabnew | tcd %s", file.path))
          end

          require("fzf-lua").files({
            cmd = cmd,
            cwd_prompt = false,
            cwd_header = false,
            actions = { ["enter"] = select_action, ["ctrl-v"] = new_tab_action },
          })
        end,
        desc = "fzf: change working directory",
      },
      {
        "<M-/>",
        function()
          require("fzf-lua").help_tags()
        end,
        desc = "fzf: help tags",
      },
      {
        "<M-s>",
        function()
          require("fzf-lua").serverlist()
        end,
        desc = "fzf: server list",
      },
      {
        "<M-w>",
        function()
          local get_input_path = function(selected)
            if not selected or #selected == 0 then
              return
            end
            local selection = selected[1]
            local path = selection:match("^(%S+)")
            if path then
              local escaped_path = vim.fn.fnameescape(path)
              return escaped_path
            end
          end

          require("fzf-lua").fzf_exec("git worktree list", {
            prompt = "Worktrees> ",
            actions = {
              ["default"] = function(selected)
                local path = get_input_path(selected)
                if path then
                  local escaped_path = vim.fn.fnameescape(path)
                  vim.cmd("tcd " .. escaped_path)
                else
                  vim.notify(
                    "Could not parse worktree path",
                    vim.log.levels.ERROR
                  )
                end
              end,
              ["ctrl-v"] = function(selected)
                local path = get_input_path(selected)
                if path then
                  local escaped_path = vim.fn.fnameescape(path)
                  vim.cmd("tabnew | tcd " .. escaped_path)
                else
                  vim.notify(
                    "Could not parse worktree path",
                    vim.log.levels.ERROR
                  )
                end
              end,
            },
          })
        end,
        desc = "fzf: git worktrees",
      },
      {
        "<leader>F",
        function()
          require("fzf-lua").files({
            cwd = "~",
            hidden = true,
            no_ignore = true,
          })
        end,
        desc = "fzf: user files",
      },
      {
        "<leader>fc",
        function()
          local paths = os.getenv("UTILS_CUSTOM_DOCS_DIR")
            or string.format("%s/%s", os.getenv("HOME"), "Documents")
          local cmd = string.format("fd . %s --unrestricted --type f", paths)

          require("fzf-lua").files({
            cmd = cmd,
            cwd_prompt = false,
            cwd_header = false,
          })
        end,
        desc = "fzf: search documents files",
      },
      {
        "<leader>fA",
        function()
          require("fzf-lua").live_grep_glob()
        end,
        desc = "fzf: live grep",
      },
      {
        "<leader>fu",
        function()
          require("fzf-lua").undotree()
        end,
        desc = "fzf: open undotree",
      },
      {
        "<leader>fd",
        function()
          require("fzf-lua").diagnostics_document()
        end,
        desc = "fzf: diagnostics",
      },
      {
        "<leader>fl",
        function()
          require("fzf-lua").resume()
        end,
        desc = "fzf: resume last",
      },
      {
        "<leader>fhc",
        function()
          require("fzf-lua").command_history()
        end,
        desc = "fzf: command history",
      },
      {
        "<leader>fhs",
        function()
          require("fzf-lua").search_history()
        end,
        desc = "fzf: search history",
      },
      {
        "<leader>fm",
        function()
          require("fzf-lua").man_pages()
        end,
        desc = "fzf: man pages",
      },
      {
        "<leader>fk",
        function()
          require("fzf-lua").keymaps()
        end,
        desc = "fzf: keymaps",
      },
      {
        "<leader>fgs",
        function()
          require("fzf-lua").git_status()
        end,
        desc = "fzf: git status",
      },
      {
        "<leader>fgh",
        function()
          require("fzf-lua").git_hunks()
        end,
        desc = "fzf: git hunks",
      },
    },
  },
}
