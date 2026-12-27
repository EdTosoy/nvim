return {
	{
		"sammaji/markdown-preview.nvim",
		cmd = {
			"MarkdownPreview",
			"MarkdownPreviewStop",
			"MarkdownPreviewToggle",
		},
		ft = { "markdown" },
		keys = {
			{
				"<leader>mp",
				"<cmd>MarkdownPreviewToggle<cr>",
				ft = "markdown",
				desc = "Markdown preview",
			},
		},
		opts = {
			theme = "dark",
			auto_close = false,
			preview_options = {
				sync_scroll_type = "relative",
			},
		},
	},
}
