local ls = require("luasnip")
local utils = require("luasnip-latex-snippets.util.utils")
local ts_utils = require("luasnip-latex-snippets.util.ts_utils")
local in_math = ts_utils.in_mathzone
local in_text = ts_utils.in_text
local pipe, no_backslash = utils.pipe, utils.no_backslash
local in_math_no_backslash = pipe({ in_math, no_backslash })

-- Snippet creation methods
local function wrap_matching_pair(_, _)
	local win = vim.api.nvim_get_current_win()
	local buf = vim.api.nvim_get_current_buf()
	local orig_row, orig_col = unpack(vim.api.nvim_win_get_cursor(win))
	vim.api.nvim_win_set_cursor(win, { orig_row, orig_col })
	vim.cmd("normal %")
	local match_row, match_col = unpack(vim.api.nvim_win_get_cursor(win))
	if match_row ~= orig_row or match_col ~= orig_col then
		vim.api.nvim_buf_set_text(buf, match_row - 1, match_col, match_row - 1, match_col, { "{" })
	end
end

local function wrap_parenthesis_s(paren, postfix)
	return ls.snippet(
		{ trig = paren .. postfix, wordTrig = false },
		{
			ls.text_node(paren .. "}" .. postfix),
			ls.function_node(wrap_matching_pair, {}),
			ls.insert_node(0)
		}
	)
end

local function environment_s(env_name)
	return ls.parser.parse_snippet(
		{ trig = env_name, name = env_name .. " environment", condition = in_text, priority = 10 },
		"\\begin{" .. env_name .. "}\n\t${1:${TM_SELECTED_TEXT}}\n\\end{" .. env_name .. "}$0"
	)
end

local function named_environment_s(env_name)
	return ls.parser.parse_snippet(
		{ trig = env_name, name = env_name .. " environment", condition = in_text, priority = 10 },
		"\\begin{" .. env_name .. "}[$2]\n\t${1:${TM_SELECTED_TEXT}}\n\\end{" .. env_name .. "}$0"
	)
end

local function greek_letter_s(key, name)
	local upper_name = (name:gsub("^%l", string.upper))
	return {
		ls.parser.parse_snippet(
			{ trig = "." .. key, name = name, condition = in_math, priority = 10 },
			"\\" .. name
		),
		ls.parser.parse_snippet(
			{ trig = "." .. string.upper(key), name = upper_name, condition = in_math, priority = 10 },
			"\\" .. upper_name
		)
	}
end

