-- SPDX-License-Identifier: AGPL-3.0-or-later
-- Registers the "English (simple)" keyboard layout with KOReader's virtual keyboard.
-- The layout itself lives in simplekeyboard_layout.lua.

local Language = require("ui/language")
local VirtualKeyboard = require("ui/widget/virtualkeyboard")
local WidgetContainer = require("ui/widget/container/widgetcontainer")

-- Registration happens at module load: KOReader's VirtualKeyboard resolves the
-- layout through require(), so the package.loaded entry is what it finds.
VirtualKeyboard.lang_to_keyboard_layout["en_simple"] = "en_simple_keyboard"
package.loaded["ui/data/keyboardlayouts/en_simple_keyboard"] = require("simplekeyboard_layout")

if Language.language_names["en_simple"] == nil then
    Language.language_names["en_simple"] = "English (simple)"
end

local SimpleKeyboard = WidgetContainer:extend{
    name = "simplekeyboard",
    is_doc_only = false,
}

function SimpleKeyboard:init()
end

return SimpleKeyboard
