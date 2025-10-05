return {
	"nvim-telescope/telescope.nvim",
	branch = "0.1.x",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-tree/nvim-web-devicons",
		"folke/todo-comments.nvim",
	},
	config = function()
		local function load_ignore_patterns()
			local json_file = "nvim.json"
			local cwd = vim.loop.cwd() or "."
			local path = cwd .. "/" .. json_file

			local file = io.open(path, "r")
			if not file then
				return {}
			end

			local content = file:read("*a")
			file:close()

			local ok, decoded = pcall(vim.fn.json_decode, content)
			if not ok or not decoded then
				return {}
			end

			local patterns = decoded.nvim and decoded.nvim.telescope and decoded.nvim.telescope.ignore
			if type(patterns) == "table" then
				return patterns
			end

			return {}
		end

		-- 🔧 Buat perintah fd dengan pola exclude dari JSON
		local function build_fd_command()
			local cmd = { "fd", "--type", "f", "--hidden", "--strip-cwd-prefix" }
			for _, pattern in ipairs(load_ignore_patterns()) do
				table.insert(cmd, "--exclude")
				table.insert(cmd, pattern)
			end
			return cmd
		end

		local telescope = require("telescope")
		local actions = require("telescope.actions")

		telescope.setup({
			defaults = {
				path_display = { "absolute", "truncate" },
				mappings = {
					i = {
						["<C-k>"] = actions.move_selection_previous,
						["<C-j>"] = actions.move_selection_next,
					},
				},
			},
			pickers = {
				find_files = {
					find_command = build_fd_command(), -- ✅ Panggil fungsi di sini!
				},
			},
		})
	end,
}
