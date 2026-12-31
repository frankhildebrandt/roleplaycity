local Materials = require("games.linden.scenery.materials")
local abs, floor, max = math.abs, math.floor, math.max

local function palette(rim, path, lane, step, repair)
    return {
        rim = Materials.flags + rim, path = Materials.pavers + path,
        lane = Materials.pavers + lane, step = Materials.pavers + step,
        repair = repair and Materials.pavers + repair,
    }
end

-- Damp stone collects slate dust at the pass, pine litter in the woods, loam and marsh silt below.
local town = palette(0xc3b297, 0xb39779, 0x9f6952, 0x917563)
local pass = palette(0x70716c, 0xaa9c8b, 0x89796f, 0x81766b, 0xb6ada1)
local forest = palette(0x626044, 0xa18b69, 0x866349, 0x795c48, 0xb29978)
local mill = palette(0x83745a, 0xb99f79, 0xa87754, 0x97795d, 0xc3ad8b)
local marsh = palette(0x656e58, 0xaaa18a, 0x947863, 0x867768, 0xbcb3a1)

local function district(x, z)
    if abs(x+920) < 150 and abs(z+4000) < 150 then return pass end
    if abs(x+2900) < 150 and abs(z+2680) < 150 then return forest end
    if abs(x-680) < 150 and abs(z+1540) < 150 then return mill end
    if abs(z-1560) < 150 and (abs(x-870) < 150 or abs(x+1300) < 150) then return marsh end
    return town
end

-- Broad cottage and barn aprons catch runoff. The widest are working gates with relaid brick.
-- Key repairs to the original spur or landing before streaming cuts it in two.
return function(p)
    local x, z = (p.x1+p.x2)/2, (p.z1+p.z2)/2
    local colors = district(x, z)
    if not colors.repair or p.kind == "lane" then return colors.rim, colors[p.kind] end
    local width = p.kind == "step" and max(p.x2-p.x1, p.z2-p.z1) or 0
    local rim = width > 2.2 and colors.rim - 0x11100f or colors.rim
    local relaid = width > 5 or floor(13*x + 17*z) % 7 == 0
    return rim, relaid and colors.repair or colors[p.kind]
end
