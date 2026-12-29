local Editor = require("games.linden.editor")
local Look = require("games.linden.character.look")
local Roles = require("games.linden.editor.roles")
local Panel = require("games.linden.ui.panel")
local Studio = require("tests.studio")

assert(os.ensureDirectory("build"))
window.open(1900, 1530, "Rollenmode", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local fonts = require("engine.client.fonts").new()

local function model(i, body)
    local p = Look.neutral()
    p.body, p.skin, p.color = body, (i + 1) % 5 + 1, (i + 1) % 7 + 1
    p.hair = ({13, 30, 24, 26, 27, 21, 7, 6, 44, 38})[i]
    p.build, p.fitness = ({7, 6, 3, 5, 4, 6, 8, 4, 7, 3})[i], ({5, 7, 3, 4, 6, 5, 4, 5, 7, 4})[i]
    p.age, p.bra, p.briefs = i % 3 + 1, 3, 5
    return p
end

-- Show both fittings without constraining a role to one body.
for rig = 1, 2 do
    Studio.sheet(renderer, "rollenmode-" .. rig, 5, 2, function(actor, i)
        local body = (i + rig) % 2 + 1
        actor.state.look = Look.encode(Roles.fit(model(i, body), i))
        actor.yaw = (i % 2 == 0 and -0.22 or 0.26) * (rig == 1 and 1 or -1)
        return body == 1 and 10.1 or 9.73, body == 1 and 0.89 or 0.81
    end, function(i, x, y, w, h)
        Panel.label(fonts.bold, Roles[i][1], x, y + h/2 - 28, 22, 0xfff9ee, w - 24, "center")
    end)
end

-- Render the selector at both ends of the supported width range.
local editor = Editor.new({name = "Mika West", hidden = true}, fonts)
editor:prepare(Look.encode(model(1, 2)))
editor.mode = "shop"
editor:select(5)
for _, width in ipairs({1280, 560}) do
    window.resize(width, width == 560 and 420 or 800)
    for _ = 1, 4 do
        window.begin()
        overlay.clear(0x243b42)
        window.finish()
    end
    for _, delta in ipairs({0, 3, 4, 4}) do
        if delta ~= 0 then Roles.move(editor, delta) end
        local l = editor:layout()
        assert(l.roles and #l.tabs == 0 and l.roles.y + l.roles.h < l.sections[1].y)
        editor:render(renderer, 0)
        assert(window.screenshot(("build/rollenwahl-%d-%d.png"):format(width, editor.role or 0)))
        window.finish()
    end
end
print("PASS roles | 10 roles on both rigs and two fitting-room widths")
