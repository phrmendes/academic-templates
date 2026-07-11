local dkjson = require("dkjson")

local M = {}

M.output = {
	token_macros = {},
	texio_log = {},
	tex_output = {},
}

M.token = {
	set_macro = function(name, value, _)
		M.output.token_macros[name] = value
	end,
}

M.texio = {
	write_nl = function(_, msg)
		table.insert(M.output.texio_log, msg)
	end,
}

M.tex = {
	sprint = function(s)
		table.insert(M.output.tex_output, s)
	end,
	print = function(s)
		table.insert(M.output.tex_output, s)
	end,
}

M.utilities = {
	json = { tolua = dkjson.decode },
}

return M
