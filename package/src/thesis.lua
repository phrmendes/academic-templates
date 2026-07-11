--- AcademicTemplates/thesis.lua — thesis metadata and acronyms management.
--- @classmod AcademicTemplates.thesis

AcademicTemplates = {}
AcademicTemplates.thesis = {}

local json = utilities.json
local t = AcademicTemplates.thesis

---@private
t.data = {}

---@private
t.acronyms = {}

--- Parse a JSON object string.
---@param str  string
---@return table<string,string>
local function parse_kv(str)
	return json.tolua(str) or {}
end

--- Parse key=value string and set Lua state and TeX macros.
--- Accepts: university, faculty, program, degree, title, author, advisor,
--- city, date, description, logo.
---@param kv_string string e.g. {"university":"UFABC","title":"My Thesis"}
function t.set_thesis(kv_string)
	local data = parse_kv(kv_string)
	t.data = data

	for _, key in ipairs({
		"abstracttitle",
		"acronymstitle",
		"advisor",
		"advisorprefix",
		"approvaltext",
		"author",
		"city",
		"date",
		"degree",
		"description",
		"faculty",
		"logo",
		"ordernumber",
		"program",
		"thankstitle",
		"title",
		"university",
	}) do
		token.set_macro("tplate" .. key, data[key] or "", "global")
	end

	if not data.title or data.title == "" then
		texio.write_nl("log", "WARNING: thesis: missing required key: title")
	end

	if not data.author or data.author == "" then
		texio.write_nl("log", "WARNING: thesis: missing required key: author")
	end
end

