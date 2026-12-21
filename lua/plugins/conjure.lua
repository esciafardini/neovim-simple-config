local function connect_to_shadow_app()
  local tcp = vim.uv.new_tcp()
  if not tcp then
    vim.notify("Failed to create TCP socket", vim.log.levels.ERROR)
    return
  end
  tcp:connect("127.0.0.1", 7888,
    function(err)
      tcp:close()
      vim.schedule(function()
        if err then
          vim.notify("No Shadow CLJS running on port 7888. Try running lein cooper", vim.log.levels.WARN)
        else
          vim.cmd("ConjureConnect 127.0.0.1 7888")
          vim.defer_fn(function()
            vim.cmd("ConjureShadowSelect app")
          end, 1000)
        end
      end)
    end)
end

local function connect_to_psql(env_var)
  return function()
    local url = vim.env[env_var]
    if not url then
      vim.notify(env_var .. " is not set (restart nvim from a fresh shell?)", vim.log.levels.WARN)
      return
    end
    vim.g["conjure#client#sql#stdio#command"] = "psql " .. url
    vim.cmd("ConjureSqlStop")
    vim.defer_fn(function()
      vim.cmd("ConjureSqlStart")
    end, 500)
  end
end

return {
  "Olical/conjure",
  ft = { "clojure", "fennel", "python", "lua", "sql", "c" },
  init = function()
    vim.g["conjure#client#clojure#nrepl#connection#auto_repl#enabled"] = false
    vim.g["conjure#extract#tree_sitter#enabled"] = true
    vim.g["conjure#mapping#doc_word"] = "k" -- registers as <localleader>k
    vim.g["conjure#log#filetype"] = "clojure"
    vim.g["conjure#filetypes"] = { "clojure", "fennel", "python", "lua", "sql", "c" }
    vim.g["conjure#filetype#c"] = "conjure_clang_repl"
  end,
  keys = {
    -- Clojure
    { "<leader>cs",  ":ConjureConnect local.aclaimant.com 7000<cr>", ft = "clojure", desc = "Connect To Service" },
    { "<leader>cj",  ":ConjureConnect local.aclaimant.com 7001<cr>", ft = "clojure", desc = "Connect To Jobs" },
    { "<leader>ca",  ":ConjureConnect local.aclaimant.com 7002<cr>", ft = "clojure", desc = "Connect To Alerter" },
    { "<leader>cS",  connect_to_shadow_app, ft = "clojure", desc = "Connect To Shadow CLJS App" },
    -- SQL
    { "<leader>cpl", connect_to_psql("LOCAL_DB_URL"), ft = "sql", desc = "SQL Local" },
    { "<leader>cps", connect_to_psql("STAGING_DB_URL"), ft = "sql", desc = "SQL Staging" },
    { "<leader>cpp", connect_to_psql("PROD_DB_URL"), ft = "sql", desc = "SQL Prod" },
    { "<leader>cpd", connect_to_psql("COIN_DB_URL"), ft = "sql", desc = "SQL Coin Dolphin (local)" },
    { "<leader>cpg", connect_to_psql("GRIDER_DB_URL"), ft = "sql", desc = "SQL Grider Tutorial (local)" },
    { "<leader>cpf", connect_to_psql("TAOP_F1DB_URL"), ft = "sql", desc = "SQL TAOP f1db (docker)" },
    { "<leader>cpc", connect_to_psql("TAOP_CDSTORE_URL"), ft = "sql", desc = "SQL TAOP cdstore (docker)" },
    { "<leader>cpt", connect_to_psql("TAOP_APPDEV_URL"), ft = "sql", desc = "SQL TAOP appdev (docker)" },
  },
}
