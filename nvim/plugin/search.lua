vim.pack.add({
	{
		src = "https://github.com/ibhagwan/fzf-lua"
	},
})

local function get_project_root()
	local clients = vim.lsp.get_clients({ bufnr = 0 })
	for _, client in ipairs(clients) do
		if client.config.root_dir then
			return client.config.root_dir
		end
	end

	local root = vim.fs.root(0, { ".git" })
	if root then
		return root
	end

	return vim.uv.cwd()
end

local fzf = require("fzf-lua")
fzf.setup {}

local modes = {
	{ name = "Files",   fn = fzf.files },
	{ name = "Types",   fn = fzf.lsp_live_workspace_symbols },
	{ name = "Symbols", fn = fzf.lsp_document_symbols },
	{ name = "Text",    fn = fzf.live_grep },
	{ name = "Actions", fn = fzf.commands },
}

local current_mode = 1
local last_query = ""
---@type string
local session_root = nil

local function open_search(reset, query)
	if reset then
		current_mode = 1
		if query then
			last_query = query
		else
			last_query = ""
		end
		session_root = get_project_root()
	else
		current_mode = (current_mode % #modes) + 1
	end

	local mode = modes[current_mode]
	mode.fn({
		cwd = session_root,
		query = last_query,
		prompt = string.format("[%s] ", mode.name),
		winopts = {
			title = string.format("%s (%s)", mode.name, vim.fn.fnamemodify(session_root, ":t")),
			title_pos = "center",
		},
		actions = {
			["ctrl-t"] = function(_, opts)
				last_query = opts.last_query or ""
				open_search(false)
			end,
		},
	})
end

vim.keymap.set("n", "<C-t>", function() open_search(true) end)
vim.keymap.set("v", "<C-t>", function() open_search(true, vim.fn.getregion(vim.fn.getpos ".", vim.fn.getpos "v")) end)
