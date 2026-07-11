package.path = "./tests/?.lua;" .. package.path

local helper = require("helpers")

_G.token = helper.token
_G.texio = helper.texio
_G.tex = helper.tex
_G.utilities = helper.utilities
_G.kpse = {
	find_file = function(name)
		if name == "src/thesis/init.lua" then
			return "package/src/thesis/init.lua"
		end
		-- "src/thesis/pages/init.lua" → "package/src/thesis/pages.lua"
		local sub = name:match("src/thesis/(.+)/init%.lua$")
		if sub then
			return "package/src/thesis/" .. sub .. ".lua"
		end
		return nil
	end,
}

dofile("package/src/thesis.lua")

local assert = require("luassert")
local output = helper.output

describe("AcademicTemplates.thesis", function()
	local t = AcademicTemplates.thesis

	before_each(function()
		t.data = {}
		t.acronyms = {}

		for k in pairs(output.token_macros) do
			output.token_macros[k] = nil
		end

		for i in ipairs(output.texio_log) do
			output.texio_log[i] = nil
		end

		for i in ipairs(output.tex_output) do
			output.tex_output[i] = nil
		end
	end)

	describe("set_thesis", function()
		it("parses valid JSON and sets TeX macros", function()
			t.set_thesis([[
				{"university":"UFABC","title":"My Thesis","author":"Me",
				 "city":"SP","logo":"images/logo.png","program":"CS",
				 "faculty":"Eng","degree":"BSc","date":"2024",
				 "advisor":"Prof","description":"A thesis about LuaTeX"}
			]])

			assert.same("UFABC", output.token_macros["tplateuniversity"])
			assert.same("My Thesis", output.token_macros["tplatetitle"])
			assert.same("Me", output.token_macros["tplateauthor"])
			assert.same("SP", output.token_macros["tplatecity"])
			assert.same("images/logo.png", output.token_macros["tplatelogo"])
		end)

		it("warns when title is missing", function()
			t.set_thesis('{"author":"Me"}')
			assert.truthy(table.concat(output.texio_log):find("missing required key: title") ~= nil)
		end)

		it("warns when author is missing", function()
			t.set_thesis('{"title":"T"}')
			assert.truthy(table.concat(output.texio_log):find("missing required key: author") ~= nil)
		end)

		it("sets empty string for missing keys", function()
			t.set_thesis('{"title":"T"}')
			assert.same("", output.token_macros["tplateuniversity"] or "")
		end)

		it("does not warn when both title and author are present", function()
			t.set_thesis('{"title":"T","author":"A"}')
			assert.same(0, #output.texio_log)
		end)
	end)

	describe("add_acronym", function()
		it("accumulates entries", function()
			t.add_acronym("ABNT", "Associacao Brasileira de Normas Tecnicas")
			t.add_acronym("TCC", "Trabalho de Conclusao de Curso")
			assert.same(2, #t.acronyms)
			assert.same("ABNT", t.acronyms[1].abbr)
			assert.same("TCC", t.acronyms[2].abbr)
		end)
	end)

	describe("print_acronyms", function()
		it("outputs nothing when empty", function()
			t.print_acronyms()
			assert.same(0, #output.tex_output)
		end)

		it("outputs formatted list when entries exist", function()
			t.add_acronym("ABNT", "Associacao Brasileira")
			t.print_acronyms()
			local out = table.concat(output.tex_output)
			assert.truthy(out:find("Lista de Abreviaturas e Siglas") ~= nil)
			assert.truthy(out:find("\\textbf{ABNT}") ~= nil)
		end)
	end)

	describe("get", function()
		it("retrieves stored metadata", function()
			t.set_thesis('{"title":"My Title","author":"Auto"}')
			assert.same("My Title", t.get("title"))
			assert.same("Auto", t.get("author"))
		end)

		it("returns nil for missing keys", function()
			t.set_thesis('{"title":"T"}')
			assert.falsy(t.get("university"))
		end)
	end)

	describe("data and acronyms tables", function()
		it("exist as private tables", function()
			assert.truthy(type(t.data) == "table")
			assert.truthy(type(t.acronyms) == "table")
		end)
	end)
end)
