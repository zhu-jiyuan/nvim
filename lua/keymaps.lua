local map = vim.keymap.set
local Helper = require("helper")

local opt = { noremap = true, silent = true }

map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]])
map("i", "<C-c>", "<ESC>")

-- Built-in multicursor (:h multicursor). Q toggles a cursor, {Visual}Q one per line, zq* every match.
local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")
map("n", "<C-M-j>", "1Qj", { desc = "Add cursor, move down" })
map("n", "<C-M-k>", "1Qk", { desc = "Add cursor, move up" })
map("n", "<C-M-n>", "1Q*", { desc = "Add cursor, jump to next match" })
map("n", "<C-M-p>", "1Q#", { desc = "Add cursor, jump to previous match" })

-- CTRL-L (the built-in way to clear cursors) belongs to vim-tmux-navigator here.
map("n", "<Esc>", function()
	if #vim.api.nvim_buf_get_extmarks(0, mc_ns, 0, -1, { limit = 1 }) > 0 then
		vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
	else
		vim.cmd("noh")
		vim.lsp.buf.clear_references()
	end
end, { desc = "Clear cursors or highlights" })

map("n", "j", [[v:count ? 'j' : 'gj']], { noremap = true, expr = true })
map("n", "k", [[v:count ? 'k' : 'gk']], { noremap = true, expr = true })
map("v", "J", ":m '>+1<CR>gv=gv")
map("v", "K", ":m '<-2<CR>gv=gv")

map("n", "J", "mzJ`z")

map("n", " ", "<NOP>", opt)

map("n", "<M-z>", Helper.change_window_wrap, opt)

map("n", "<leader>u", function()
	vim.cmd.packadd("nvim.undotree")
	require("undotree").open()
end, { desc = "Undotree" })

local function smart_jump(is_next)
	local trouble = require("trouble")
	if trouble.is_open() then
		if is_next then
			trouble.next({ skip_groups = true, jump = true })
		else
			trouble.prev({ skip_groups = true, jump = true })
		end
	else
		local cmd = is_next and vim.cmd.cnext or vim.cmd.cprev
		local ok, err = pcall(cmd)
		if not ok then
			vim.notify(err, vim.log.levels.ERROR)
		end
	end
end

map("n", "<M-n>", function()
	smart_jump(true)
end, { noremap = true, silent = true, desc = "Next quickfix/loclist" })
map("n", "<M-p>", function()
	smart_jump(false)
end, { noremap = true, silent = true, desc = "Prev quickfix/loclist" })

map("x", "<leader>p", [["_dP]])
map({ "n", "v" }, "<leader>d", '"_d')

-- emacs insert mode
map("i", "<C-a>", "<Home>", opt)
map("c", "<C-a>", "<Home>", { silent = false, noremap = true })

map("i", "<C-e>", "<End>", opt)

map({ "i", "c" }, "<C-f>", "<Right>", opt)
map({ "i", "c" }, "<C-b>", "<Left>", opt)
map({ "i", "c" }, "<C-n>", "<Down>", opt)
map({ "i", "c" }, "<C-p>", "<Up>", opt)
map({ "i", "c" }, "<C-d>", "<Del>", opt)
