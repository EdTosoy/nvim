return {
	"projekt0n/github-nvim-theme",
	priority = 1000,
	config = function()
		require("github-theme").setup({
			options = {
				compile_path = vim.fn.stdpath("cache") .. "/github-theme",
				compile_file_suffix = "_compiled",
				hide_end_of_buffer = true,
				transparent = true,
				terminal_colors = true,
				dim_inactive = false,
				styles = {
					comments = "italic",
					keywords = "italic",
					functions = "NONE",
					variables = "NONE",
				},
			},
		})
		vim.cmd.colorscheme("github_dark_dimmed")
		vim.api.nvim_set_hl(0, "Visual", { bg = "#264466", fg = "#e6edf3" })
		vim.api.nvim_set_hl(0, "LspReferenceRead", { bg = "NONE" })
	end,
}
