
return {
  {
    "mfussenegger/nvim-jdtls",
    ft = "java",

    config = function()
      local jdtls = require("jdtls")
      local data = vim.fn.stdpath("data")

      local lombok_jar = data .. "/mason/packages/jdtls/lombok.jar"
      local jdtls_cmd = vim.fn.exepath("jdtls")

      if jdtls_cmd == "" then
        jdtls_cmd = data .. "/mason/bin/jdtls"
      end

      local function start_jdtls()
        local file = vim.api.nvim_buf_get_name(0)

        if file == "" then
          return
        end

        -- Gradle multi-module workspace root
        local settings_file = vim.fs.find({
          "settings.gradle.kts",
          "settings.gradle",
        }, {
          path = vim.fs.dirname(file),
          upward = true,
        })[1]

        local root_dir = settings_file
            and vim.fs.dirname(settings_file)
          or vim.fs.root(file, {
            "pom.xml",
            "build.gradle",
            "build.gradle.kts",
            ".git",
          })

        if not root_dir then
          return
        end

        -- Isolated workspace per checkout
        local project_name = vim.fs.basename(root_dir)
          .. "-"
          .. vim.fn.sha256(root_dir):sub(1, 12)

        local workspace_dir = data .. "/jdtls-workspace/" .. project_name

        -- JVM command
        local cmd = {
          jdtls_cmd,
          "-data",
          workspace_dir,
        }

        if vim.fn.filereadable(lombok_jar) == 1 then
          table.insert(cmd, "--jvm-arg=-javaagent:" .. lombok_jar)
        end

        local config = {
          cmd = cmd,
          root_dir = root_dir,

          settings = {
            java = {
              jdt = {
                ls = {
                  lombokSupport = { enabled = true },
                },
              },

              configuration = {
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
                  offline = { enabled = false },
                  arguments = "--no-configuration-cache",
                },
              },

              autobuild = { enabled = false },
              maven = { downloadSources = true },
              referencesCodeLens = { enabled = true },
              implementationsCodeLens = { enabled = true },
              signatureHelp = { enabled = true },

              completion = {
                importOrder = {
                  "java",
                  "javax",
                  "jakarta",
                  "org",
                  "com",
                },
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
          },
        }

        jdtls.start_or_attach(config)
      end

      vim.api.nvim_create_autocmd("FileType", {
        pattern = "java",
        callback = start_jdtls,
      })

      if vim.bo.filetype == "java" then
        start_jdtls()
      end
    end,
  },
}
