vim.env.RIPGREP_CONFIG_PATH = vim.fn.expand("~/.config/ripgrep/config")
-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")
