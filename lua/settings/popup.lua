local json_path = vim.fn.expand("~/.config/nvim/doc/tags.json")

-- Fungsi untuk membaca dan parse tags.json
local function load_tags_json()
	local file = io.open(json_path, "r")
	if not file then
		vim.notify("Error: File 'tags.json' tidak ditemukan di " .. json_path, vim.log.levels.ERROR)
		return {}
	end

	local content = file:read("*a")
	file:close()

	local ok, data = pcall(vim.fn.json_decode, content)
	if not ok or type(data) ~= "table" then
		vim.notify("Error: Gagal parsing JSON atau data bukan table di tags.json", vim.log.levels.ERROR)
		return {}
	end

	return data
end

-- Fungsi untuk mengambil semua tag dari tags.json
local function get_all_tags()
	local tags_data = load_tags_json()
	local tags = {}
	for _, entry in ipairs(tags_data) do
		if entry.tag then
			table.insert(tags, entry.tag)
		end
	end
	return tags
end

-- Fungsi untuk menemukan file berdasarkan tag dari tags.json
local function find_file_for_tag(tag_name)
	local tags_data = load_tags_json()
	for _, entry in ipairs(tags_data) do
		if entry.tag == tag_name then
			-- Return path file yang lengkap, misal file ada di doc/
			return vim.fn.expand("~/.config/nvim/doc/" .. entry.file)
		end
	end
	return nil
end

-- Fungsi menampilkan popup sama seperti sebelumnya
local function show_popup_from_file(file_path)
	local file = io.open(file_path, "r")
	if not file then
		vim.notify("Error: File tidak ditemukan: " .. file_path, vim.log.levels.ERROR)
		return
	end

	local content = {}
	for line in file:lines() do
		table.insert(content, line)
	end
	file:close()

	local buf = vim.api.nvim_create_buf(false, true)
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, content)

	local width = math.floor(vim.o.columns * 0.95)
	local height = math.floor(vim.o.lines * 0.88)
	local row = math.floor((vim.o.lines - height) / 2)
	local col = math.floor((vim.o.columns - width) / 2)

	local win = vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		row = row,
		col = col,
		width = width,
		height = height,
		border = "single",
		style = "minimal",
	})

	vim.api.nvim_set_current_win(win)
	vim.api.nvim_buf_set_keymap(buf, "n", "q", "<cmd>close<CR>", { nowait = true, noremap = true, silent = true })
end

-- Fungsi utama tampilkan popup dari tag
local function show_popup_for_tag(tag_name)
	local file_path = find_file_for_tag(tag_name)
	if not file_path then
		vim.notify("Error: Tag '" .. tag_name .. "' tidak ditemukan.", vim.log.levels.ERROR)
		return
	end
	show_popup_from_file(file_path)
end

-- Autocompletion untuk tags
local function tag_completion(arg_lead)
	local tags = get_all_tags()
	local matches = {}
	for _, tag in ipairs(tags) do
		if tag:match("^" .. vim.pesc(arg_lead)) then
			table.insert(matches, tag)
		end
	end
	return matches
end

-- Buat perintah :PopupTag
vim.api.nvim_create_user_command("PopupTag", function(opts)
	local tag_name = opts.args
	if tag_name == "" then
		vim.notify("Silakan masukkan nama tag.", vim.log.levels.WARN)
		return
	end
	show_popup_for_tag(tag_name)
end, {
	nargs = 1,
	complete = tag_completion,
})
