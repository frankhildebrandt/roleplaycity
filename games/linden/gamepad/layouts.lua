local function letter(name)
    return string.byte(name)
end

-- Which key each button stands for, so everything the keyboard can do has one place. The names are those of SDL, "a"
-- is always the lowest of the four buttons on the right.
local common = {
    x = letter("E"), y = letter("C"), back = letter("M"), start = key.escape, leftshoulder = letter("V"), dpup = letter("I"),
}

local function with(base, buttons)
    local layout = {}
    for name, code in pairs(base) do layout[name] = code end
    for name, code in pairs(buttons) do layout[name] = code end
    return layout
end

local menu = {
    a = key.enter, b = key.escape, x = key.space, y = key.tab, back = key.escape, start = key.escape,
    leftshoulder = letter("Q"), rightshoulder = letter("E"),
    dpup = key.up, dpdown = key.down, dpleft = key.left, dpright = key.right,
}

-- Somebody unconscious presses buttons in a hurry. Only Start asks whether to leave the game. X ends a robbery,
-- and Y stays the question about the death of the figure.
local asleep = with(menu, {})
asleep.b, asleep.back, asleep.x = nil, nil, letter("Y")

local foot = with(common, {
    a = key.space, b = letter("F"), rightshoulder = letter("J"), righttrigger = key.shift, lefttrigger = key.ctrl,
    leftstick = key.ctrl, rightstick = letter("X"), dpdown = letter("T"), dpleft = key.tab, dpright = letter("0"),
})

-- A dancer picks moves and styles with the directional pad and builds a choreography with its lower end, see
-- dancing/control.lua.
local dance = with(foot, {
    dpleft = letter("8"), dpright = letter("9"), dpup = letter("Q"), dpdown = key.enter, leftstick = letter("G"),
})

-- A drawn weapon is raised with the left trigger. Only then does the right one attack instead of running.
local armed = with(foot, {lefttrigger = pad and pad.aim})

local Layouts = {
    foot = foot,
    dance = dance,
    -- At a bus stop.
    stop = with(foot, {dpright = letter("N")}),
    -- Somebody who is tied or raises the hands has no use for the tablet, but for the menu with "Stopp".
    bound = with(foot, {dpdown = letter("Y")}),
    armed = armed,
    aim = with(armed, {righttrigger = pad and pad.click}),
    wheel = with(common, {
        a = key.space, b = letter("F"), rightshoulder = key.shift, dpdown = letter("K"), dpleft = letter("T"),
        dpright = letter("N"),
    }),
    menu = menu,
    asleep = asleep,
    pointer = with(menu, {a = pad and pad.click or key.enter}),
}

-- While somebody asks for a trade, the same button says no in every stance.
for _, name in ipairs({"foot", "stop", "dance", "bound", "armed", "aim"}) do
    Layouts["asked " .. name] = with(Layouts[name], {dpright = letter("N")})
end

return Layouts
