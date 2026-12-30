local Finish = require("games.linden.closet.finish")
local Look = require("games.linden.character.look")
local Studio = require("tests.studio")

-- One finish per column and one garment per row: check3d tailor_zones [body] [finishes|trims].
local body, page = tonumber(arg[3] or 1), arg[4] or "finishes"
local garments = {{"coat", 49, 17}, {"dress", 20, 1}, {"top", 60, 2}, {"bottom", 40, 1}}

local function material(cloth) return {main = {color = 0, cloth = cloth}} end
local function fittings(cloth, color) return {metal = {color = color, cloth = cloth}, trim = {color = color, cloth = cloth < 21 and cloth or 18}} end
local pages = {
    finishes = {{}, material(3), material(7), material(9), material(11), material(15), material(16), material(18),
                material(19), material(20)},
    trims = {{}, {trim = {color = 9, cloth = 1}}, {trim = {color = 0, cloth = 16}}, {accent = {color = 4, cloth = 1}},
             {accent = {color = 4, cloth = 15}}, fittings(1, 12), fittings(21, 3), fittings(22, 3), fittings(23, 1),
             fittings(25, 30)},
}
local finishes = assert(pages[page], page)

window.open(#finishes * 200, #garments * 280, "Zonen", true)
assert(not window.visible())
window.limit(0)
assert(os.ensureDirectory("build"))
local renderer = Renderer.new(1024, require("engine.client.shader"))

Studio.sheet(renderer, ("zones-%s-%d"):format(page, body), #finishes, #garments, function(p, i)
    local look, garment = Look.neutral(), garments[math.ceil(i / #finishes)]
    local slot, cut, print = unpack(garment)
    look.body, look.hair, look.outfit, look.trousers, look.shoes = body, 59, 8, 8, 4
    if slot ~= "dress" then look.top, look.bottom = 20, 26 end
    look[slot], look[slot .. "Color"], look[slot .. "Print"] = cut, 14, print
    look[Finish.field[slot]] = Finish.encode(finishes[(i - 1) % #finishes + 1])
    p.yaw, p.tilt, p.id, p.speed = 0.3, 0, 1, 0
    p.state.look, p.state.walk = Look.encode(look), 1
    return slot == "bottom" and 11 or 9.5, slot == "bottom" and 0.6 or 1.12, 3
end)
print(("PASS zones | %s, body %d"):format(page, body))
