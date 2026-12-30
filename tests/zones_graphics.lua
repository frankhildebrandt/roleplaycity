local Finish = require("games.linden.closet.finish")
local Look = require("games.linden.character.look")
local Studio = require("tests.studio")
local Zones = require("games.linden.closet.zones")

-- One finish per column and one garment per row: check3d tailor_zones [body] [finishes|trims|appliques] [back].
local body, page = tonumber(arg[3] or 1), arg[4] or "finishes"
local back = arg[5] == "back"
local garments = arg[4] == "appliques" and {{"coat", 49, 1}, {"coat", 163, 1}, {"dress", 104, 1}, {"top", 60, 1}} or {{"coat", 49, 17}, {"dress", 20, 1}, {"top", 60, 2}, {"bottom", 40, 1}}

local function material(cloth) return {main = {color = 0, cloth = cloth}} end
local function fittings(cloth, color) return {metal = {color = color, cloth = cloth}, trim = {color = color, cloth = cloth < 21 and cloth or 18}} end
local pages = {
    finishes = {{}, material(3), material(7), material(9), material(11), material(15), material(16), material(18),
                material(19), material(20)},
    trims = {{}, {trim = {color = 9, cloth = 1}}, {trim = {color = 0, cloth = 16}}, {accent = {color = 4, cloth = 1}},
             {accent = {color = 4, cloth = 15}}, fittings(1, 12), fittings(21, 3), fittings(22, 3), fittings(23, 1),
             fittings(25, 30)},
}
-- Fill every place the cut offers.
local function sewn(slot, cut, motif)
    local finish = {}
    for i, place in ipairs(Finish.places) do
        local key = place[1]
        local wanted = key == "front" and 13 + motif % 3 or 2 + (motif + i) % 11
        if Zones.takes(slot, cut, key, wanted) then
            finish[key] = {motif = wanted, color = i % 2 == 0 and 9 or 12, cloth = i == 1 and 18 or 1}
        end
    end
    return finish
end

local function bare(slot, cut)
    local finish = {}
    for _, place in ipairs(Finish.places) do
        if Zones.takes(slot, cut, place[1], 1) then finish[place[1]] = {motif = 1, color = 0, cloth = 1} end
    end
    return finish
end
pages.appliques = {{}, bare}
for motif = 1, 11 do pages.appliques[motif + 2] = function(slot, cut) return sewn(slot, cut, motif) end end
local finishes = assert(pages[page], page)

window.open(#finishes * 200, #garments * 280, "Zonen", true)
assert(not window.visible())
window.limit(0)
assert(os.ensureDirectory("build"))
local renderer = Renderer.new(1024, require("engine.client.shader"))

Studio.sheet(renderer, ("zones-%s-%d%s"):format(page, body, back and "-back" or ""), #finishes, #garments, function(p, i)
    local look, garment = Look.neutral(), garments[math.ceil(i / #finishes)]
    local slot, cut, print = unpack(garment)
    look.body, look.hair, look.outfit, look.trousers, look.shoes = body, 1, 8, 8, 4
    if slot ~= "dress" then look.top, look.bottom = 20, 26 end
    look[slot], look[slot .. "Color"], look[slot .. "Print"] = cut, 14, print
    local finish = finishes[(i - 1) % #finishes + 1]
    look[Finish.field[slot]] = Finish.encode(type(finish) == "function" and finish(slot, cut) or finish)
    p.yaw, p.tilt, p.id, p.speed = back and 3.3 or 0.3, 0, 1, 0
    p.state.look, p.state.walk = Look.encode(look), 1
    return slot == "bottom" and 11 or 9.5, slot == "bottom" and 0.6 or 1.12, 3
end)
print(("PASS zones | %s, body %d"):format(page, body))
