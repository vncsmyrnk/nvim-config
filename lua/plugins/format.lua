return {
  {
    "stevearc/conform.nvim",
    event = "BufEnter",
    opts = {
      -- INFO: https://github.com/stevearc/conform.nvim?tab=readme-ov-file#options
      formatters = {
        stylua = {
          prepend_args = { "--indent-type", "Spaces", "--indent-width", "2" },
        },
        shfmt = {
          prepend_args = { "-i", "2" },
        },
        shfmt_zsh = {
          command = "shfmt",
          args = { "-ln", "zsh", "-i", "2" },
        },
        jsonc = {
          command = "prettier",
          args = { "--parser", "jsonc" },
        },
        awk = {
          command = "awk",
          args = { "-o-", "-f", "-" },
        },
      },
      formatters_by_ft = {
        awk = { "awk" },
        lua = { "stylua" },
        json = { "jq" },
        jsonc = { "jsonc" },
        yaml = { "prettier" },
        toml = { "tombi" },
        zsh = { "shfmt_zsh" },
        sh = { "shfmt" },
        rust = { "rustfmt" },
        nix = { "nixfmt" },
        c = { "clang-format" },
        cpp = { "clang-format" },
      },
      format_on_save = function(bufnr)
        -- INFO: https://github.com/stevearc/conform.nvim/blob/master/doc/recipes.md
        local ignore_filetypes = { "php" }
        if vim.tbl_contains(ignore_filetypes, vim.bo[bufnr].filetype) then
          return
        end
        return {
          timeout_ms = 500,
          lsp_format = "fallback",
        }
      end,
    },
  },
}
