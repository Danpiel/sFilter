-- LibDanpielUI 2.0: one settings window for Danpiel's addons (/daddons), in EllesmereUI's look:
-- its dark warm panels, borders and text in white at partial alpha, its accent (the live one when
-- EllesmereUI is loaded, else its default for the client) and square switches.
--
-- Each addon embeds this file (sync.py keeps the copies equal). The newest copy loaded runs; the
-- tables addons keep (style, accent) are filled in place, so a copy loaded later updates them.
--
--   UI:Register(name, title, build[, opts])  build(host) runs on every visit: make the widgets
--                                            once, update them after. opts: icon (a file under
--                                            Interface\Icons), subtitle, width and height (a page
--                                            laid out for its own size; without them host fills
--                                            the page). The window's size is the same on every page
--   UI:Menu([name])                          opens the window (at name's page)
--   UI:Section(parent, text)                 a section's title over a hairline
--   UI:Switch(parent, title, get, set)       a row with a switch at its right end
--   UI:Setting(parent[, height])             the bare row: row:Display(on[, value]), SetStripe(i)
--   UI:Choice(parent, title, options, get, set)  cards with a preview to pick one of
--   UI:Edit(parent, title, get, set[, width])  a row with a text box at its right end
--   UI:Button(parent, text, width, onClick)  a flat button
--   UI:Tabs(parent, items, onSelect)         a row of tabs (tabs:Select(key), tabs.frame)
--   UI:Rows(host, items[, note])             a page of rows (items: title, on or value, run)
--   UI.Text(en, ru[, de, fr])                the text for the game's language, English without one
--   UI:Font(region, size[, flags, path, cyrillic])  a text's or an edit box's font with every alphabet's
--                                            letters: names in Russian on an English client too
--   UI:FontObject(size, r, g, b, a[, flags, path])  the same as a font object, for a button's label
--   UI:FontLoads(path)                       whether the game has read a font file
--
-- The window comes back where it was left when an addon's .toc has LibDanpielUIDB among its
-- ## SavedVariables (every addon may: the newest place counts).
local _, ns = ...
-- (LibForeverUI before the rename: an addon still carrying a copy of that name finds the same table, so the
-- window stays one, and that older copy steps aside for this one)
local UI = _G.LibDanpielUI_1 or _G.LibForeverUI_1 or {}
_G.LibDanpielUI_1 = UI
_G.LibForeverUI_1 = UI
ns.DanpielUI = UI
local MINOR = 7
if (UI.minor or 0) >= MINOR then return end
UI.minor = MINOR
UI.actions = UI.actions or {}

local LANGUAGE = ({ ruRU = 1, deDE = 2, frFR = 3 })[GetLocale()]
local function T(en, ...)
	return LANGUAGE and (select(LANGUAGE, ...)) or en
end
UI.Text = T

------------------------------------------------------------------------
-- Colours: EllesmereUI's STYLE (EllesmereUI.lua), as { r, g, b, a }
------------------------------------------------------------------------

local style = type(UI.style) == "table" and UI.style or {}
UI.style = style
local function Set(key, r, g, b, a)
	local c = style[key]
	if type(c) ~= "table" then
		c = {}
		style[key] = c
	end
	c[1], c[2], c[3], c[4] = r, g, b, a
end
-- (its panel #110f0c; its surfaces share that faint warm tint at their own lightness)
Set("window", .069, .058, .047, .97)
Set("windowBorder", 1, 1, 1, .1)
Set("popup", .089, .080, .072, .99)
Set("popupBorder", 1, 1, 1, .16)
Set("panel", .089, .080, .072, .92)
Set("panelBorder", 1, 1, 1, .06)
Set("band", 0, 0, 0, .2)
Set("divider", 1, 1, 1, .06)
Set("button", .089, .080, .072, .9)
Set("buttonHover", .118, .106, .095, .95)
Set("buttonBorder", 1, 1, 1, .22)
Set("buttonBorderHover", 1, 1, 1, .45)
Set("input", .030, .023, .018, .75)
Set("inputBorder", 1, 1, 1, .12)
Set("check", .112, .105, .098, 1)
Set("checkBorder", 1, 1, 1, .15)
Set("track", 1, 1, 1, .16)
Set("thumb", 1, 1, 1, .5)
Set("dropdown", .103, .095, .088, .9)
Set("dropdownHover", .103, .095, .088, .98)
Set("dropdownBorder", 1, 1, 1, .2)
Set("dropdownBorderHover", 1, 1, 1, .3)
Set("fill", .089, .080, .072, .92)
Set("inset", .045, .038, .031, .85)
Set("border", 1, 1, 1, .1)
Set("bar", 0, 0, 0, .35)
Set("toggleOff", .267, .267, .267, .65)
Set("knobOff", 1, 1, 1, .5)
Set("knobOn", 1, 1, 1, 1)
Set("rowOdd", 0, 0, 0, .1)
Set("rowEven", 0, 0, 0, .2)
Set("text", 1, 1, 1, .92)
Set("textDim", 1, 1, 1, .53)
Set("textSection", 1, 1, 1, .41)

-- The accent: EllesmereUI's own when it's loaded (it changes with its theme), else its default for
-- the client: bronze #DCA77F on WoW Forever, teal #0CD29D elsewhere.
UI.accent = type(UI.accent) == "table" and UI.accent or {}
local function DefaultAccent()
	local iface = GetBuildInfo and select(4, GetBuildInfo())
	if type(iface) == "number" and iface >= 16000 and iface < 20000 then
		return 220 / 255, 167 / 255, 127 / 255
	end
	return 12 / 255, 210 / 255, 157 / 255
end

function UI:Accent()
	local r, g, b
	local eui = rawget(_G, "EllesmereUI")
	if type(eui) == "table" then
		if type(eui.GetAccentColor) == "function" then
			local ok, a, c, d = pcall(eui.GetAccentColor)
			if ok and type(a) == "number" and type(c) == "number" and type(d) == "number" then
				r, g, b = a, c, d
			end
		end
		local green = rawget(eui, "ELLESMERE_GREEN")
		if not r and type(green) == "table" and type(green.r) == "number" then
			r, g, b = green.r, green.g, green.b
		end
	end
	if not r then
		r, g, b = DefaultAccent()
	end
	local t = UI.accent
	t[1], t[2], t[3] = r, g, b
	return r, g, b
end
UI:Accent()

------------------------------------------------------------------------
-- Drawing
------------------------------------------------------------------------

local GAME_FONT_LOCALES = { ruRU = true, koKR = true, zhCN = true, zhTW = true }

local function Tex(frame, layer, sublevel)
	return frame:CreateTexture(nil, layer or "BACKGROUND", nil, sublevel)
end

-- A method the frame may not have (older clients, the tests' stand-ins): called where it is.
local function Try(object, method, ...)
	local fn = object[method]
	if type(fn) == "function" then
		return fn(object, ...)
	end
end
UI.Try = Try

local function Paint(t, c, alpha)
	t:SetColorTexture(c[1], c[2], c[3], alpha or c[4] or 1)
end
UI.Paint = Paint

-- One screen pixel in frame's units.
local function Pixel(frame)
	if PixelUtil and PixelUtil.GetNearestPixelSize and frame.GetEffectiveScale then
		local ok, px = pcall(PixelUtil.GetNearestPixelSize, 1, frame:GetEffectiveScale(), 1)
		if ok and type(px) == "number" and px > 0 then
			return px
		end
	end
	return 1
end

-- A flat fill and a one-pixel border inside the frame's edges, square as EllesmereUI draws them.
-- Called again: new colours (nil hides that part).
function UI:Box(frame, fill, border)
	local box = frame.foreverBox
	if not box then
		box = { fill = Tex(frame, "BACKGROUND", -8), edges = {} }
		box.fill:SetAllPoints()
		local px = Pixel(frame)
		for i = 1, 4 do
			box.edges[i] = Tex(frame, "BORDER", -8)
		end
		local top, bottom, left, right = unpack(box.edges)
		top:SetPoint("TOPLEFT")
		top:SetPoint("TOPRIGHT")
		top:SetHeight(px)
		bottom:SetPoint("BOTTOMLEFT")
		bottom:SetPoint("BOTTOMRIGHT")
		bottom:SetHeight(px)
		left:SetPoint("TOPLEFT")
		left:SetPoint("BOTTOMLEFT")
		left:SetWidth(px)
		right:SetPoint("TOPRIGHT")
		right:SetPoint("BOTTOMRIGHT")
		right:SetWidth(px)
		frame.foreverBox = box
	end
	box.fill:SetShown(fill and true or false)
	if fill then
		Paint(box.fill, fill)
	end
	for _, edge in ipairs(box.edges) do
		edge:SetShown(border and true or false)
		if border then
			Paint(edge, border)
		end
	end
	return box
end

-- EllesmereUI's font where it has the letters, else the game's.
function UI:FontPath()
	local eui = rawget(_G, "EllesmereUI")
	if not GAME_FONT_LOCALES[GetLocale()] and type(eui) == "table" and type(eui.GetFontPath) == "function" then
		local ok, path = pcall(eui.GetFontPath)
		if ok and type(path) == "string" and path ~= "" then
			return path
		end
	end
	return STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
end

-- A font file has the letters of some languages only: the game's western one has no Cyrillic, and a Russian name
-- set in it is a row of boxes on an English client. The game's own texts have a file per alphabet instead (a font
-- family) and take the one a text needs, and so do these.
local ALPHABETS = { "roman", "russian", "korean", "simplifiedchinese", "traditionalchinese" }
local GAME_FILES = {
	russian = "Fonts\\FRIZQT___CYR.TTF",
	korean = "Fonts\\2002.TTF",
	simplifiedchinese = "Fonts\\ARKai_T.TTF",
	traditionalchinese = "Fonts\\bLEI00D.TTF",
}
local OWN_ALPHABET = ({ ruRU = "russian", koKR = "korean", zhCN = "simplifiedchinese",
	zhTW = "traditionalchinese" })[GetLocale()] or "roman"
-- path|size|flags → the family, or false where the client has none; path → it has Cyrillic; path → it loads;
-- path → the families made while it did not load
UI.families = UI.families or {}
UI.cyrillic = UI.cyrillic or {}
UI.fontLoads = UI.fontLoads or {}
UI.fontWaits = UI.fontWaits or {}

local function GameFont()
	return STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
end

-- An alphabet's file in a family of path: path where it has the letters, else the game's.
local function AlphabetFile(alphabet, path)
	if alphabet == "roman" or alphabet == OWN_ALPHABET or alphabet == "russian" and UI.cyrillic[path] then
		return path
	end
	return GAME_FILES[alphabet]
end

-- Whether the game has read the font file. Only a yes is kept: a file can fail at first (the game has just started,
-- or the addon was updated while it ran) and load later. The families made without it get it then, in place. A no is
-- asked again after a second.
local probe
local tried = {}
function UI:FontLoads(path)
	if self.fontLoads[path] then
		return true
	end
	local now = GetTime and GetTime() or 0
	if tried[path] and now >= tried[path] and now - tried[path] < 1 then
		return false
	end
	tried[path] = now
	probe = probe or UIParent:CreateFontString(nil, "ARTWORK")
	local ok, set = pcall(probe.SetFont, probe, path, 12, "")
	Try(probe, "Hide")
	if not ok or set == false then
		return false
	end
	self.fontLoads[path] = true
	for _, made in ipairs(self.fontWaits[path] or {}) do
		for _, alphabet in ipairs(ALPHABETS) do
			local got, member = pcall(made.family.GetFontObjectForAlphabet, made.family, alphabet)
			if got and member and AlphabetFile(alphabet, path) == path then
				pcall(member.SetFont, member, path, made.size, made.flags)
			end
		end
		pcall(made.family.SetFont, made.family, path, made.size, made.flags)
	end
	self.fontWaits[path] = nil
	return true
end

-- A new family of path at size, or nil where the client has none (CreateFontFamily).
local function NewFamily(path, size, flags)
	if type(CreateFontFamily) ~= "function" then
		return nil
	end
	local loads = UI:FontLoads(path)
	local members = {}
	for i, alphabet in ipairs(ALPHABETS) do
		local file = AlphabetFile(alphabet, path)
		if file == path and not loads then
			file = AlphabetFile(alphabet, GameFont())
		end
		members[i] = { alphabet = alphabet, file = file, height = size, flags = flags }
	end
	local name
	repeat
		UI.familyCount = (UI.familyCount or 0) + 1
		name = "LibDanpielUIFont" .. UI.familyCount
	until not rawget(_G, name)
	local ok, family = pcall(CreateFontFamily, name, members)
	if not ok or not family then
		return nil
	end
	if not loads then
		UI.fontWaits[path] = UI.fontWaits[path] or {}
		table.insert(UI.fontWaits[path], { family = family, size = size, flags = flags })
	end
	return family
end

-- One file for everything, where there are no families; the game's when path does not load.
local function PlainFont(object, path, size, flags)
	local ok, set = pcall(object.SetFont, object, path, size, flags)
	if ok and set ~= false then
		return true
	end
	ok, set = pcall(object.SetFont, object, GameFont(), size, flags)
	return ok and set ~= false
end

-- The font of a FontString or an EditBox: path (this window's font without one) at size, its colour, sides and shadow
-- kept. cyrillic: path is known to have the Russian letters. Set it only through here: after a SetFont of its own the
-- string stays with that file.
function UI:Font(region, size, flags, path, cyrillic)
	size, flags, path = size or 12, flags or "", path or self:FontPath()
	if cyrillic then
		self.cyrillic[path] = true
	end
	local key = path .. "|" .. size .. "|" .. flags
	local family = self.families[key]
	if family == nil then
		family = NewFamily(path, size, flags) or false
		self.families[key] = family
	end
	if not family or not region.SetFontObject then
		return PlainFont(region, path, size, flags)
	end
	if Try(region, "GetFontObject") == family then
		return true
	end
	local kept = {}
	for _, what in ipairs({ "TextColor", "JustifyH", "JustifyV", "ShadowColor", "ShadowOffset" }) do
		if type(region["Get" .. what]) == "function" and type(region["Set" .. what]) == "function" then
			kept[what] = { pcall(region["Get" .. what], region) }
		end
	end
	region:SetFontObject(family)
	for what, values in pairs(kept) do
		if values[1] and values[2] ~= nil then
			pcall(region["Set" .. what], region, unpack(values, 2))
		end
	end
	return true
end

-- A font object of its own in a colour, for a button's label (a button sets its label's font object itself).
function UI:FontObject(size, r, g, b, a, flags, path)
	size, flags, path = size or 12, flags or "", path or self:FontPath()
	local object = NewFamily(path, size, flags)
	if object then
		for _, alphabet in ipairs(ALPHABETS) do
			local ok, member = pcall(object.GetFontObjectForAlphabet, object, alphabet)
			if ok and member then
				pcall(member.SetTextColor, member, r, g, b, a or 1)
			end
		end
	else
		UI.familyCount = (UI.familyCount or 0) + 1
		object = CreateFont("LibDanpielUIFont" .. UI.familyCount)
		PlainFont(object, path, size, flags)
	end
	object:SetTextColor(r, g, b, a or 1)
	return object
end

-- A FontString in the window's font at size, white at alpha.
function UI:Label(parent, size, alpha, template)
	local fs = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlight")
	self:Font(fs, size or 13)
	fs:SetTextColor(1, 1, 1, alpha or style.text[4])
	fs:SetJustifyH("LEFT")
	return fs
end

------------------------------------------------------------------------
-- Widgets
------------------------------------------------------------------------

-- A switch: a square track with a square knob (EllesmereUI's colours, without its rounding).
-- toggle:Set(on[, animate]).
local TOGGLE_W, TOGGLE_H, KNOB_PAD, SLIDE = 36, 18, 2, .075
function UI:Toggle(parent)
	local t = CreateFrame("Frame", nil, parent)
	t:SetSize(TOGGLE_W, TOGGLE_H)
	local track = Tex(t, "ARTWORK", 1)
	track:SetAllPoints()
	local knob = Tex(t, "ARTWORK", 2)
	local size = TOGGLE_H - 2 * KNOB_PAD
	knob:SetSize(size, size)
	local travel = TOGGLE_W - 2 * KNOB_PAD - size
	local p, target = 0, 0
	local function Draw()
		local r, g, b = UI:Accent()
		local off, on = style.toggleOff, style.knobOn
		track:SetColorTexture(off[1] + (r - off[1]) * p, off[2] + (g - off[2]) * p, off[3] + (b - off[3]) * p,
			off[4] + (.75 - off[4]) * p)
		knob:SetColorTexture(on[1], on[2], on[3], style.knobOff[4] + (on[4] - style.knobOff[4]) * p)
		knob:ClearAllPoints()
		knob:SetPoint("LEFT", KNOB_PAD + math.floor(travel * p + .5), 0)
	end
	local function Slide(self, elapsed)
		local step = elapsed / SLIDE
		if target > p then
			p = math.min(target, p + step)
		else
			p = math.max(target, p - step)
		end
		Draw()
		if p == target then
			self:SetScript("OnUpdate", nil)
		end
	end
	function t:Set(on, animate)
		target = on and 1 or 0
		if animate and self:IsVisible() then
			self:SetScript("OnUpdate", Slide)
		else
			self:SetScript("OnUpdate", nil)
			p = target
			Draw()
		end
	end
	t:Set(false)
	return t
end

-- A whole clickable row: its title on the left, a switch (or a value in the accent) at its right
-- end; striped like EllesmereUI's rows (row:SetStripe(i)).
function UI:Setting(parent, height)
	local b = CreateFrame("CheckButton", nil, parent)
	b:SetHeight(height or 34)
	b.bg = Tex(b, "BACKGROUND")
	b.bg:SetAllPoints()
	Paint(b.bg, style.rowOdd)
	local hover = b:CreateTexture(nil, "HIGHLIGHT")
	hover:SetAllPoints()
	hover:SetColorTexture(1, 1, 1, .035)
	b.label = UI:Label(b, 13)
	b.label:SetPoint("LEFT", 14, 0)
	b.label:SetPoint("RIGHT", -64, 0)
	b.label:SetWordWrap(true)
	b.value = UI:Label(b, 13)
	b.value:SetPoint("RIGHT", -14, 0)
	b.value:SetJustifyH("RIGHT")
	b.toggle = UI:Toggle(b)
	b.toggle:SetPoint("RIGHT", -14, 0)
	function b:SetStripe(i)
		Paint(self.bg, i % 2 == 0 and style.rowEven or style.rowOdd)
	end
	function b:Display(on, value, animate)
		self:SetChecked(on and true or false)
		self.value:SetText(value or "")
		self.value:SetTextColor(UI:Accent())
		self.toggle:SetShown(not value)
		if value then
			local w = Try(self.value, "GetStringWidth") or 60
			self.label:SetPoint("RIGHT", -(math.max(60, w) + 28), 0)
		else
			self.label:SetPoint("RIGHT", -64, 0)
			self.toggle:Set(on, animate)
		end
	end
	return b
end

function UI:Switch(parent, title, get, set)
	local b = self:Setting(parent, 34)
	b.label:SetText(title)
	b:SetScript("OnShow", function() b:Display(get()) end)
	b:SetScript("OnClick", function()
		if InCombatLockdown() then
			b:Display(get())
			return
		end
		set(not get())
		b:Display(get(), nil, true)
	end)
	b:Display(get())
	return b
end

-- A row with a text box: Enter or a click elsewhere saves what is typed, Escape takes it back.
function UI:Edit(parent, title, get, set, width)
	local row = CreateFrame("Frame", nil, parent)
	row:SetHeight(34)
	row.bg = Tex(row, "BACKGROUND")
	row.bg:SetAllPoints()
	Paint(row.bg, style.rowOdd)
	local box = CreateFrame("EditBox", nil, row)
	box:SetSize(width or 200, 24)
	box:SetPoint("RIGHT", -14, 0)
	UI:Box(box, style.input, style.inputBorder)
	self:Font(box, 12)
	Try(box, "SetTextInsets", 8, 8, 0, 0)
	Try(box, "SetAutoFocus", false)
	row.box = box
	row.label = UI:Label(row, 13)
	row.label:SetPoint("LEFT", 14, 0)
	row.label:SetPoint("RIGHT", box, "LEFT", -10, 0)
	row.label:SetWordWrap(true)
	row.label:SetText(title)
	function row:SetStripe(i)
		Paint(self.bg, i % 2 == 0 and style.rowEven or style.rowOdd)
	end
	function row:Refresh()
		box:SetText(tostring(get() or ""))
		Try(box, "SetCursorPosition", 0)
	end
	box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
	box:SetScript("OnEscapePressed", function(self)
		row:Refresh()
		self:ClearFocus()
	end)
	box:SetScript("OnEditFocusLost", function(self)
		local text = self:GetText()
		if text ~= tostring(get() or "") then set(text) end
		row:Refresh()
	end)
	row:SetScript("OnShow", row.Refresh)
	row:Refresh()
	return row
end

-- A section's title: EllesmereUI's dim small caption over a hairline across the page.
function UI:Section(parent, text)
	local f = CreateFrame("Frame", nil, parent)
	f:SetHeight(32)
	f.label = UI:Label(f, 12, style.textSection[4])
	f.label:SetPoint("BOTTOMLEFT", 2, 8)
	f.label:SetPoint("BOTTOMRIGHT", -2, 8)
	f.label:SetText(text)
	local line = Tex(f, "ARTWORK")
	line:SetPoint("BOTTOMLEFT")
	line:SetPoint("BOTTOMRIGHT")
	line:SetHeight(Pixel(f))
	Paint(line, style.divider)
	return f
end

-- A flat button: dark fill, white border and label that light up on hover.
function UI:Button(parent, text, width, onClick)
	local b = CreateFrame("Button", nil, parent)
	b:SetSize(width or 120, 26)
	UI:Box(b, style.button, style.buttonBorder)
	b.label = UI:Label(b, 12, .75)
	b.label:SetPoint("LEFT", 8, 0)
	b.label:SetPoint("RIGHT", -8, 0)
	b.label:SetJustifyH("CENTER")
	b.label:SetText(text or "")
	function b:SetLabel(s)
		self.label:SetText(s)
	end
	b:SetScript("OnEnter", function()
		UI:Box(b, style.buttonHover, style.buttonBorderHover)
		b.label:SetTextColor(1, 1, 1, 1)
	end)
	b:SetScript("OnLeave", function()
		UI:Box(b, style.button, style.buttonBorder)
		b.label:SetTextColor(1, 1, 1, .75)
	end)
	Try(b, "RegisterForClicks", "LeftButtonUp", "RightButtonUp")
	b:SetScript("OnClick", function(self, mouse)
		if onClick then onClick(self, mouse) end
	end)
	return b
end

-- Cards to pick one of: options = { { value =, title =, draw = function(canvas, w, h) end } }; draw
-- makes the card's preview on canvas once. The chosen card has the accent's border and title.
local CARD_W, CARD_H, CARD_GAP = 124, 84, 10
function UI:Choice(parent, title, options, get, set)
	local f = CreateFrame("Frame", nil, parent)
	f:SetHeight(CARD_H + 16)
	f.bg = Tex(f, "BACKGROUND")
	f.bg:SetAllPoints()
	Paint(f.bg, style.rowOdd)
	function f:SetStripe(i)
		Paint(self.bg, i % 2 == 0 and style.rowEven or style.rowOdd)
	end
	f.label = UI:Label(f, 13)
	f.label:SetPoint("LEFT", 14, 0)
	f.label:SetPoint("RIGHT", -(14 + #options * (CARD_W + CARD_GAP)), 0)
	f.label:SetWordWrap(true)
	f.label:SetText(title)
	f.cards = {}
	local function Refresh()
		local now = get()
		local r, g, b = UI:Accent()
		for _, card in ipairs(f.cards) do
			local chosen = card.value == now
			card.chosen = chosen
			UI:Box(card, style.inset, chosen and { r, g, b, .9 } or style.panelBorder)
			if chosen then
				card.title:SetTextColor(r, g, b, 1)
			else
				card.title:SetTextColor(1, 1, 1, style.textDim[4])
			end
		end
	end
	f.Refresh = Refresh
	for i, option in ipairs(options) do
		local card = CreateFrame("Button", nil, f)
		card.value = option.value
		card:SetSize(CARD_W, CARD_H)
		card:SetPoint("RIGHT", f, "RIGHT", -14 - (#options - i) * (CARD_W + CARD_GAP), 0)
		card.canvas = CreateFrame("Frame", nil, card)
		card.canvas:SetPoint("TOPLEFT", 10, -9)
		card.canvas:SetSize(CARD_W - 20, CARD_H - 35)
		card.title = UI:Label(card, 12)
		card.title:SetPoint("BOTTOMLEFT", 6, 7)
		card.title:SetPoint("BOTTOMRIGHT", -6, 7)
		card.title:SetJustifyH("CENTER")
		card.title:SetText(option.title)
		if option.draw then
			option.draw(card.canvas, CARD_W - 20, CARD_H - 35)
		end
		card:SetScript("OnEnter", function()
			if not card.chosen then
				UI:Box(card, style.inset, style.buttonBorderHover)
			end
		end)
		card:SetScript("OnLeave", Refresh)
		card:SetScript("OnClick", function()
			if InCombatLockdown() then return end
			set(option.value)
			Refresh()
		end)
		f.cards[i] = card
	end
	f:SetScript("OnShow", Refresh)
	Refresh()
	return f
end

-- A piece of a preview for UI:Choice: a bar in white at alpha, or in the accent.
function UI:PreviewBar(canvas, x, y, w, h, alpha, accent)
	local t = Tex(canvas, "ARTWORK")
	t:SetSize(w, h)
	t:SetPoint("TOPLEFT", x, -y)
	if accent then
		local r, g, b = UI:Accent()
		t:SetColorTexture(r, g, b, alpha or .8)
	else
		t:SetColorTexture(1, 1, 1, alpha or .3)
	end
	return t
end

-- A row of tabs over a hairline: items = { { key, text } }; the chosen one's label in white over a
-- line in the accent, the others dim. tabs:Select(key); onSelect(key) on a click; tabs.frame to place.
function UI:Tabs(parent, items, onSelect)
	local tabs = { buttons = {} }
	local row = CreateFrame("Frame", nil, parent)
	row:SetHeight(30)
	tabs.frame = row
	local rule = Tex(row, "ARTWORK")
	rule:SetPoint("BOTTOMLEFT")
	rule:SetPoint("BOTTOMRIGHT")
	rule:SetHeight(Pixel(row))
	Paint(rule, style.divider)
	local x = 0
	for _, item in ipairs(items) do
		local b = CreateFrame("Button", nil, row)
		b.key = item[1]
		b.label = UI:Label(b, 13)
		b.label:SetPoint("CENTER", 0, 1)
		b.label:SetJustifyH("CENTER")
		b.label:SetText(item[2])
		local w = math.floor((Try(b.label, "GetStringWidth") or 60) + 28)
		b:SetSize(w, 30)
		b:SetPoint("BOTTOMLEFT", x, 0)
		x = x + w + 2
		b.line = Tex(b, "OVERLAY")
		b.line:SetPoint("BOTTOMLEFT", 6, 0)
		b.line:SetPoint("BOTTOMRIGHT", -6, 0)
		b.line:SetHeight(2)
		b:SetScript("OnEnter", function(self)
			if not self.chosen then self.label:SetTextColor(1, 1, 1, .85) end
		end)
		b:SetScript("OnLeave", function(self)
			if not self.chosen then self.label:SetTextColor(1, 1, 1, .55) end
		end)
		b:SetScript("OnClick", function(self)
			if onSelect then onSelect(self.key) end
		end)
		tabs.buttons[#tabs.buttons + 1] = b
	end
	row:SetWidth(math.max(1, x))
	function tabs:Select(key)
		local r, g, bl = UI:Accent()
		for _, b in ipairs(self.buttons) do
			b.chosen = b.key == key
			b.line:SetShown(b.chosen)
			b.line:SetColorTexture(r, g, bl, 1)
			b.label:SetTextColor(1, 1, 1, b.chosen and 1 or .55)
		end
	end
	return tabs
end

------------------------------------------------------------------------
-- The window
------------------------------------------------------------------------

local NAV_W, HEADER_H, PAD = 200, 58, 18
-- The room for a page, and so the window's size: fixed, whichever page is open. The addons' largest
-- pages fit it (dOutfits 660 wide, sFilter 600 high); a larger one is scaled down into it.
local PAGE_W, PAGE_H = 660, 600
local WINDOW_W, WINDOW_H = NAV_W + PAD + PAGE_W + PAD, HEADER_H + 14 + PAGE_H + PAD
local icons = {
	ChainReactionCompanion = "inv_misc_book_09",
	GearSetImprover = "inv_chest_chain_15",
	dDisenchant = "spell_holy_removecurse",
	dHideTaxiLeave = "ability_mount_wyvern_01",
	dLootTable = "inv_misc_treasurechest02",
	dMouseOverCasts = "spell_nature_lightning",
	dOutfits = "inv_chest_plate04",
	sFilter = "spell_nature_faeriefire",
}

function UI:Register(name, title, action, opts)
	self.actions[name] = { title = title, run = action, opts = opts or {} }
	if self.frame and self.frame:IsShown() then self:Navigation() end
end

function UI:Detach(key)
	if self.frame and self.active == key then self.frame:Hide() end
end

local function NavButton(parent)
	local b = CreateFrame("Button", nil, parent)
	b:SetHeight(32)
	b.bg = Tex(b, "BACKGROUND")
	b.bg:SetAllPoints()
	b.bar = Tex(b, "ARTWORK")
	b.bar:SetPoint("TOPLEFT")
	b.bar:SetPoint("BOTTOMLEFT")
	b.bar:SetWidth(2)
	b.icon = b:CreateTexture(nil, "ARTWORK")
	b.icon:SetSize(18, 18)
	b.icon:SetPoint("LEFT", 14, 0)
	b.icon:SetTexCoord(.08, .92, .08, .92)
	b.label = UI:Label(b, 13)
	b.label:SetPoint("LEFT", 40, 0)
	b.label:SetPoint("RIGHT", -8, 0)
	b.label:SetWordWrap(false)
	function b:Paint(hover)
		local r, g, bl = UI:Accent()
		self.bar:SetShown(self.selected and true or false)
		self.bar:SetColorTexture(r, g, bl, 1)
		self.bg:SetColorTexture(1, 1, 1, self.selected and .06 or hover and .035 or 0)
		self.label:SetTextColor(1, 1, 1, (self.selected or hover) and 1 or .62)
		Try(self.icon, "SetDesaturated", not (self.selected or hover))
		self.icon:SetAlpha((self.selected or hover) and 1 or .7)
	end
	b:SetScript("OnEnter", function(self) self:Paint(true) end)
	b:SetScript("OnLeave", function(self) self:Paint(false) end)
	b:SetScript("OnClick", function(self)
		if not InCombatLockdown() then self.run() end
	end)
	return b
end

-- Where the player left the window: { at = time(), x, y }, its top left corner. Each addon that saves
-- LibDanpielUIDB brings its own copy as it loads, over the one before: the latest place is kept here
-- and handed to all of them at logout.
local function Adopt()
	local db = rawget(_G, "LibDanpielUIDB")
	if type(db) == "table" and type(db.x) == "number" and type(db.y) == "number" then
		local at = type(db.at) == "number" and db.at or 0
		if not UI.place or at > UI.place.at then
			UI.place = { at = at, x = db.x, y = db.y }
		end
	end
end
UI.events = UI.events or CreateFrame("Frame")
UI.events:RegisterEvent("ADDON_LOADED")
UI.events:RegisterEvent("PLAYER_LOGOUT")
UI.events:SetScript("OnEvent", function(_, event)
	if event == "ADDON_LOADED" then
		Adopt()
	elseif UI.place then
		_G.LibDanpielUIDB = UI.place
	end
end)

local function Window()
	local f = CreateFrame("Frame", "LibDanpielUI1Menu", UIParent)
	if UI.place then
		f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", UI.place.x, UI.place.y)
	else
		f:SetPoint("CENTER")
	end
	f:SetFrameStrata("DIALOG")
	Try(f, "SetToplevel", true)
	Try(f, "SetClampedToScreen", true)
	f:SetMovable(true)
	f:EnableMouse(true)
	f:RegisterForDrag("LeftButton")
	f:SetScript("OnDragStart", f.StartMoving)
	f:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local x, y = self:GetLeft(), self:GetTop()
		self:ClearAllPoints()
		self:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, y)
		UI.place = { at = time(), x = x, y = y }
	end)
	f:RegisterEvent("PLAYER_REGEN_DISABLED")
	f:SetScript("OnEvent", f.Hide)
	UI:Box(f, style.window, style.windowBorder)

	-- the addons down the left, on a darker band, as EllesmereUI's sidebar
	f.side = CreateFrame("Frame", nil, f)
	f.side:SetPoint("TOPLEFT", 1, -1)
	f.side:SetPoint("BOTTOMLEFT", 1, 1)
	f.side:SetWidth(NAV_W)
	local band = Tex(f.side, "BACKGROUND", 1)
	band:SetAllPoints()
	Paint(band, style.band)
	local edge = Tex(f.side, "BORDER")
	edge:SetPoint("TOPRIGHT")
	edge:SetPoint("BOTTOMRIGHT")
	edge:SetWidth(Pixel(f))
	Paint(edge, style.divider)
	f.brand = UI:Label(f.side, 15)
	f.brand:SetPoint("TOPLEFT", 16, -20)
	f.brand:SetText(T("Addon settings", "Настройки аддонов", "Addon-Einstellungen", "Options des addons"))
	f.command = UI:Label(f.side, 11, style.textDim[4])
	f.command:SetPoint("TOPLEFT", f.brand, "BOTTOMLEFT", 0, -4)
	f.command:SetText("/daddons")

	-- the page's title over a hairline
	f.heading = UI:Label(f, 18, 1)
	f.heading:SetPoint("TOPLEFT", NAV_W + PAD + 2, -18)
	f.subtitle = UI:Label(f, 12, style.textDim[4])
	f.subtitle:SetPoint("LEFT", f.heading, "RIGHT", 10, -1)
	f.rule = Tex(f, "ARTWORK")
	f.rule:SetPoint("TOPLEFT", NAV_W + 1, -HEADER_H)
	f.rule:SetPoint("TOPRIGHT", -1, -HEADER_H)
	f.rule:SetHeight(Pixel(f))
	Paint(f.rule, style.divider)

	local close = CreateFrame("Button", nil, f)
	close:SetSize(32, 32)
	close:SetPoint("TOPRIGHT", -8, -10)
	local x = UI:Label(close, 20, .6)
	x:SetPoint("CENTER")
	x:SetJustifyH("CENTER")
	x:SetText("×")
	close:SetScript("OnEnter", function() x:SetTextColor(UI:Accent()) end)
	close:SetScript("OnLeave", function() x:SetTextColor(1, 1, 1, .6) end)
	close:SetScript("OnClick", function() f:Hide() end)
	table.insert(UISpecialFrames, f:GetName())
	f.nav, f.hosts = {}, {}
	f:SetSize(WINDOW_W, WINDOW_H)
	return f
end

-- The addons in the sidebar, by title; returns the first one's name.
function UI:Navigation()
	local f, names = self.frame, {}
	for name in pairs(self.actions) do table.insert(names, name) end
	table.sort(names, function(a, b)
		return tostring(self.actions[a].title) < tostring(self.actions[b].title)
	end)
	for i, name in ipairs(names) do
		local key = name
		local b = f.nav[i] or NavButton(f.side)
		f.nav[i] = b
		b:ClearAllPoints()
		b:SetPoint("TOPLEFT", 0, -66 - 34 * (i - 1))
		b:SetPoint("TOPRIGHT", -1, -66 - 34 * (i - 1))
		local opts = self.actions[name].opts or {}
		b.icon:SetTexture("Interface\\Icons\\" .. (opts.icon or icons[name] or "inv_misc_questionmark"))
		b.label:SetText(self.actions[name].title)
		b.selected = name == self.active
		b.run = function() self:Menu(key) end
		b:Paint(false)
		b:Show()
	end
	for i = #names + 1, #f.nav do f.nav[i]:Hide() end
	return names[1]
end

function UI:Menu(name)
	if InCombatLockdown() then return end
	self:Accent()
	local f = self.frame or Window()
	self.frame = f
	self.active = name or self.active
	if not self.actions[self.active] then self.active = nil end
	self.active = self.active or self:Navigation()
	if not self.active then return end
	self:Navigation()
	local key = self.active
	local entry = self.actions[key]
	local opts = entry.opts or {}
	f.brand:SetTextColor(UI:Accent())
	f.heading:SetText(entry.title)
	f.subtitle:SetText(opts.subtitle or "")
	for _, host in pairs(f.hosts) do host:Hide() end
	local host = f.hosts[key]
	if not host then
		host = CreateFrame("Frame", nil, f)
		host.rows = {}
		f.hosts[key] = host
	end
	local width, height = opts.width or PAGE_W, opts.height or PAGE_H
	local scale = math.min(1, PAGE_W / width, PAGE_H / height)
	host:SetSize(width, height)
	Try(host, "SetScale", scale)
	host:ClearAllPoints()
	host:SetPoint("TOPLEFT", (NAV_W + PAD) / scale, -(HEADER_H + 14) / scale)
	-- (the whole window smaller only where the screen has no room for it, the same on every page)
	local screenW, screenH = Try(UIParent, "GetWidth"), Try(UIParent, "GetHeight")
	if type(screenW) == "number" and type(screenH) == "number" and screenW > 0 and screenH > 0 then
		f:SetScale(math.min(1, screenW / (WINDOW_W + 30), screenH / (WINDOW_H + 30)))
	end
	if UIFrameFadeIn then UIFrameFadeIn(host, .12, .6, 1) end
	f:Show()
	host:Show()
	entry.run(host)
end
UI.Open = UI.Menu

-- A page of rows, striped, with an optional note under them.
function UI:Rows(host, items, description)
	for i, item in ipairs(items) do
		local b = host.rows[i] or self:Setting(host, 34)
		host.rows[i] = b
		b:ClearAllPoints()
		b:SetPoint("TOPLEFT", 0, -34 * (i - 1))
		b:SetPoint("TOPRIGHT", 0, -34 * (i - 1))
		b:SetStripe(i)
		b.label:SetText(item.title)
		b:Display(item.on, item.value)
		b:SetScript("OnClick", function()
			if InCombatLockdown() then
				b:Display(item.on, item.value)
				return
			end
			item.run()
		end)
		b:Show()
	end
	for i = #items + 1, #host.rows do host.rows[i]:Hide() end
	if description then
		local note = host.note or self:Label(host, 12, style.textDim[4])
		host.note = note
		note:ClearAllPoints()
		note:SetPoint("TOPLEFT", 14, -34 * #items - 16)
		note:SetPoint("TOPRIGHT", -14, -34 * #items - 16)
		note:SetJustifyH("LEFT")
		note:SetText(description)
		note:Show()
	elseif host.note then
		host.note:Hide()
	end
end

SLASH_LIBFOREVERUI1 = "/daddons"
SlashCmdList.LIBFOREVERUI = function() UI:Menu() end
