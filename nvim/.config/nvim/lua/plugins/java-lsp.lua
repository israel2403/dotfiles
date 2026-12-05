return {
  {
    "mfussenegger/nvim-jdtls",
    optional = true,
    opts = function(_, opts)
      local data = vim.fn.stdpath("data")
      local pinned = data .. "/jdtls-versions/1.61.0/bin/jdtls"
      local pinned_java = data .. "/jdtls-versions/java25/bin/java"
      -- Use LazyVim's Mason configuration on machines without the pinned pair.
      if vim.fn.executable(pinned) == 1 and vim.fn.executable(pinned_java) == 1 then
        opts.cmd[1] = pinned
        vim.list_extend(opts.cmd, { "--java-executable", pinned_java })
        opts.jdtls_config_dir = function(project_name)
          return vim.fn.stdpath("cache") .. "/jdtls-1.61.0/" .. project_name .. "/config"
        end
        opts.jdtls_workspace_dir = function(project_name)
          return vim.fn.stdpath("cache") .. "/jdtls-1.61.0/" .. project_name .. "/workspace"
        end
      end
      opts.settings = vim.tbl_deep_extend("force", opts.settings or {}, {
        java = {
          completion = {
            postfix = { enabled = true },
            -- Eager expansion hangs in the parser on `setOrigin(input.)` in a lambda.
            lazyResolveTextEdit = { enabled = true },
          },
        },
      })
    end,
  },
}
