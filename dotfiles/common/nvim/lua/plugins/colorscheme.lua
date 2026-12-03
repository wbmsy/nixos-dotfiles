-- WezTerm の黒透過背景・Starship（TokyoNight/Nord 系配色）と雰囲気を合わせる
-- 編集領域・サイドバー・フローティングウィンドウは透過し、ステータスライン背景は暗色帯を残す
return {
  {
    "folke/tokyonight.nvim",
    opts = {
      style = "night",
      transparent = true,
      styles = {
        sidebars = "transparent",
        floats = "transparent",
      },
    },
  },
}
