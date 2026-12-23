local M = {}

function M.setup()
  local mason_path = vim.fn.stdpath("data") .. "/mason/packages"
  local bundles = {}

  vim.list_extend(
    bundles,
    vim.fn.glob(mason_path .. "/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar", false, true)
  )
  -- these two jars are not OSGi bundles and fail to load (see nvim-jdtls README)
  local excluded = {
    ["com.microsoft.java.test.runner-jar-with-dependencies.jar"] = true,
    ["jacocoagent.jar"] = true,
  }
  for _, jar in ipairs(vim.fn.glob(mason_path .. "/java-test/extension/server/*.jar", false, true)) do
    if not excluded[vim.fs.basename(jar)] then
      table.insert(bundles, jar)
    end
  end

  local status, jdtls = pcall(require, "jdtls")
  if not status then
    return
  end

  local root_dir = require("jdtls.setup").find_root({ ".git", "mvnw", "gradlew", "pom.xml", "build.gradle" })
    or vim.fn.getcwd()
  -- hash the full path so same-named projects don't share a workspace
  local workspace_dir = vim.fn.stdpath("data")
    .. "/jdtls-workspace/"
    .. vim.fs.basename(root_dir)
    .. "-"
    .. vim.fn.sha256(root_dir):sub(1, 8)

  local os_config = "config_linux"
  if vim.fn.has("mac") == 1 then
    os_config = "config_mac"
  elseif vim.fn.has("win32") == 1 then
    os_config = "config_win"
  end

  local config = {
    cmd = {
      "java",
      "-Declipse.application=org.eclipse.jdt.ls.core.id1",
      "-Dosgi.bundles.defaultStartLevel=4",
      "-Declipse.product=org.eclipse.jdt.ls.core.product",
      "-Dlog.protocol=true",
      "-Dlog.level=ALL",
      "-Xmx1g",
      "--add-modules=ALL-SYSTEM",
      "--add-opens",
      "java.base/java.util=ALL-UNNAMED",
      "--add-opens",
      "java.base/java.lang=ALL-UNNAMED",
      "-javaagent:" .. vim.fn.stdpath("data") .. "/mason/packages/jdtls/lombok.jar",
      "-jar",
      vim.fn.glob(vim.fn.stdpath("data") .. "/mason/packages/jdtls/plugins/org.eclipse.equinox.launcher_*.jar"),
      "-configuration",
      vim.fn.stdpath("data") .. "/mason/packages/jdtls/" .. os_config,
      "-data",
      workspace_dir,
    },
    root_dir = root_dir,

    settings = {
      java = {
        configuration = {
          updateBuildConfiguration = "interactive",
        },
        maven = {
          downloadSources = true,
        },
        import = {
          maven = {
            enabled = true,
          },
        },
        signatureHelp = { enabled = true },
        referencesCodeLens = {
          enabled = true,
        },
        references = {
          includeDecompiledSources = true,
        },
        inlayHints = {
          parameterNames = {
            enabled = "all", -- literals, all, none
          },
        },
        format = {
          enabled = false,
        },
      },
    },

    init_options = {
      bundles = bundles,
    },
  }
  require("jdtls").start_or_attach(config)
  require("jdtls").setup_dap({ hotcodereplace = "auto" })
end

return M
