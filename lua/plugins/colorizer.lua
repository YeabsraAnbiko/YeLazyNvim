return {
  {
    "catgoose/nvim-colorizer.lua",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      filetypes = {
        "*",
        css = { rgb_fn = true },
      },
      user_default_options = {
        names = false,
        RRGGBBAA = true,
      },
    },
  },
}
