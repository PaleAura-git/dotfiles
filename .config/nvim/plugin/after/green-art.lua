local colors_file = vim.fn.expand("~/.local/state/omarchy/current/theme/colors.toml")

local function theme_green()
	local ok, lines = pcall(vim.fn.readfile, colors_file)
	if not ok then
		return nil
	end
	for _, line in ipairs(lines) do
		local value = line:match('^green%s*=%s*"(#%x+)"')
		if value then
			return value
		end
	end
	return vim.g.terminal_color_2
end

local function apply()
	local green = theme_green()
	if green then
		vim.api.nvim_set_hl(0, "SnacksDashboardHeader", { fg = green })
	end
end

apply()
vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("GreenArt", { clear = true }),
	callback = function()
		vim.schedule(apply)
	end,
})
