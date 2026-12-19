-- SPDX-License-Identifier: AGPL-3.0-or-later
-- Layout table for the "English (simple)" on-screen keyboard. Registered by main.lua.
--
-- Key entry format (KOReader's): { Shift letters, letters, Shift+Sym, Sym }.
-- Popup tables come from KOReader's own en_popup so swipes match the stock layout.

local en_popup = dofile("frontend/ui/data/keyboardlayouts/keypopup/en_popup.lua")

-- Shift and Backspace are Private Use Area glyphs. KOReader's VirtualKey matches
-- them by exact label, so these are the same bytes as the stock layout
-- (U+ED35 and U+E76D), written as escapes to keep invisible characters out of source.
local SHIFT_LABEL = "\238\180\181"
local BACKSPACE_LABEL = "\238\157\173"

-- Stock x/X carry a Greek capital sigma (U+03A3, written as bytes) as a corner
-- label and in the swipe list; it reads as a typo on a note keyboard. Drop the
-- label and replace the sigma slot with "×".
local SIGMA = "\206\163"
local function without_sigma(popup)
    local copy = {}
    for k, v in pairs(popup) do
        if v == SIGMA then
            copy[k] = "×"
        else
            copy[k] = v
        end
    end
    copy.alt_label = nil
    return copy
end

local x_lower = without_sigma(en_popup._x_)
local x_upper = without_sigma(en_popup._X_)

-- Apostrophe on the main page, with the double quote as its north swipe.
local apostrophe = { "'", north = '"', alt_label = '"' }
local comma = { ",", north = "!", alt_label = "!", northeast = ";", east = ":" }
local period = { ".", north = "?", alt_label = "?", northeast = "…", east = "!" }

-- Stock-style Backspace/Shift/mode labels, as one-off key tables.
local shift_key = { label = SHIFT_LABEL, width = 1.5 }
local backspace_key = { label = BACKSPACE_LABEL, width = 1.5 }

-- wrapInputBox: typing a space after a word and a space turns the double space
-- into ". " (the usual iOS/Android shortcut). The wrapper is a per-inputbox
-- instance field, so unwrapping restores exactly what was there before.
local function wrapInputBox(inputbox)
    if inputbox._simplekeyboard_wrapped then
        return nil
    end
    inputbox._simplekeyboard_wrapped = true

    local orig_addChars = inputbox.addChars
    local orig_delChar = inputbox.delChar
    local own_addChars = rawget(inputbox, "addChars")

    inputbox.addChars = function(self, chars)
        -- The wrap outlives this keyboard (it sits on the InputText), so only
        -- act while en_simple is the active layout. The InputText has no keyboard
        -- reference, so read the same setting VirtualKeyboard:getKeyboardLayout uses.
        local layout = G_reader_settings:readSetting("keyboard_layout")
            or G_reader_settings:readSetting("language")
        if layout == "en_simple" and chars == " " and self.charpos and self.charpos >= 3 then
            local prev = self.charlist[self.charpos - 1]
            local before = self.charlist[self.charpos - 2]
            if prev == " " and before and before:match("^%w$") then
                orig_delChar(self)
                orig_addChars(self, ". ")
                return
            end
        end
        return orig_addChars(self, chars)
    end

    return function()
        if inputbox._simplekeyboard_wrapped then
            inputbox.addChars = own_addChars
            inputbox._simplekeyboard_wrapped = nil
        end
    end
end

return {
    min_layer = 1,
    max_layer = 4,
    shiftmode_keys = { [SHIFT_LABEL] = true },
    symbolmode_keys = { ["123"] = true, ["ABC"] = true },
    utf8mode_keys = { ["🌐"] = true },
    -- Key-level width defaults to 1.0; a row or key can override it with `width`.
    keys = {
        -- Row 1: digits. Sym gives the common punctuation first.
        {
            { en_popup._1p, en_popup._1_, "€", "!" },
            { en_popup._2p, en_popup._2_, "£", "@" },
            { en_popup._3p, en_popup._3_, "¥", "#" },
            { en_popup._4p, en_popup._4_, "¢", "$" },
            { en_popup._5p, en_popup._5_, "°", "%" },
            { en_popup._6p, en_popup._6_, "§", "&" },
            { en_popup._7p, en_popup._7_, "¶", "*" },
            { en_popup._8p, en_popup._8_, "©", "(" },
            { en_popup._9p, en_popup._9_, "®", ")" },
            { en_popup._0p, en_popup._0_, "™", "^" },
        },
        -- Row 2: q..p
        {
            { en_popup._Q_, en_popup._q_, "–", "-" },
            { en_popup._W_, en_popup._w_, "—", "_" },
            { en_popup._E_, en_popup._e_, "•", "=" },
            { en_popup._R_, en_popup._r_, "·", "+" },
            { en_popup._T_, en_popup._t_, "±", "/" },
            { en_popup._Y_, en_popup._y_, "×", "\\" },
            { en_popup._U_, en_popup._u_, "÷", ":" },
            { en_popup._I_, en_popup._i_, "≠", ";" },
            { en_popup._O_, en_popup._o_, "≈", "?" },
            { en_popup._P_, en_popup._p_, "~", "…" },
        },
        -- Row 3: a..l on the home row, then the apostrophe key
        {
            { en_popup._A_, en_popup._a_, "<", "'" },
            { en_popup._S_, en_popup._s_, ">", '"' },
            { en_popup._D_, en_popup._d_, "≤", "“" },
            { en_popup._F_, en_popup._f_, "≥", "”" },
            { en_popup._G_, en_popup._g_, "¡", "‘" },
            { en_popup._H_, en_popup._h_, "¿", "’" },
            { en_popup._J_, en_popup._j_, "‹", "«" },
            { en_popup._K_, en_popup._k_, "›", "»" },
            { en_popup._L_, en_popup._l_, "‰", "`" },
            { apostrophe, apostrophe, "№", "|" },
        },
        -- Row 4: Shift, z..m, Backspace (1.5 + 7 + 1.5 = 10.0)
        {
            shift_key,
            { en_popup._Z_, en_popup._z_, "½", "[" },
            { x_upper, x_lower, "¼", "]" },
            { en_popup._C_, en_popup._c_, "¾", "{" },
            { en_popup._V_, en_popup._v_, "¹", "}" },
            { en_popup._B_, en_popup._b_, "²", "<" },
            { en_popup._N_, en_popup._n_, "³", ">" },
            { en_popup._M_, en_popup._m_, "†", "#" },
            backspace_key,
        },
        -- Row 5: mode, globe, comma, space, period, enter (1.5 + 1 + 1 + 4 + 1 + 1.5 = 10.0)
        {
            { { "", label = "123" }, { "", label = "123" }, { "", label = "ABC" }, { "", label = "ABC" }, width = 1.5 },
            { label = "🌐", width = 1.0 },
            { comma, comma, { "←", label = "←" }, { "←", label = "←" }, width = 1.0 },
            { label = "_", " ", " ", " ", " ", width = 4.0 },
            { period, period, { "→", label = "→" }, { "→", label = "→" }, width = 1.0 },
            { label = "⮠", "\n", "\n", "\n", "\n", width = 1.5 },
        },
    },
    wrapInputBox = wrapInputBox,
}
