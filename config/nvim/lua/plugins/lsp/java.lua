return {
  -- LazyVim's Java extra starts nvim-jdtls and adds Mason's lombok.jar as a
  -- Java agent. Keep project-specific JDTLS behavior here, in the imported
  -- plugin specification, rather than in an unimported lua/plugins/coding/ file.
  {
    "mfussenegger/nvim-jdtls",
    opts = function(_, opts)
      -- Lombok must be a JVM agent for the JDTLS process itself; merely
      -- resolving the project dependency is not sufficient.
      local lombok_jar = vim.fn.stdpath("data") .. "/mason/packages/jdtls/lombok.jar"
      local jdtls_cmd = vim.fn.exepath("jdtls")
      if jdtls_cmd == "" then
        jdtls_cmd = vim.fn.stdpath("data") .. "/mason/bin/jdtls"
      end
      opts.cmd = { jdtls_cmd }
      if vim.fn.filereadable(lombok_jar) == 1 then
        table.insert(opts.cmd, "--jvm-arg=-javaagent:" .. lombok_jar)
      end

      -- In a Gradle multi-project build, a module build.gradle(.kts) is not
      -- the workspace root. Prefer the parent settings.gradle(.kts) so JDTLS
      -- imports every module in the build.
      opts.root_dir = function(path)
        local settings_file = vim.fs.find({ "settings.gradle.kts", "settings.gradle" }, {
          path = vim.fs.dirname(path),
          upward = true,
        })[1]
        return settings_file and vim.fs.dirname(settings_file) or vim.fs.root(path, vim.lsp.config.jdtls.root_markers)
      end

      -- Do not share JDTLS state between checkouts that happen to have the
      -- same directory name.
      opts.project_name = function(root_dir)
        return root_dir and (vim.fs.basename(root_dir) .. "-" .. vim.fn.sha256(root_dir):sub(1, 12))
      end
      opts.jdtls_workspace_dir = function(project_name)
        return vim.fn.stdpath("data") .. "/jdtls-workspace/" .. project_name
      end

      opts.settings = vim.tbl_deep_extend("force", opts.settings or {}, {
        java = {
          jdt = {
            ls = {
              lombokSupport = { enabled = true },
            },
          },
          configuration = {
            -- Keep the imported classpath until :JdtUpdateConfig is requested.
            updateBuildConfiguration = "disabled",
            runtimes = {
              {
                name = "JavaSE-21",
                path = os.getenv("JAVA_HOME"),
                default = true,
              },
            },
          },
          import = {
            gradle = {
              enabled = true,
              wrapper = { enabled = true },
              -- Use the cache when possible, but download artifacts absent
              -- from GRADLE_USER_HOME, including a newly added Lombok version.
              offline = { enabled = false },
              -- JDTLS's Gradle annotation-processor model cannot be built with
              -- this project's Gradle configuration cache enabled (Gradle 9.7).
              -- This affects only imports initiated by JDTLS, not normal builds.
              arguments = "--no-configuration-cache",
            },
          },
          autobuild = { enabled = false },
          maven = { downloadSources = true },
          referencesCodeLens = { enabled = true },
          implementationsCodeLens = { enabled = true },
          signatureHelp = { enabled = true },
          completion = {
            importOrder = { "java", "javax", "jakarta", "org", "com" },
            favoriteStaticMembers = {
              "org.junit.jupiter.api.Assertions.*",
              "org.mockito.Mockito.*",
              "org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*",
              "org.springframework.test.web.servlet.result.MockMvcResultMatchers.*",
            },
          },
          sources = {
            organizeImports = {
              starThreshold = 9999,
              staticStarThreshold = 9999,
            },
          },
          codeGeneration = { useBlocks = true },
        },
      })

      -- Advertise file-rename support so Java package refactors accompany
      -- directory renames from the file browser.
      opts.jdtls = function(config)
        config.capabilities = config.capabilities or vim.lsp.protocol.make_client_capabilities()
        config.capabilities.workspace = config.capabilities.workspace or {}
        config.capabilities.workspace.fileOperations = vim.tbl_extend(
          "force",
          config.capabilities.workspace.fileOperations or {},
          { didRename = true, willRename = true }
        )
        return config
      end
    end,
  },
}