-- Auto-snippets, snippets that cannot be chosen from a menu, instead being executed instantly.
ls.add_snippets("tex", {
	ls.parser.parse_snippet(
		{ trig = "mk", name = "Math inline mode", condition = in_text, priority = 10 },
		"$${1:${TM_SELECTED_TEXT}}$$0"
	),
	ls.parser.parse_snippet(
		{ trig = "$", name = "Math inline mode", condition = in_text, priority = 10 },
		"$${1:${TM_SELECTED_TEXT}}$$0"
	),
	ls.parser.parse_snippet(
		{ trig = "dm", name = "Block Math", condition = in_text, priority = 11 },
		"\\[\n\t${1:${TM_SELECTED_TEXT}}\n\\]$0"
	),
	ls.parser.parse_snippet(
		{ trig = "bold", name = "bold text", condition = in_text, priority = 10 },
		"\\textbf{${1:${TM_SELECTED_TEXT}}}$0"
	),
	ls.parser.parse_snippet(
		{ trig = "italic", name = "italic text", condition = in_text, priority = 10 },
		"\\textit{${1:${TM_SELECTED_TEXT}}}$0"
	),
	ls.parser.parse_snippet(
		{ trig = "pow", name = "expression powered by", condition = in_math, priority = 10 },
		"{(${1:${TM_SELECTED_TEXT}})}^${2:2}$0"
	),
	ls.parser.parse_snippet(
		{ trig = "sum", name = "summation", condition = in_math_no_backslash, priority = 10 },
		"\\sum_{${1:${TM_SELECTED_TEXT}}}^${2:\\infty} $0"
	),
	ls.parser.parse_snippet(
		{ trig = "int", name = "integral", condition = in_math_no_backslash, priority = 11 },
		"\\int_{${1:-\\infty}}^{${2:\\infty}} ${0:${TM_SELECTED_TEXT}}"
	),
	ls.parser.parse_snippet(
		{ trig = "set", name = "bounded set notation", condition = in_math_no_backslash, priority = 10 },
		"{\\{ ${1:${TM_SELECTED_TEXT}} \\\\}}$0"
	),
	ls.parser.parse_snippet(
		{ trig = "seq", name = "sequence notation", condition = in_math_no_backslash, priority = 10 },
		"{(${1:${TM_SELECTED_TEXT}})}_{${2:n = 1}}^{${3:\\infty}}$0"
	),
	ls.parser.parse_snippet(
		{ trig = "ovs", name = "element overset", condition = in_math, priority = 10 },
		"\\overset{${1:${TM_SELECTED_TEXT}}}{${2:=}} $0"
	),
	ls.parser.parse_snippet(
		{ trig = "se ", name = "⊆", condition = in_math, priority = 10 },
		"\\subseteq $0"
	),
	ls.parser.parse_snippet(
		{ trig = "sne ", name = "⊈", condition = in_math, priority = 10 },
		"\\subsetneq $0"
	),
	ls.parser.parse_snippet(
		{ trig = "ss ", name = "⊂", condition = in_math, priority = 10 },
		"\\subset $0"
	),
	ls.parser.parse_snippet(
		{ trig = "tri ", name = "◁", condition = in_math, priority = 10 },
		"\\triangleleft $0"
	),
	ls.parser.parse_snippet(
		{ trig = "triq ", name = "◁", condition = in_math, priority = 10 },
		"\\trianglelefteq $0"
	),
	ls.parser.parse_snippet(
		{ trig = "in ", name = "∈", condition = in_math, priority = 10 },
		"\\in $0"
	),
	ls.parser.parse_snippet(
		{ trig = "nin", name = "∉", condition = in_math, priority = 10 },
		"\\notin $0"
	),
	ls.parser.parse_snippet(
		{ trig = "|=", name = "⊨", condition = in_math, priority = 10 },
		"\\models$0"
	),
	ls.parser.parse_snippet(
		{ trig = "o**", name = "⊗", condition = in_math, priority = 100 },
		"\\otimes$0"
	),
	ls.parser.parse_snippet(
		{ trig = "o* ", name = "⊗ ", condition = in_math, priority = 100 },
		"\\otimes $0"
	),
	ls.parser.parse_snippet(
		{ trig = "o++", name = "⊕", condition = in_math, priority = 100 },
		"\\oplus$0"
	),
	ls.parser.parse_snippet(
		{ trig = "o+ ", name = "⊕ ", condition = in_math, priority = 100 },
		"\\oplus $0"
	),
	ls.parser.parse_snippet(
		{ trig = "|-", name = "⊢", condition = in_math, priority = 10 },
		"\\vdash$0"
	),
	ls.parser.parse_snippet(
		{ trig = "...", name = "...", condition = in_math, priority = 101 },
		"\\ldots$0"
	),
	ls.parser.parse_snippet(
		{ trig = ",,,", name = ", ...,", condition = in_math_no_backslash, wordTrig = false, priority = 10 },
		", \\ldots, $0"
	),
	ls.parser.parse_snippet(
		{ trig = "+++", name = "+ ... +", condition = in_math_no_backslash, priority = 10 },
		"+ \\cdots + $0"
	),
	ls.parser.parse_snippet(
		{ trig = "^^", name = "superscript", wordTrig = false, priority = 10 },
		"^{${1:-1}}$0"
	),
	ls.parser.parse_snippet(
		{ trig = "__", name = "subscript", wordTrig = false, priority = 9 },
		"_{${1}}$0"
	),
	ls.parser.parse_snippet(
		{ trig = "000", name = "empty set", condition = in_math, priority = 11 },
		"\\varnothing$0"
	),
	ls.parser.parse_snippet(
		{ trig = "opn", name = "operator name command", condition = in_math, priority = 10 },
		"\\operatorname{${1:${TM_SELECTED_TEXT}}}$0"
	),
	ls.snippet(
		{
			trig = "(%a+)opn",
			name = "operatoname notation for text",
			wordTrig = false,
			condition = in_math_no_backslash,
			regTrig = true,
			priority = 101
		},
		ls.function_node(function(_, snip)
			return string.format("\\operatorname{%s}", snip.captures[1])
		end, {})
	),
	ls.parser.parse_snippet(
		{ trig = "sq", name = "square root", condition = in_math_no_backslash, priority = 11 },
		"\\sqrt{${1:${TM_SELECTED_TEXT}}}$0"
	),
	ls.parser.parse_snippet(
		{ trig = "tild", name = "tilde over text", condition = in_math_no_backslash, priority = 10 },
		"\\tilde{${1:${TM_SELECTED_TEXT}}}$0"
	),
	ls.snippet(
		{
			trig = "(%a+)tild",
			name = "tilde notation over text",
			wordTrig = false,
			condition = in_math_no_backslash,
			regTrig = true,
			priority = 101
		},
		ls.function_node(function(_, snip)
			return string.format("\\tilde{%s}", snip.captures[1])
		end, {})
	),
	ls.parser.parse_snippet(
		{ trig = "bar", name = "bar notation over text", condition = in_math_no_backslash, priority = 11 },
		"\\bar{${1:${TM_SELECTED_TEXT}}}$0"
	),
	ls.snippet(
		{
			trig = "(%a+)bar",
			name = "bar notation over text",
			wordTrig = false,
			condition = in_math_no_backslash,
			regTrig = true,
			priority = 101
		},
		ls.function_node(function(_, snip)
			return string.format("\\bar{%s}", snip.captures[1])
		end, {})
	),
	ls.parser.parse_snippet(
		{ trig = "ovl", name = "overline over text", condition = in_math_no_backslash, priority = 10 },
		"\\overline{${1:${TM_SELECTED_TEXT}}}$0"
	),
	ls.snippet(
		{
			trig = "(%a+)ovl",
			name = "overline notation over text",
			wordTrig = false,
			condition = in_math_no_backslash,
			regTrig = true,
			priority = 101
		},
		ls.function_node(function(_, snip)
			return string.format("\\overline{%s}", snip.captures[1])
		end, {})
	),
	ls.parser.parse_snippet(
		{ trig = "unl", name = "underline under text", condition = in_math_no_backslash, priority = 10 },
		"\\underline{${1:${TM_SELECTED_TEXT}}}$0"
	),
	wrap_parenthesis_s(')', '^'),
	wrap_parenthesis_s(')', '_'),
	wrap_parenthesis_s('\\}', '^'),
	wrap_parenthesis_s('\\}', '_'),
	wrap_parenthesis_s(']', '^'),
	wrap_parenthesis_s(']', '_'),
	wrap_parenthesis_s('\\rangle', '^'),
	unpack(vim.iter({
		-- Greek letters
		greek_letter_s('a', 'alpha'),
		greek_letter_s('b', 'beta'),
		greek_letter_s('g', 'gamma'),
		greek_letter_s('d', 'delta'),
		greek_letter_s('e', 'epsilon'),
		greek_letter_s('z', 'zeta'),
		greek_letter_s('h', 'eta'),
		greek_letter_s('y', 'theta'),
		greek_letter_s('i', 'iota'),
		greek_letter_s('k', 'kappa'),
		greek_letter_s('l', 'lambda'),
		greek_letter_s('m', 'mu'),
		greek_letter_s('n', 'nu'),
		greek_letter_s('x', 'xi'),
		greek_letter_s('p', 'pi'),
		greek_letter_s('r', 'rho'),
		greek_letter_s('s', 'sigma'),
		greek_letter_s('t', 'tau'),
		greek_letter_s('f', 'phi'),
		greek_letter_s('c', 'chi'),
		greek_letter_s('o', 'omega'),
		greek_letter_s('v', 'psi')
---@diagnostic disable-next-line: undefined-field
	}):flatten():totable())
}, {
	type = "autosnippets",
})

-- Manual snippets, i.e. snippets that can be chosen from menu
ls.add_snippets("tex", {
	environment_s('example'),
	environment_s('remark'),
	environment_s('proposition'),
	environment_s('corollary'),
	environment_s('proof'),
	environment_s('solution'),
	environment_s('exercise'),
	environment_s('notation'),
	environment_s('lemma'),
	environment_s('enumerate'),
	named_environment_s('theorem'),
	named_environment_s('definition'),
	ls.parser.parse_snippet(
		{ trig = "xrightarrow", name = "Arrow annotated with text", condition = in_math, priority = 10 },
		"\\xrightarrow{${1:${TM_SELECTED_TEXT}}} $0"
	)
}, {
	type = "snippets",
})
