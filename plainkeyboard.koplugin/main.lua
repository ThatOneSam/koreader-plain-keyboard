-- SPDX-License-Identifier: AGPL-3.0-or-later
-- Registers the "English (plain)" keyboard layout with KOReader's virtual keyboard.
-- The layout itself lives in plainkeyboard_layout.lua.

local Language = require("ui/language")
local VirtualKeyboard = require("ui/widget/virtualkeyboard")
local WidgetContainer = require("ui/widget/container/widgetcontainer")

-- Registration happens at module load: KOReader's VirtualKeyboard resolves the
-- layout through require(), so the package.loaded entry is what it finds.
VirtualKeyboard.lang_to_keyboard_layout["en_plain"] = "en_plain_keyboard"
package.loaded["ui/data/keyboardlayouts/en_plain_keyboard"] = require("plainkeyboard_layout")

if Language.language_names["en_plain"] == nil then
    Language.language_names["en_plain"] = "English (plain)"
end

local PlainKeyboard = WidgetContainer:extend{
    name = "plainkeyboard",
    is_doc_only = false,
}

function PlainKeyboard:init()
end

return PlainKeyboard
