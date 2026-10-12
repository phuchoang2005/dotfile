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

-- Lombok phai chay nhu Java agent trong process cua JDTLS; chi them argument
-- khi Mason da cai jdtls (va lombok.jar di kem) de system jdtls van hoat dong.
local lombok_jar = vim.fn.stdpath("data") .. "/mason/packages/jdtls/lombok.jar"
local cmd = { jdtls_cmd }
if vim.fn.filereadable(lombok_jar) == 1 then
  table.insert(cmd, "--jvm-arg=-javaagent:" .. lombok_jar)
end
table.insert(cmd, "-data")
table.insert(cmd, workspace_dir)

-- telescope-file-browser sends workspace/willRenameFiles before it renames a
-- file or directory. Advertising these capabilities makes JDTLS return the
-- workspace edit that updates Java package declarations, imports, and usages.
-- A directory rename therefore refactors a Java package as well as its files.
local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities.workspace.fileOperations = vim.tbl_extend("force", capabilities.workspace.fileOperations or {}, {
  didRename = true,
  willRename = true,
})

require("jdtls").start_or_attach({
  cmd = cmd,
  root_dir = root_dir,
  capabilities = capabilities,

  settings = {
    java = {
      configuration = {
        -- Giữ lại classpath đã được JDTLS lưu trong workspace. Không kích hoạt
        -- Gradle re-import mỗi lần mở project hoặc khi build script thay đổi.
        -- Dùng :JdtUpdateConfig khi chủ động muốn đồng bộ lại.
        updateBuildConfiguration = "disabled",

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
          -- Chỉ resolve dependency từ GRADLE_USER_HOME (mặc định ~/.gradle).
          -- Không tải dependency/distribution từ mạng trong lúc import.
          offline = {
            enabled = true,
          },
        },
      },

      -- Không Eclipse-build lại toàn bộ Java workspace khi JDTLS khởi động.
      -- Diagnostics vẫn được cập nhật khi file đang mở thay đổi.
      autobuild = {
        enabled = false,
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
