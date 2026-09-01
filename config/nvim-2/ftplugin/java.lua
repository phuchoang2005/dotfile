-- nvim-jdtls không có require('jdtls').setup(), nên phải tự attach
-- cho từng buffer .java ở đây. Xem: https://github.com/mfussenegger/nvim-jdtls

local jdtls_cmd = vim.fn.exepath("jdtls")
if jdtls_cmd == "" then
  jdtls_cmd = vim.fn.stdpath("data") .. "/mason/bin/jdtls"
end

if vim.fn.executable(jdtls_cmd) == 0 then
  vim.notify("jdtls không tìm thấy. Cài đặt bằng :MasonInstall jdtls", vim.log.levels.WARN, { title = "nvim-jdtls" })
  return
end

local root_dir = vim.fs.root(0, {
  "pom.xml",
  "build.gradle",
  "build.gradle.kts",
  "settings.gradle",
  "settings.gradle.kts",
  ".git",
})
if not root_dir then
  return
end

local project_name = vim.fs.basename(root_dir)
local workspace_dir = vim.fn.stdpath("data") .. "/jdtls-workspace/" .. project_name

require("jdtls").start_or_attach({
  cmd = { jdtls_cmd, "-data", workspace_dir },
  root_dir = root_dir,

  settings = {
    java = {
      configuration = {
        updateBuildConfiguration = "interactive",

        -- Sửa path này đúng với máy của bạn
        runtimes = {
          {
            name = "JavaSE-21",
            path = os.getenv("JAVA_HOME"),
            default = true,
          },
        },
      },

      maven = {
        downloadSources = true,
      },

      referencesCodeLens = {
        enabled = true,
      },

      implementationsCodeLens = {
        enabled = true,
      },

      signatureHelp = {
        enabled = true,
      },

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

      codeGeneration = {
        useBlocks = true,
      },
    },
  },

  init_options = {
    bundles = {},
  },
})
