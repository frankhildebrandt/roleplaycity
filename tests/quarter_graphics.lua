local Belts = require("games.linden.character.belts")
local Editor = require("games.linden.editor")
local Look = require("games.linden.character.look")
local Panel = require("games.linden.ui.panel")
local Studio = require("tests.studio")

assert(os.ensureDirectory("build"))
window.open(2040, 940, "Viertel", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local fonts = require("engine.client.fonts").new()
local roles = {"Frühschicht", "Schweißerei", "Kellerkonzert", "Flickwerk", "Kiezcrew", "Clubleitung"}

-- Combine the three independent libraries with short, long and fitted hems.
local function outfit(body, i)
    local look = Look.neutral()
    look.body, look.outfit, look.trousers, look.socks, look.shoes = body, 8, 8, 4, 4
    look.skin, look.color = ({4, 2, 1, 3, 5, 2})[i], ({2, 3, 7, 4, 1, 2})[i]
    look.build, look.fitness = ({7, 6, 3, 5, 4, 6})[i], ({5, 7, 3, 4, 6, 5})[i]
    look.age, look.beard = ({3, 2, 2, 1, 2, 3})[i], body == 1 and ({4, 7, 1, 2, 1, 3})[i] or 1
    look.hair = (body == 1 and {13, 30, 24, 26, 27, 21} or {7, 6, 24, 44, 53, 38})[i]
    look.top, look.topColor = ({5, 26, 52, 7, 11, 45})[i], ({52, 30, 3, 26, 85, 23})[i]
    look.topPrint = ({1, 82, 1, 79, 26, 1})[i]
    look.bottom, look.bottomColor = ({36, 18, 53, 48, 13, 58})[i], ({30, 27, 3, 1, 29, 23})[i]
    look.shoeCut = 148 + i
    look.shoeColor, look.shoeAccent = ({85, 6, 3, 1, 30, 49})[i], ({52, 39, 47, 26, 81, 9})[i]
    look.belt, look.beltColor = ({25, 22, 23, 24, 25, 26})[i], ({85, 39, 3, 1, 14, 49})[i]
    look.buckleColor = ({52, 19, 47, 32, 81, 7})[i]
    look.armwear, look.armColor = ({21, 18, 19, 20, 21, 22})[i], ({30, 6, 3, 1, 81, 2})[i]
    look.armEnd, look.armSide = ({3, 3, 2, 2, 1, 1})[i], ({1, 1, 1, 3, 2, 1})[i]
    if i == 4 then look.armPrint = 73 end
    return look
end

local function label(text, x, y, w, h)
    local small = w < 200
    Panel.label(fonts.bold, text, x, y + h/2 - (small and 12 or 25), small and 12 or 19, 0xfff9ee, w - 12, "center")
end

local function lineup(name, rig)
    Studio.sheet(renderer, "viertel-" .. name, 6, 1, function(p, i)
        local body = rig or i % 2 + 1
        p.yaw, p.state.look = i % 2 == 0 and -0.36 or 0.39, Look.encode(outfit(body, i))
        local distance = body == 1 and 4.87 or 4.65
        return rig and distance or distance * 1.06, body == 1 and 0.90 or 0.83
    end, function(i, ...) label(roles[i], ...) end)
end
for body = 1, 2 do lineup(body, body) end

Studio.sheet(renderer, "viertel-guertel", 5, 2, function(p, i)
    local body = i <= 5 and 1 or 2
    local look = outfit(body, (i - 1) % 5 + 2)
    look.top, look.bottom, look.topColor, look.bottomColor = 5, 14, 2, 1
    p.yaw, p.id, p.state.look = body == 1 and 0.06 or 0.47, 1, Look.encode(look)
    return body == 1 and 2.10 or 1.99, body == 1 and 0.992 or 0.900, 0
end, function(i, ...) label(Belts.names[22 + (i - 1) % 5], ...) end)

-- Browse brand groups through the actual editor. Cancelling leaves the original outfit intact.
local editor = Editor.new({name = "Mika", hidden = true}, fonts)
local function gallery(section, index, name, brand)
    local original = outfit(2, 3)
    original.shoeCut, original.belt, original.armwear = 148, 21, 17
    local code = Look.encode(original)
    editor:prepare(code)
    editor.mode = "tailor"
    editor:select(5, section)
    editor:browse(1)
    local picker = editor.picker
    picker:arrange("brands")
    local collection = brand and "Betriebe" or "Viertel"
    for i, group in ipairs(picker.groups) do
        if group.name == collection and (not brand or group.brand == brand) then
            picker:filter(i)
            break
        end
    end
    local active = picker.groups[picker.group]
    assert(active.name == collection and (not brand or active.brand == brand), name)
    picker:choose(index)
    assert(Look.encode(picker.draft) ~= code and picker.index == index)
    editor:render(renderer, 0)
    assert(picker.tiles[picker:chosen()] and not window.visible())
    assert(window.screenshot("build/viertel-shop-" .. name .. ".png"))
    window.finish()
    editor:cancel()
    assert(Look.encode(editor.draft) == code and not window.visible())
end
gallery(4, 3, "schuhe")
gallery(4, 3, "stiefeletten", "Rinnensteg")
gallery(25, 4, "guertel")
gallery(26, 2, "stulpen")
gallery(23, 3, "huete", "Schichtkopf")
gallery(25, 2, "uhr", "Flohgold")
gallery(26, 1, "waschgang", "Seifenlot")
local function resize(width, height)
    window.resize(width, height)
    for _ = 1, 3 do
        window.begin()
        overlay.clear(0x243b42)
        window.finish()
    end
end
resize(640, 420)
lineup("rollen")
resize(560, 420)
gallery(4, 6, "kompakt")
gallery(23, 2, "haarband-kompakt", "Schichtkopf")
gallery(25, 1, "kette-kompakt", "Flohgold")
gallery(26, 1, "waschgang-kompakt", "Seifenlot")
print("PASS quarter | six outfits on both rigs, belt details and eleven shop galleries")
