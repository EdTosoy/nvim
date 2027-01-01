return {
	"echasnovski/mini.nvim",
	config = function()
		require("mini.ai").setup({ n_lines = 500 })
		require("mini.surround").setup()
		require("mini.pairs").setup()

		-- Movement
		require("mini.move").setup({
			mappings = {
				left = "<M-h>",
				right = "<M-l>",
				down = "<M-j>",
				up = "<M-k>",
				line_left = "<M-h>",
				line_right = "<M-l>",
				line_down = "<M-j>",
				line_up = "<M-k>",
			},
		})

		-- File explorer
		require("mini.files").setup({
			mappings = {
				go_in = "h",
				go_in_plus = "H",
				go_out = "l",
				go_out_plus = "L",
			},
			windows = {
				preview = true,
				width_preview = 50,
			},
			options = {
				use_as_default_explorer = true,
			},
			content = {
				filter = function()
					return true
				end,
			},
		})

		-- Right-to-left mini.files layout
		-- Parent directories on the right.
		-- Child directories on the left.
		-- Preview on the far left.
		local function set_minifiles_rtl()
			local state = MiniFiles.get_explorer_state()
			if not state or not state.windows then
				return
			end

			-- Map each branch path to its depth.
			local branch_depth = {}
			for i, path in ipairs(state.branch) do
				branch_depth[path] = i
			end

			local directories = {}
			local other_windows = {}

			-- Collect actual window configurations.
			for _, item in ipairs(state.windows) do
				local win_id = item.win_id

				if vim.api.nvim_win_is_valid(win_id) then
					local config = vim.api.nvim_win_get_config(win_id)
					local depth = branch_depth[item.path]

					local entry = {
						win_id = win_id,
						config = config,
						depth = depth,
					}

					if depth then
						table.insert(directories, entry)
					else
						table.insert(other_windows, entry)
					end
				end
			end

			-- Sort directories from root to deepest child.
			table.sort(directories, function(a, b)
				return a.depth < b.depth
			end)

			-- Start at the right edge of the editor.
			local right_edge = vim.o.columns - 2

			-- Place parents on the right and children on the left.
			for _, item in ipairs(directories) do
				local config = item.config

				config.col = right_edge - config.width

				vim.api.nvim_win_set_config(item.win_id, config)

				right_edge = config.col - 2
			end

			-- Place preview windows to the left of directory columns.
			for _, item in ipairs(other_windows) do
				local config = item.config

				config.col = right_edge - config.width

				vim.api.nvim_win_set_config(item.win_id, config)

				right_edge = config.col - 2
			end
		end

		vim.api.nvim_create_autocmd("User", {
			pattern = "MiniFilesWindowUpdate",
			desc = "Mirror mini.files layout from right to left",
			callback = set_minifiles_rtl,
		})

		-- File explorer keybindings
		vim.keymap.set("n", "<leader>.", function()
			local mf = require("mini.files")
			if not mf.close() then
				mf.open(vim.api.nvim_buf_get_name(0))
			end
		end, { desc = "File explorer (current file)" })

		vim.keymap.set("n", "<leader>E", function()
			local mf = require("mini.files")
			if not mf.close() then
				mf.open()
			end
		end, { desc = "File explorer (cwd)" })

		-- Statusline
		require("mini.statusline").setup({
			use_icons = vim.g.have_nerd_font,
		})

		-- Mode colors — GitHub Dark Dimmed palette
		local function set_mode_hl()
			vim.api.nvim_set_hl(0, "MiniStatuslineModeNormal", {
				bg = "#2d333b",
				fg = "#cdd9e5",
				bold = true,
			})
			vim.api.nvim_set_hl(0, "MiniStatuslineModeInsert", {
				bg = "#1f3325",
				fg = "#cdd9e5",
				bold = true,
			})
			vim.api.nvim_set_hl(0, "MiniStatuslineModeVisual", {
				bg = "#264466",
				fg = "#cdd9e5",
				bold = true,
			})
			vim.api.nvim_set_hl(0, "MiniStatuslineModeReplace", {
				bg = "#351515",
				fg = "#cdd9e5",
				bold = true,
			})
			vim.api.nvim_set_hl(0, "MiniStatuslineModeCommand", {
				bg = "#1c2128",
				fg = "#cdd9e5",
				bold = true,
			})
		end

		set_mode_hl()

		vim.api.nvim_create_autocmd("ColorScheme", {
			callback = set_mode_hl,
		})

		local mode_map = {
			["n"] = { label = "NORMAL", hl = "MiniStatuslineModeNormal" },
			["i"] = { label = "INSERT", hl = "MiniStatuslineModeInsert" },
			["v"] = { label = "VISUAL", hl = "MiniStatuslineModeVisual" },
			["V"] = { label = "V-LINE", hl = "MiniStatuslineModeVisual" },
			["\22"] = { label = "V-BLOCK", hl = "MiniStatuslineModeVisual" },
			["R"] = { label = "REPLACE", hl = "MiniStatuslineModeReplace" },
			["c"] = { label = "COMMAND", hl = "MiniStatuslineModeCommand" },
			["t"] = { label = "TERMINAL", hl = "MiniStatuslineModeInsert" },
		}

		MiniStatusline.config.content.active = function()
			local m = mode_map[vim.fn.mode()] or {
				label = vim.fn.mode(),
				hl = "MiniStatuslineModeNormal",
			}

			local git = MiniStatusline.section_git({ trunc_width = 75 })
			local diag = MiniStatusline.section_diagnostics({ trunc_width = 75 })
			local file = MiniStatusline.section_filename({ trunc_width = 140 })

			return MiniStatusline.combine_groups({
				{ hl = m.hl, strings = { m.label } },
				{ hl = "MiniStatuslineDevinfo", strings = { git } },
				"%<",
				{ hl = "MiniStatuslineFilename", strings = { file } },
				"%=",
				{ hl = "MiniStatuslineDevinfo", strings = { diag } },
				{ hl = m.hl, strings = { "%2l:%-2v" } },
			})
		end
	end,
}