--- Register an abbreviation for the acronyms list.
---@param abbr  string
---@param desc  string
function t.add_acronym(abbr, desc)
	t.acronyms[#t.acronyms + 1] = { abbr = abbr, desc = desc }
end

--- Print the accumulated acronyms as a formatted LaTeX list.
function t.print_acronyms()
	if #t.acronyms == 0 then
		return
	end

	local title = t.data.acronymstitle or "Lista de Abreviaturas e Siglas"

	local parts = {
		"\\phantomsection",
		"\\addcontentsline{toc}{section}{" .. title .. "}",
		"\\section*{" .. title .. "}",
	}

	for _, entry in ipairs(t.acronyms) do
		parts[#parts + 1] = "\\noindent\\textbf{" .. entry.abbr .. "}: " .. entry.desc .. "\\\\[0.3cm]"
	end

	tex.sprint(table.concat(parts))
end

--- Retrieve a stored metadata key.
---@param key string
---@return string|nil
function t.get(key)
	return t.data[key]
end

--- Pages module — TeX output functions for pre-textual pages.
---
---@class AcademicTemplates.thesis.pages
t.pages = {}

--- Cover page.
function t.pages.cover()
	tex.sprint(table.concat({
		[=[\thispagestyle{plain}\centering\fontfamily{cmss}\selectfont]=],
		[=[\tplatelogoOrempty\\\vspace{0.5cm}]=],
		[=[\large\tplateuniversity\\\tplatefaculty\\\tplateprogram\vfill]=],
		[=[\LARGE\textbf{\tplatetitle}\vfill]=],
		[=[\large\textbf{\tplateauthor}\vfill]=],
		[=[\begin{center}\textbf{Número de ordem: \tplateordernumber}\\\textbf{\tplatecity, \tplatedate}\end{center}]=],
		[=[\thesisJump]=],
	}))
end

--- Catalog page.
function t.pages.catalog()
	tex.sprint(table.concat({
		[=[\thispagestyle{plain}\centering\tplateauthor\vfill]=],
		[=[\fontfamily{cmss}\selectfont\large\textbf{\tplatetitle}\vfill]=],
		[=[\fontfamily{lmr}\selectfont\begin{adjustwidth}{10cm}{0cm}\tplatedescription\end{adjustwidth}\vfill]=],
		[=[\begin{center}\tplateuniversity\\\tplatefaculty\\\tplateprogram\\\vspace{0.5cm}]=],
		[=[Orientador: \tplateadvisorprefix{} \tplateadvisor\\\vspace{0.5cm}]=],
		[=[\tplatecity, \tplatedate\end{center}\thesisJump]=],
	}))
end

--- Signatures page.
---@param committee_json string JSON array of {name, role} objects.
function t.pages.signatures(committee_json)
	local committee = utilities.json.tolua(committee_json)
	local parts = {
		[=[\thispagestyle{plain}\centering\tplateauthor\vfill]=],
		[=[\fontfamily{cmss}\selectfont\large\textbf{\tplatetitle}\vfill]=],
		[=[\fontfamily{lmr}\selectfont\begin{adjustwidth}{10cm}{0cm}\tplatedescription\end{adjustwidth}\vfill]=],
		[=[{\justifying\tplateapprovaltext. \tplatecity, \tplatedate:}\vfill\begin{center}]=],
	}

	if not committee then
		parts[#parts + 1] = [=[\end{center}\thesisJump]=]
		tex.sprint(table.concat(parts))
		return
	end

	for _, m in ipairs(committee) do
		parts[#parts + 1] = [=[\rule{6.5cm}{0.1mm}\par{}\textbf{]=] .. (m.name or "") .. [=[}\par{}]=]
		parts[#parts + 1] = (m.role or "") .. [=[\par{}\vspace{0.5cm}]=]
	end

	parts[#parts + 1] = [=[\end{center}\thesisJump]=]
	tex.sprint(table.concat(parts))
end

--- Abstract page (language-agnostic — titles come from \setthesis).
---@param keywords string
---@param text     string
function t.pages.abstract(lang, keywords, text)
	tex.sprint(table.concat({
		[=[\newpage\thesisAbstractTitle{\tplateabstracttitle}]=],
		[=[\begin{adjustwidth}{1cm}{1cm}\normalsize\singlespacing]=],
		[=[\nid ]=] .. (text or [=[\lipsum[1]]=]),
		[=[\par\vspace{0.5cm}\nid\textbf{]=] .. ((lang == "en") and "Keywords: " or "Palavras-chave: ") .. [=[}]=] .. (keywords or "Lorem"),
		[=[\end{adjustwidth}\oneHalfIndent\thesisJump]=],
	}))
end

--- Thanks/acknowledgments page.
---@param text string
function t.pages.thanks(text)
	tex.sprint(table.concat({
		[=[\newpage\thesisAbstractTitle{\tplatethankstitle}]=],
		[=[\begin{adjustwidth}{1cm}{1cm}\normalsize\singlespacing]=],
		[=[\nid ]=] .. (text or [=[\lipsum[1]]=]),
		[=[\end{adjustwidth}\oneHalfIndent\thesisJump]=],
	}))
end

--- List of figures, tables, and table of contents.
function t.pages.lists()
	tex.sprint(table.concat({
		[=[\listoffigures\thesisJump\listoftables\thesisJump\tableofcontents]=],
		[=[\thesisJump\pagenumbering{arabic}\justifying\oneHalfIndent\onehalfspacing]=],
	}))
end

--- TeX entry point — reads JSON from token stream.
function t.scan_set_thesis()
	t.set_thesis(token.scan_string())
	tex.sprint("\\thesisSettings")
end

--- TeX entry point — reads two brace groups from token stream.
function t.scanThesisAcronym()
	t.add_acronym(token.scan_string(), token.scan_string())
end

--- TeX entry point — reads committee JSON from token stream.
function t.scanThesisSignatures()
	t.pages.signatures(token.scan_string())
end

--- TeX entry point — reads keywords and text from token stream.
function t.scanThesisAbstract()
	t.pages.abstract(token.scan_string(), token.scan_string())
end

--- TeX entry point — reads acknowledgment text from token stream.
function t.scanThesisThanks()
	t.pages.thanks(token.scan_string())
end
