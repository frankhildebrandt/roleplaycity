local Downpipes = require("games.linden.scenery.buildings.downpipes")
local outlet = require("games.linden.scenery.buildings.coastline.outlet")
local Store = require("games.linden.scenery.buildings.coastline.store")
local Materials = require("games.linden.scenery.materials")
local Footing = {stone = Materials.exterior(Materials.concrete + 0x726257)}

function Footing.gate(width)
    return width * 0.56
end

-- Stop both cheeks at the loading gate. Its lowest 26 cm would sit behind a continuous plinth.
local function base(k, p)
    local width = p.w + 0.09
    if not p.freight or k.b.name then
        k:box(0, -0.07, 0, width, 0.79, p.d+0.14, Footing.stone)
        return
    end
    k:box(0, -0.07, -0.045, width, 0.79, p.d+0.05, Footing.stone)
    local cheek = (width-Footing.gate(p.w))/2
    for s = -1, 1, 2 do
        k:box(s*(width-cheek)/2, -0.07, p.d/2+0.025, cheek, 0.79, 0.09, Footing.stone)
    end
end

-- A brass nosing folds over the stone tread between the two shop piers.
local function nosing(k, x, z)
    k:box(x, 0.129, z+0.432, 1.164, 0.048, 0.052, 0xb48c54)
    for s = -1, 1, 2 do
        k:panel(x+s*0.523, 0.127, z+0.462, 0.021, 0.021, k.iron)
    end
end

-- Three outward-sloping blades keep splashback out of a cellar vent under one window.
local function vent(k, x, z)
    k:box(x, 0.181, z+0.076, 0.438, 0.186, 0.038, 0x313933)
    local left, right = x-0.198, x+0.198
    local zinc = Materials.iron + 0x73796a
    for i = 0, 2 do
        local y = 0.113+i*0.047
        k:tri(left,y,z+0.12, right,y,z+0.12, right,y+0.032,z+0.094, zinc)
        k:tri(left,y,z+0.12, right,y+0.032,z+0.094, left,y+0.032,z+0.094, zinc)
    end
end

-- Hill rows can rise by nearly a metre along the front. Only level outlets meet the rain jet at a fixed height.
function Footing.draw(k, p)
    base(k, p)
    if k.detail > 0 then return end
    local b = k.b
    for _, pipe in ipairs(Downpipes.terrace(p.w, p.d)) do
        k:box(pipe[1], p.eave/2, pipe[2], 0.079, p.eave-0.22, 0.087, Materials.iron + k.iron)
        if b.y == 0 and (b.name or p.business) then outlet(k, pipe, b.name ~= nil) end
    end
    if b.name then
        if p.business or b.style == "bay" then nosing(k, Store.entrance(b, p.w), p.d/2) end
    elseif b.y == 0 and (b.style == "gable" or b.style == "bay") and b.seed%5 < 2 then
        vent(k, (b.seed%2 == 0 and 1 or -1)*p.w/3, p.d/2)
    end
end

return Footing
