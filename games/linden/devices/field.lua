-- One line of typed text. A screen that offers a field receives the keyboard until it hides the field again.
local Text = require("games.linden.social.text")
local Field = {}

function Field.new(limit, options)
    local field = {value = "", limit = limit}
    for name, value in pairs(options or {}) do field[name] = value end
    return field
end

local function accepts(field, code)
    return not field.only or code < 128 and string.char(code):match(field.only) ~= nil
end

-- Collect everything typed since the last frame. Returns true once the text is submitted.
function Field.type(field)
    local value = field.value
    if input.pressed(key.backspace) or input.repeated(key.backspace) then value = Text.erase(value) end
    while true do
        local code = input.codepoint()
        if code == 0 then break end
        if not input.command() and accepts(field, code) then value = Text.append(value, code, field.limit) end
    end
    field.value = value
    return input.pressed(key.enter)
end

-- Long text shows its last rows, where the next letter appears. Without a time the field waits for a tap and has no caret.
function Field.draw(ui, field, x, y, w, rows, hint, time)
    local theme, size = ui.theme, 17
    local h = rows * 22 + 18
    overlay.rect(x, y, w, h, 12, theme.field)
    local lines = Text.wrap(field.value, ui.fonts.body, size, w - 26)
    if #lines == 0 then ui:text(hint, x + 13, y + 20, size, theme.soft, w - 26) end
    local first = math.max(1, #lines - rows + 1)
    for i = first, #lines do ui:text(lines[i], x + 13, y + 20 + (i - first) * 22, size, theme.ink, w - 24) end
    if time and time % 1 < 0.6 then
        local last = ui.fonts.body:width(lines[#lines] or "", size, 0)
        overlay.rect(x + 14 + last, y + 11 + math.max(0, #lines - first) * 22, 1.7, 18, 0, theme.accent)
    end
    local left = field.limit - Text.length(field.value)
    if left <= 20 and field.limit > 40 then
        ui:text(tostring(left), x + w - 10, y + h - 10, 13, theme.soft, 32, "right")
    end
    return y + h
end

return Field
