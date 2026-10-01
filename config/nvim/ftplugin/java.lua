-- nvim-jdtls không có require('jdtls').setup(), nên phải tự attach
-- cho từng buffer .java ở đây. Xem: https://github.com/mfussenegger/nvim-jdtls

local jdtls_cmd = vim.fn.exepath("jdtls")
if jdtls_cmd == "" then
  jdtls_cmd = vim.fn.stdpath("data") .. "/mason/bin/jdtls"
end

if vim.fn.executable(jdtls_cmd) == 0 then
  vim.notify(
    "jdtls không tìm thấy. Cài đặt bằng :MasonInstall jdtls",
    vim.log.levels.WARN,
    { title = "nvim-jdtls" }
  )
  return
end

-- Với Gradle multi-project, build.gradle(.kts) của từng module không phải là
-- project root. Luôn ưu tiên settings.gradle(.kts) ở phía trên để JDTLS import
-- toàn bộ build (kể cả khi projectDir trỏ module sang thư mục modules/).
local buffer_path = vim.api.nvim_buf_get_name(0)
if buffer_path == "" then
  return
end

local start_dir = vim.fs.dirname(buffer_path)
local settings_file = vim.fs.find({ "settings.gradle.kts", "settings.gradle" }, {
  path = start_dir,
  upward = true,
})[1]

local root_dir
if settings_file then
  root_dir = vim.fs.dirname(settings_file)
else
  local root_marker = vim.fs.find({
    "gradlew",
    "mvnw",
    "pom.xml",
    "build.gradle.kts",
    "build.gradle",
    ".git",
  }, {
    path = start_dir,
    upward = true,
  })[1]
  root_dir = root_marker and vim.fs.dirname(root_marker) or nil
end

if not root_dir then
  return
end

local project_name = vim.fs.basename(root_dir)
-- Hai checkout có thể trùng tên thư mục. Gắn hash của absolute path để mỗi
-- Gradle build luôn có JDTLS workspace riêng và không dùng nhầm classpath cũ.
local workspace_id = project_name .. "-" .. vim.fn.sha256(root_dir):sub(1, 12)
local workspace_dir = vim.fn.stdpath("data") .. "/jdtls-workspace/" .. workspace_id

require("jdtls").start_or_attach({
  cmd = { jdtls_cmd, "-data", workspace_dir },
  root_dir = root_dir,

  settings = {
    java = {
      configuration = {
        -- Tự đồng bộ classpath khi build.gradle(.kts) thay đổi.
        updateBuildConfiguration = "automatic",

        -- Sửa path này đúng với máy của bạn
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
          wrapper = {
            enabled = true,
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
