-- Emulator-only KOReader user patch for Plain Keyboard. NOT shipped with the plugin.
-- Runs only when PLAINKB_TEST_OUT is set (screenshot path prefix, e.g. /out/plainkb).
-- Prints PLAINKB lines to stderr. Never install this on a real device.
local out = os.getenv("PLAINKB_TEST_OUT")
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
            io.stderr:write("PLAINKB error=" .. tostring(err) .. "\n")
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

local orig = ReaderUI.onReaderReady
ReaderUI.onReaderReady = function(self, ...)
    local ret
    if orig then ret = orig(self, ...) end

    local d, kb

    local stageF = guard(function()
        -- Shift key on the symbols page gives the second symbols page.
        local shift = findKey(kb, "")
        assert(shift, "shift key not found on symbols page")
        shift.callback()
        UIManager:scheduleIn(2, guard(function()
            local euro = findKey(kb, "€")
            io.stderr:write("PLAINKB sym_shift=" .. ((euro ~= nil) and "PASS" or "FAIL") .. "\n")
            UIManager:forceRePaint()
            Screen:shot(out .. "-symbols2.png")
            io.stderr:write("PLAINKB done\n")
            os.exit(0)
        end))
    end)

    local stageE = guard(function()
        local abc = findKey(kb, "ABC")
        local arrow = findKey(kb, "←")
        io.stderr:write("PLAINKB sym_page=" .. ((abc and arrow) and "PASS" or "FAIL") .. "\n")
        UIManager:forceRePaint()
        Screen:shot(out .. "-symbols.png")
        local shift = findKey(kb, "")
        assert(shift, "shift key not found on symbols page")
        shift.callback()
        UIManager:scheduleIn(2, stageF)
    end)

    local stageD = guard(function()
        -- Check for the Σ corner label while still on the letters page.
        local sigma = false
        for _, row in ipairs(kb.layout) do
            for _, key in ipairs(row) do
                if key.alt_label == "Σ" then sigma = true end
            end
        end
        io.stderr:write("PLAINKB no_sigma=" .. (sigma and "FAIL" or "PASS") .. "\n")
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
        io.stderr:write("PLAINKB swipe_quote=" .. (text:sub(-1) == '"' and "PASS" or "FAIL") .. "\n")
        UIManager:scheduleIn(1, stageD)
    end)

    local stageB = guard(function()
        kb = d._input_widget.keyboard
        assert(kb, "keyboard not found")
        io.stderr:write("PLAINKB layout=" .. tostring(G_reader_settings:readSetting("keyboard_layout"))
            .. " rows=" .. #kb.KEYS .. "\n")
        for i, row in ipairs(kb.KEYS) do
            local total = 0
            for _, key in ipairs(row) do total = total + keyWidth(key) end
            io.stderr:write("PLAINKB row" .. i .. " width=" .. total .. "\n")
        end

        -- Typing: "it's" then two spaces should give "it's. ".
        findKey(kb, "i").callback()
        findKey(kb, "t").callback()
        findKey(kb, "'").callback()
        findKey(kb, "s").callback()
        findKey(kb, "_").callback()
        findKey(kb, "_").callback()
        local text = d:getInputText()
        io.stderr:write("PLAINKB text=[" .. text .. "]\n")
        io.stderr:write("PLAINKB double_space=" .. (text == "it's. " and "PASS" or ("FAIL text=[" .. text .. "]")) .. "\n")
        UIManager:scheduleIn(1, stageC)
    end)

    local stageA = guard(function()
        G_reader_settings:saveSetting("keyboard_layout", "en_plain")
        G_reader_settings:saveSetting("keyboard_layouts", { "en_plain", "en" })
        local InputDialog = require("ui/widget/inputdialog")
        d = InputDialog:new{ title = "Plain keyboard test", input = "" }
        UIManager:show(d)
        d:onShowKeyboard()
        UIManager:scheduleIn(2, stageB)
    end)

    UIManager:scheduleIn(1, stageA)
    return ret
end
