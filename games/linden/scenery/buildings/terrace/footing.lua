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

-- Height and depth along the brass-plated strip. Feet polish the bevel more than the skirt.
local profile = {
    {0.146, 0.397},
    {0.153, 0.406, 0xa5814f},
    {0.153, 0.447, 0xb9965c},
    {0.145, 0.456, 0xd5b370},
    {0.112, 0.456, 0x9b7545},
    {0.106, 0.447, 0x735940},
}

-- A shallow domed head, seated on the vertical part of the strip.
local function rivet(k, x, y, z)
    local a, b = 0, 0.006
    for i = 1, 5 do
        local angle = i*2*math.pi/5
        local u, v = -0.006*math.sin(angle), 0.006*math.cos(angle)
        k:tri(x+a,y+b,z, x+u,y+v,z, x,y,z+0.0025, Materials.iron + 0x69573c)
        a, b = u, v
    end
end

-- Both ends of the section return into the stone, 1 mm below the tread and 1 mm behind the riser.
local function nosing(k, x, z)
    local left, right = x-0.582, x+0.582
    local start, back = profile[1][1], z+profile[1][2]
    local y, depth = start, back
    for i = 2, #profile do
        local h, front, tint = unpack(profile[i])
        front = z+front
        k:tri(left,h,front, right,h,front, right,y,depth, Materials.iron+tint)
        k:tri(left,h,front, right,y,depth, left,y,depth, Materials.iron+tint)
        if i > 2 then
            k:tri(left,start,back, left,h,front, left,y,depth, Materials.iron+0x876b42)
            k:tri(right,start,back, right,y,depth, right,h,front, Materials.iron+0x876b42)
        end
        y, depth = h, front
    end
    rivet(k, x-0.523, 0.127, z+0.456)
    rivet(k, x+0.521, 0.129, z+0.456)
end

-- Three outward-sloping blades keep splashback out of a cellar vent under one window.
local function vent(k, x, z)
    k:box(x, 0.181, z+0.076, 0.438, 0.186, 0.038, Materials.iron + 0x5c6358)
    k:panel(x, 0.181, z+0.099, 0.400, 0.146, 0x27302e)
    local left, right = x-0.198, x+0.198
    local zinc = Materials.iron + 0x73796a
    for i = 0, 2 do
        local y = 0.122+i*0.05
        k:tri(left,y,z+0.11, right,y,z+0.11, right,y+0.021,z+0.094, zinc)
        k:tri(left,y,z+0.11, right,y+0.021,z+0.094, left,y+0.021,z+0.094, zinc)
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
