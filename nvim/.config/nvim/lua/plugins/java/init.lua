-- =====================================================================
-- SHARED UTILITY: Parse .env / .build.env files safely
-- =====================================================================
local function parse_env_file(file_path, target_table)
  target_table = target_table or {}
  if not file_path then
    return target_table
  end

  local expanded_path = file_path:gsub("${workspaceFolder}", vim.fn.getcwd())
  local file = io.open(expanded_path, "r")
  if not file then
    return target_table
  end

  for line in file:lines() do
    -- Strip whitespace
    local trimmed = line:match("^%s*(.-)%s*$")
    -- Ignore comments and empty lines
    if trimmed ~= "" and not trimmed:match("^#") then
      -- Support bash-style 'export KEY=VAL'
      trimmed = trimmed:gsub("^export%s+", "")
      local key, val = trimmed:match("^([^=]+)=(.*)$")
      if key and val then
        key = key:match("^%s*(.-)%s*$")
        val = val:match("^%s*(.-)%s*$")
        -- Strip wrapping quotes if present
        val = val:gsub("^[\"'](.*)[\"']$", "%1")
        target_table[key] = val
      end
    end
  end
  file:close()
  return target_table
end

return {
  {
    "nvim-java/nvim-java",
    config = false,
    dependencies = {
      {
        "neovim/nvim-lspconfig",
        opts = {
          servers = {
            jdtls = {
              -- Strips formatting control away from JDTLS to keep Spotless safe
              on_attach = function(client, bufnr)
                client.server_capabilities.documentFormattingProvider = false
                client.server_capabilities.documentRangeFormattingProvider = false
              end,
              -- 1. Injected directly into the JVM process startup args by nvim-lspconfig
              init_options = {
                jvm_args = {
                  "-Djava.import.generatesMetadataFilesAtProjectRoot=false",
                },
              },
              settings = {
                java = {
                  import = {
                    generatesMetadataFilesAtProjectRoot = false,
                  },
                  configuration = {
                    runtimes = {
                      {
                        name = "JavaSE-25",
                        path = vim.fn.expand("~/.sdkman/candidates/java/current"),
                        default = true,
                      },
                    },
                  },
                },
              },
            },
          },
          setup = {
            jdtls = function()
              require("java").setup({
                lombok = {
                  enable = true,
                  version = "1.18.48",
                },
                jdk = {
                  auto_install = false,
                },
              })

              -- =====================================================================
              -- IDEMPOTENT DAP ENV INJECTION FOR JUNIT TESTS & RUNNERS
              -- =====================================================================
              local dap_ok, dap = pcall(require, "dap")
              if dap_ok and not dap._env_injected then
                dap._env_injected = true
                local original_run = dap.run

                dap.run = function(config, opts)
                  if config and config.type == "java" then
                    config.env = config.env or {}

                    local project_root = vim.fs.root(0, { ".git", "mvnw", "gradlew", "pom.xml", "build.gradle" })
                      or vim.fn.getcwd()

                    -- Sequentially inject base environment files
                    parse_env_file(project_root .. "/local.build.env", config.env)
                    parse_env_file(project_root .. "/.env", config.env)
                  end

                  original_run(config, opts)
                end
              end
              -- =====================================================================

              -- CRITICAL: Let LazyVim fall through to complete lspconfig startup
            end,
          },
        },
      },
    },
  },

  -- Lightweight, conflict-free file generator
  {
    "alessio-vivaldelli/java-creator-nvim",
    ft = "java",
    opts = {
      keymaps = {
        java_new = "<leader>Jn",
        java_class = "<leader>Jc",
        java_interface = "<leader>Ji",
        java_enum = "<leader>Je",
        java_record = "<leader>Jcx",
      },
      options = {
        auto_open = true,
        java_version = 17,
        use_notify = true,
      },
    },
  },

  {
    "nvim-neotest/neotest",
    dependencies = {
      "rcasia/neotest-java",
    },
    opts = function(_, opts)
      opts.adapters = opts.adapters or {}
      table.insert(
        opts.adapters,
        require("neotest-java")({
          -- Auto-detects JUnit 5 / JUnit 4 runners
          junit_jar = nil,
          -- Passes custom JVM args to the JUnit console runner
          jvm_args = { "-Xmx512m" },
          -- Matches typical Spring Boot / Maven test class suffixes
          test_classname_patterns = { "^.*Tests?$", "^.*IT$", "^.*Spec$" },
        })
      )
    end,
  },

  -- Custom Runners, Testing Keymaps & Multi-EnvFile Compound Automation
  {
    "neovim/nvim-lspconfig",
    init = function()
      -- SINGLE-SERVICE RUNNERS
      vim.keymap.set("n", "<leader>Jr", "<cmd>JavaRunnerRunMain<cr>", { desc = "Spring Boot [R]un Project" })
      vim.keymap.set("n", "<leader>Js", "<cmd>JavaRunnerStopMain<cr>", { desc = "Spring Boot [S]top Project" })
      vim.keymap.set("n", "<leader>Jl", "<cmd>JavaRunnerToggleLogs<cr>", { desc = "Spring Boot Toggle [L]ogs" })

      -- JUNIT TESTING KEYMAPS
      vim.keymap.set("n", "<leader>Jtc", "<cmd>JavaTestRunCurrentClass<cr>", { desc = "Java Test Current [C]lass" })
      vim.keymap.set("n", "<leader>Jtm", "<cmd>JavaTestRunCurrentMethod<cr>", { desc = "Java Test Current [M]ethod" })
      vim.keymap.set("n", "<leader>Jta", "<cmd>JavaTestRunAllTests<cr>", { desc = "Java Run [A]ll Tests" })
      vim.keymap.set(
        "n",
        "<leader>Jtd",
        "<cmd>JavaTestDebugCurrentMethod<cr>",
        { desc = "Java [D]ebug Current Method" }
      )
      vim.keymap.set("n", "<leader>Jtr", "<cmd>JavaTestViewLastReport<cr>", { desc = "Java Test View Last [R]eport" })

      -- COMPOUND RUNNER: Microservice cluster launcher
      vim.keymap.set("n", "<leader>Jm", function()
        local dap = require("dap")
        local configs = require("dap.ext.vscode").getconfigs() or {}

        local services_to_run = {
          "atoms-aor",
          "atoms-api",
          "atoms-email",
          "atoms-eoid-discovery",
          "atoms-ess-indexer",
          "atoms-event-stream",
          "atoms-guide",
          "atoms-init",
          "atoms-node-change",
          "atoms-scheduled-tasks",
          "atoms-wfs-node",
          "atoms-custody-status",
          "atoms-alert-notification",
          "atoms-event-stream",
          "atoms-alert-generation",
          "atoms-object-merge",
        }

        for _, service_name in ipairs(services_to_run) do
          local target_config = nil
          for _, config in ipairs(configs) do
            if config.name == service_name then
              target_config = vim.deepcopy(config)
              break
            end
          end

          if target_config then
            if target_config.envFile then
              target_config.env = target_config.env or {}
              local env_files = type(target_config.envFile) == "table" and target_config.envFile
                or { target_config.envFile }

              for _, file_path in ipairs(env_files) do
                parse_env_file(file_path, target_config.env)
              end

              -- Clear envFile to prevent JDTLS deserialization crashes
              target_config.envFile = nil
            end

            dap.run(target_config)
          else
            vim.notify("Compound Runner: Could not find config for '" .. service_name .. "'", vim.log.levels.WARN)
          end
        end
      end, { desc = "Spring Boot Run [M]ulti-Services (Compound)" })
    end,
  },
}
