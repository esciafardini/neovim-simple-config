-- Reading view: zen-mode window + rendered markdown.
-- Rendering is off by default and only on while the view is open.
local function set_render(buf, enabled)
  if vim.api.nvim_buf_is_valid(buf) then
    vim.api.nvim_buf_call(buf, function()
      require("render-markdown").set_buf(enabled)
    end)
  end
end

local function toggle_view()
  local buf = vim.api.nvim_get_current_buf()
  require("zen-mode").toggle({
    window = { width = 90 },
    plugins = { twilight = { enabled = false } },
    on_open = function() set_render(buf, true) end,
    -- also runs when the view is closed with :q
    on_close = function() set_render(buf, false) end,
  })
end

return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    ft = "markdown",
    keys = {
      { "<leader>m", toggle_view, ft = "markdown", desc = "Toggle markdown view" },
    },
    opts = {
      enabled = false,
      -- keep the cursor line rendered too; insert mode still shows raw text
      anti_conceal = { enabled = false },
      win_options = { concealcursor = { rendered = "nc" } },
      latex = { enabled = false },
    },
  },
}
