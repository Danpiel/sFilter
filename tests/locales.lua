-- The translations (Locales.lua): every language has the same texts, with the same %s and %d in the
-- same order, and no text the addon doesn't use. Run from the addon's folder: lua5.1 tests/locales.lua
local LOCALES = { "ruRU", "deDE", "frFR" }

local function Load(locale)
	local ns, own = {}, {}
	GetLocale = function() return locale end
	assert(loadfile("Locales.lua"))("addon", ns)
	for key, value in pairs(ns.L) do own[key] = value end
	return own
end

local function Formats(text)
	local list = {}
	for spec in text:gsub("%%%%", ""):gmatch("%%[%d%.%$]*%a") do list[#list + 1] = spec end
	return table.concat(list, " ")
end

local source = {}
for line in io.lines((assert(io.popen("ls *.toc"):read("*l")))) do
	line = line:gsub("%s+$", "")
	if line:match("^[^#].*%.lua$") and line ~= "Locales.lua" then
		source[#source + 1] = assert(io.open((line:gsub("\\", "/")))):read("*a")
	end
end
source = table.concat(source, "\n")

local english, texts, failed, count = Load("enUS"), {}, 0, 0
local function Fail(...)
	failed = failed + 1
	print("FAIL", string.format(...))
end
for _, locale in ipairs(LOCALES) do texts[locale] = Load(locale) end
for key in pairs(texts.ruRU) do
	count = count + 1
	-- (a key as the code writes it: its quotes and line breaks escaped)
	local written = key:gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("\n", "\\n")
	if not source:find(written, 1, true) then Fail("not used in the code: %s", key) end
end
for _, locale in ipairs(LOCALES) do
	for key, value in pairs(texts[locale]) do
		if texts.ruRU[key] == nil then Fail("%s has a text ruRU lacks: %s", locale, key) end
		if type(value) ~= "string" or value == "" then Fail("%s: empty: %s", locale, key)
		elseif Formats(value) ~= Formats(english[key] or key) then
			Fail("%s: other %%s or %%d than in English: %s", locale, key)
		end
	end
	for key in pairs(texts.ruRU) do
		if texts[locale][key] == nil then Fail("%s lacks: %s", locale, key) end
		if english[key] and locale ~= "enUS" and texts[locale][key] == english[key] then Fail("%s: still English: %s", locale, key) end
	end
end
-- (every L["..."] of the code has a translation)
for key in source:gmatch('L%["(.-[^\\])"%]') do
	key = key:gsub('\\"', '"'):gsub("\\n", "\n")
	if texts.ruRU[key] == nil and not english[key] then Fail("no translation: %s", key) end
end
print(string.format("RESULT locales texts=%d failed=%d", count, failed))
os.exit(failed == 0 and 0 or 1)
