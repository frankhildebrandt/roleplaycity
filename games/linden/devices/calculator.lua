-- A pocket calculator that works from left to right like the ones on a shop counter.
local Widgets = require("games.linden.devices.widgets")
local Calculator = {title = "Rechner", icon = "calculator", color = 0x4a5162}
local keys = {"C", "<", "%", "/", "7", "8", "9", "x", "4", "5", "6", "-", "1", "2", "3", "+", "0", ",", "="}

local function sheet(hud)
    local state = hud:sheet("calculator")
    state.entry = state.entry or "0"
    return state
end

local operations = {
    ["+"] = function(a, b) return a + b end,
    ["-"] = function(a, b) return a - b end,
    ["x"] = function(a, b) return a * b end,
    ["/"] = function(a, b) return a / b end,
}

local function number(text)
    return tonumber((text:gsub(",", "."))) or 0
end

local function show(value)
    if value ~= value or math.abs(value) >= 1e12 then return "Fehler" end
    return (("%.10g"):format(tonumber(("%.6f"):format(value))):gsub("%.", ","))
end

local function finish(state)
    if state.operation then
        state.entry = show(operations[state.operation](state.first, number(state.entry)))
        state.operation, state.first = nil, nil
    end
    state.fresh = true
end

-- One key at a time, from the screen or the keyboard.
function Calculator.enter(state, label)
    if state.entry == "Fehler" or label == "C" then
        state.entry, state.operation, state.first, state.fresh = "0", nil, nil, nil
        if label == "C" then return end
    end
    if label:match("%d") then
        if state.fresh or state.entry == "0" then state.entry, state.fresh = "", nil end
        if #state.entry < 12 then state.entry = state.entry .. label end
    elseif label == "," then
        if state.fresh then state.entry, state.fresh = "0", nil end
        if not state.entry:find(",", 1, true) and #state.entry < 11 then state.entry = state.entry .. "," end
    elseif label == "<" then
        state.entry = state.entry:sub(1, -2)
        if state.entry == "" or state.entry == "-" then state.entry = "0" end
    elseif label == "%" then state.entry = show(number(state.entry) / 100)
    elseif label == "=" then finish(state)
    elseif operations[label] then
        finish(state)
        if state.entry ~= "Fehler" then state.first, state.operation = number(state.entry), label end
    end
end

function Calculator.draw(ui, _, hud)
    local state = sheet(hud)
    local x, w = Widgets.column(ui, 320)
    local top, gap = 188, 8
    ui:text(state.operation and show(state.first) .. " " .. state.operation or "", x + w - 6, 112, 18, ui.theme.soft, w, "right")
    ui:text(state.entry, x + w - 6, 150, 50, ui.theme.ink, w - 8, "right", "bold")
    local width, height = (w - 3 * gap) / 4, math.min(66, (ui.h - top - 44) / 5 - gap)
    local column, row = 0, 0
    for _, label in ipairs(keys) do
        local wide = label == "0" and 2 or 1
        local operation = operations[label] or label == "="
        ui:button("@key " .. label, label, x + column * (width + gap), top + row * (height + gap),
            width * wide + gap * (wide - 1), height, operation and ui.theme.primary or ui.theme.quiet,
            operation and 0xffffff or ui.theme.ink)
        column = column + wide
        if column > 3 then column, row = 0, row + 1 end
    end
end

local typed = {["*"] = "x", ["."] = ","}

-- Digits and signs also come from the keyboard.
function Calculator.type(hud)
    local state = sheet(hud)
    if input.pressed(key.backspace) or input.repeated(key.backspace) then Calculator.enter(state, "<") end
    if input.pressed(key.enter) then Calculator.enter(state, "=") end
    while true do
        local code = input.codepoint()
        if code == 0 then return end
        local letter = code < 128 and string.char(code) or ""
        letter = typed[letter] or letter
        if letter:match("^[%d,%%=/x+-]$") and not input.command() then Calculator.enter(state, letter) end
    end
end

function Calculator.press(action, _, hud)
    local label = action:match("^key (.+)$")
    if label then Calculator.enter(sheet(hud), label) end
end

return Calculator
