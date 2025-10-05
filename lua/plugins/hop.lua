return {
	"phaazon/hop.nvim",
	event = "VeryLazy",
	branch = "v2", -- optional but strongly recommended
	config = function()
		local hop = require("hop")
		hop.setup({
			keys = "etovxqpdygfblzhckisuran", -- Default keys for a balanced layout
		})

		-- Mapping hop word to use characters from the line as jump keys
		vim.keymap.set("n", "<leader>f", function()
			hop.hint_words({
				keys = "etovxqpdygfblzhckisuran",
				current_line_only = true,
			})
		end, { desc = "Hop with word characters as jump keys" })
	end,
}
