---@param str  string
---@return table<string,string>
local function parse_kv(str)
	local result = {}
	for key, value in str:gmatch(",?%s*([%w_]+)%s*=%s*{(.-)}") do
		result[key] = value
	end
	return result
end
