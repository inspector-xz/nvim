require("settings.keymaps")
require("settings.options")
require("lazy-setting.lazy")
require("settings.colours")
require("settings.popup")

-- Assuming this Lua script is loaded when a PHP file is opened
if vim.bo.filetype == "php" then
	vim.b.coc_root_patterns = { ".git", ".env", "composer.json", "artisan" }
end

-- Set highlight for LineNr
-- vim.cmd([[
--   hi LineNr term=bold cterm=bold ctermfg=2 guifg=#0BA54E
-- ]])

vim.api.nvim_create_autocmd("BufRead", {
	pattern = "*.blade.php",
	command = "set filetype=php",
})

-- vim.api.nvim_create_autocmd("BufReadPre", {
-- 	pattern = "*",
-- 	callback = function()
-- 		local max_file_size = 100 * 1024 -- 100 KB
-- 		local file_size = vim.fn.getfsize(vim.fn.expand("%"))
-- 		if file_size > max_file_size then
-- 			vim.cmd("TSBufDisable highlight") -- Nonaktifkan hanya highlight
-- 		end
-- 	end,
-- })

vim.cmd([[ helptags ~/.config/nvim/doc ]])
vim.opt.tags:append("~/.config/nvim/doc/tags")
