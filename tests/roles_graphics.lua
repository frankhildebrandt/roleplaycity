local Editor = require("games.linden.editor")
local Look = require("games.linden.character.look")
local Roles = require("games.linden.editor.roles")
local Panel = require("games.linden.ui.panel")
local Studio = require("tests.studio")

assert(os.ensureDirectory("build"))
window.open(1280, 800, "Rollenmode", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local fonts = require("engine.client.fonts").new()

local function model(i, body)
    i = (i - 1) % 10 + 1
    local p = Look.neutral()
    p.body, p.skin, p.color = body, (i + 1) % 5 + 1, (i + 1) % 7 + 1
    p.hair = ({13, 30, 24, 26, 27, 21, 7, 6, 44, 38})[i]
    p.build, p.fitness = ({7, 6, 3, 5, 4, 6, 8, 4, 7, 3})[i], ({5, 7, 3, 4, 6, 5, 4, 5, 7, 4})[i]
    p.age, p.bra, p.briefs = i % 3 + 1, 3, 5
    return p
end

-- Keep each fitting of the men's collection on one sheet. Hair and beards belong to the models.
local function menswear(i, rig)
    local p = model(i, rig)
    if rig == 1 then
        p.hair = ({21, 17, 15, 16, 12, 3, 18, 14, 24, 25, 27, 12})[i]
        p.beard = ({4, 3, 2, 1, 1, 7, 5, 2, 6, 4, 2, 1})[i]
    end
    return p
end

local function stride(actor, wearer, i)
    actor.speed, actor.lead, actor.yaw = 5.8, 39 + i, -0.91
    wearer.build, wearer.fitness = 9, 7
end

local function seated(actor, wearer)
    actor.state.sitting, actor.tilt, actor.yaw = true, math.rad(-11), 0.94
    wearer.build, wearer.fitness = 9, 1
end

-- Photograph each collection independently, with both fittings for every look.
local function collection(name, offset, columns, rows, rig, cast, pose)
    Studio.sheet(renderer, name .. "-" .. rig, columns, rows, function(actor, i)
        local body = cast and rig or (i + offset + rig) % 2 + 1
        local wearer = cast and cast(i, rig) or model(i + offset, body)
        actor.yaw = ((i + offset) % 2 == 0 and -0.22 or 0.26) * (rig == 1 and 1 or -1)
        if pose then pose(actor, wearer, i) end
        actor.state.look = Look.encode(Roles.fit(wearer, i + offset))
        return (body == 1 and 10.1 or 9.73) * rows / 2, body == 1 and 0.89 or 0.81
    end, function(i, x, y, w, h)
        Panel.label(fonts.bold, Roles[i + offset][1], x, y + h/2 - 28, 22, 0xfff9ee, w - 24, "center")
    end)
end

-- Create the OpenGL context at desktop size before switching to tall contact sheets.
Studio.resize(1900, 1530)
for rig = 1, 2 do collection("rollenmode", 0, 5, 2, rig) end
Studio.resize(1080, 1800)
for rig = 1, 2 do collection("betriebsmode", 10, 3, 3, rig) end
Studio.resize(1440, 1800)
for rig = 1, 2 do collection("reviermode", 19, 4, 3, rig) end
for rig = 1, 2 do
    collection("herrenmode", 31, 4, 3, rig, menswear)
    collection("herrenlauf", 31, 4, 3, rig, menswear, stride)
    collection("herrensitz", 31, 4, 3, rig, menswear, seated)
end

Studio.resize(1440, 960)
require("tests.revier_roles_graphics")(renderer, model)

-- Render the selector at both ends of the supported width range.
local editor = Editor.new({name = "Mika West", hidden = true}, fonts)
editor:prepare(Look.encode(model(1, 2)))
editor.mode = "tailor"
editor:select(5)
for _, width in ipairs({1280, 560}) do
    Studio.resize(width, width == 560 and 420 or 800)
    for _, delta in ipairs({0, 3, 4, 4, 3, 4, 2, 4, 3, 4, 1}) do
        if delta ~= 0 then Roles.move(editor, delta) end
        local l = editor:layout()
        assert(l.roles and #l.tabs == 0 and l.roles.y + l.roles.h < l.sections[1].y)
        editor:render(renderer, 0)
        assert(window.screenshot(("build/rollenwahl-%d-%d.png"):format(width, editor.role or 0)))
        window.finish()
    end
    Roles.move(editor, -(editor.role or 0))
    editor.preview.view = "briefs"
    editor:gallery()
    local picker = editor.picker
    for group, items in ipairs(Roles.groups) do
        picker:filter(group)
        picker:choose(1)
        local l = editor:layout()
        assert(l.gallery and l.groups[group].selected and #l.rows > 0 and picker:chosen() == items.ids[1])
        editor:render(renderer, 0)
        assert(window.screenshot(("build/rollengalerie-%d-%d.png"):format(width, group)))
        window.finish()
        picker:choose(#items.ids)
        editor.preview.zoom = 1
        editor:render(renderer, 0)
        assert(editor.preview.player.state.look == Look.encode(picker.draft) and not editor.preview.notice)
        editor.preview.zoom = 0
        assert(picker.index >= picker.first and picker.index < picker.first + picker.capacity)
        window.finish()
    end
    editor:cancel()
    assert(editor.preview.view == "briefs")
    editor.preview.view = "full"
end
print(("PASS roles | %d roles on both rigs and two fitting-room widths"):format(#Roles))
