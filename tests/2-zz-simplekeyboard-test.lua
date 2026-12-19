-- Emulator-only KOReader user patch for Simple English Keyboard. NOT shipped with the plugin.
-- Runs only when SIMPLEKB_TEST_OUT is set (screenshot path prefix, e.g. /out/simplekb).
-- Prints SIMPLEKB lines to stderr. Never install this on a real device.
local out = os.getenv("SIMPLEKB_TEST_OUT")
if not out then return end

local ReaderUI = require("apps/reader/readerui")
local Screen = require("device").screen
local UIManager = require("ui/uimanager")

-- Every stage runs under pcall: once the dialog is open we are inside
-- scheduled callbacks, so a single outer pcall would not catch anything.
local function guard(fn)
    return function()
        local ok, err = pcall(fn)
        if not ok then
            io.stderr:write("SIMPLEKB error=" .. tostring(err) .. "\n")
            os.exit(1)
        end
    end
end

local function findKey(kb, label)
    for _, row in ipairs(kb.layout) do
        for _, key in ipairs(row) do
            if key.label == label then return key end
        end
    end
    return nil
end

-- Width from layer 2 (as in the KEYS table): layer width, then key width, then 1.0.
local function keyWidth(key)
    local layer = type(key) == "table" and key[2] or nil
    if type(layer) == "table" and layer.width then return layer.width end
    if type(key) == "table" and key.width then return key.width end
    return 1.0
end

-- True if the string "Σ" appears anywhere in v (popup values, nested tables).
-- Depth-limited so widget back-references cannot loop.
local function hasSigma(v, depth)
    if v == "Σ" then return true end
    if type(v) ~= "table" or depth <= 0 then return false end
    for _, child in pairs(v) do
        if hasSigma(child, depth - 1) then return true end
    end
    return false
end

local function isX(v)
    return v == "x" or v == "X"
end

local orig = ReaderUI.onReaderReady
ReaderUI.onReaderReady = function(self, ...)
    local ret
    if orig then ret = orig(self, ...) end

    local d, kb
    local failures = {}

    -- Prints one PASS/FAIL line and records the name when it fails.
    local function check(name, ok, detail)
        io.stderr:write("SIMPLEKB " .. name .. "=" .. (ok and "PASS" or "FAIL")
            .. ((not ok and detail) and (" " .. detail) or "") .. "\n")
        if not ok then table.insert(failures, name) end
    end

    -- Shift key label is a Private Use glyph (U+F535), not an empty string.
    local SHIFT_LABEL = "\238\180\181"

    -- Last stage: print the overall result, then exit with its status.
    local function finish()
        if #failures == 0 then
            io.stderr:write("SIMPLEKB result=PASS\n")
        else
            io.stderr:write("SIMPLEKB result=FAIL " .. table.concat(failures, " ") .. "\n")
        end
        io.stderr:write("SIMPLEKB done\n")
        os.exit(#failures == 0 and 0 or 1)
    end

    -- Stock layout: a double space must not turn into ". ".
    local stageH = guard(function()
        d._input_widget:setText("")
        d._input_widget:addChars("a")
        d._input_widget:addChars(" ")
        d._input_widget:addChars(" ")
        local text = d:getInputText()
        io.stderr:write("SIMPLEKB unwrap_text=[" .. text .. "]\n")
        check("unwrap", text == "a  ", "text=[" .. text .. "]")
        finish()
    end)

    -- Switch to the stock "en" layout and reopen the keyboard on the same text.
    local stageG = guard(function()
        G_reader_settings:saveSetting("keyboard_layout", "en")
        assert(d.onCloseKeyboard, "InputDialog:onCloseKeyboard not found")
        d:onCloseKeyboard()
        d:onShowKeyboard()
        UIManager:scheduleIn(2, stageH)
    end)

    -- Runs after the shift tap on the symbols page: check the second page.
    local stageF = guard(function()
        local euro = findKey(kb, "€")
        check("sym_shift", euro ~= nil)
        UIManager:forceRePaint()
        Screen:shot(out .. "-symbols2.png")
        UIManager:scheduleIn(1, stageG)
    end)

    local stageE = guard(function()
        local abc = findKey(kb, "ABC")
        local arrow = findKey(kb, "←")
        check("sym_page", abc ~= nil and arrow ~= nil)
        UIManager:forceRePaint()
        Screen:shot(out .. "-symbols.png")
        local shift = findKey(kb, SHIFT_LABEL)
        assert(shift, "shift key not found on symbols page")
        shift.callback()
        UIManager:scheduleIn(2, stageF)
    end)

    local stageD = guard(function()
        -- Σ must not appear as a corner label or in any popup of x/X, checked
        -- on the letters page where those keys live.
        local sigma = false
        for _, row in ipairs(kb.layout) do
            for _, key in ipairs(row) do
                if key.alt_label == "Σ" then sigma = true end
                if isX(key.label) and hasSigma(key.key, 3) then sigma = true end
            end
        end
        for _, row in ipairs(kb.KEYS) do
            for _, key in ipairs(row) do
                if type(key) == "table" and isX(key[1]) and hasSigma(key, 3) then sigma = true end
            end
        end
        check("no_sigma", not sigma)
        UIManager:forceRePaint()
        Screen:shot(out .. "-letters.png")
        local sym = findKey(kb, "123")
        assert(sym, "123 key not found")
        sym.callback()
        UIManager:scheduleIn(2, stageE)
    end)

    local stageC = guard(function()
        local quote = findKey(kb, "'")
        assert(quote, "apostrophe key not found")
        quote.swipe_callback({ direction = "north" })
        local text = d:getInputText()
        check("swipe_quote", text:sub(-1) == '"', "text=[" .. text .. "]")
        UIManager:scheduleIn(1, stageD)
    end)

    local stageB = guard(function()
        kb = d._input_widget.keyboard
        assert(kb, "keyboard not found")

        local layoutValue = G_reader_settings:readSetting("keyboard_layout")
        check("layout", layoutValue == "en_simple", "value=" .. tostring(layoutValue))
        io.stderr:write("SIMPLEKB rows=" .. #kb.KEYS .. "\n")

        local widthsOk = true
        for i, row in ipairs(kb.KEYS) do
            local total = 0
            for _, key in ipairs(row) do total = total + keyWidth(key) end
            if math.abs(total - 10) > 0.01 then widthsOk = false end
            io.stderr:write("SIMPLEKB row" .. i .. " width=" .. total .. "\n")
        end
        check("widths", widthsOk)

        -- Typing: "it's" then two spaces should give "it's. ".
        findKey(kb, "i").callback()
        findKey(kb, "t").callback()
        findKey(kb, "'").callback()
        findKey(kb, "s").callback()
        findKey(kb, "_").callback()
        findKey(kb, "_").callback()
        local text = d:getInputText()
        io.stderr:write("SIMPLEKB text=[" .. text .. "]\n")
        check("double_space", text == "it's. ", "text=[" .. text .. "]")
        UIManager:scheduleIn(1, stageC)
    end)

    local stageA = guard(function()
        G_reader_settings:saveSetting("keyboard_layout", "en_simple")
        G_reader_settings:saveSetting("keyboard_layouts", { "en_simple", "en" })
        local InputDialog = require("ui/widget/inputdialog")
        d = InputDialog:new{ title = "Simple keyboard test", input = "" }
        UIManager:show(d)
        d:onShowKeyboard()
        UIManager:scheduleIn(2, stageB)
    end)

    UIManager:scheduleIn(1, stageA)
    return ret
end
