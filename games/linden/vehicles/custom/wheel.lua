local Face = require("games.linden.vehicles.custom.face")
local Colour = require("games.linden.vehicles.custom.colour")
local rims = require("games.linden.vehicles.custom.rims")
local Wheel = {names = {}}
local tau = 2*math.pi
local rubber, bright, iron, shadow = 0x23292d, 0xdbe0d9, 0x7d8b94, 0x162027

for i, rim in ipairs(rims) do Wheel.names[i] = rim.name end

-- Keep the bright rim readable at range. Openings and a centre cap survive to the middle LOD.
local function fixed(g, r, level, rim, paint)
    local steps, width = 12, 0.305*r
    if level == 2 then steps, width = 8, 0.322*r end
    g:tube(-width,0,0, width,0,0, r,r,steps,rubber)
    local w = Face.new(g, r)
    local tint = rim.enamel or rim.lip or Colour.mid(iron, paint)
    local bore = rim.bore
    local edge = rim.whitewall and 0.86 or bore+0.058
    if level == 2 then return w:turn(steps, {{0.33,edge}, {0.33,0,tint}}) end
    w:turn(steps, {{0.308,edge}, {0.314,0,tint}})
    w:turn(6, {{0.319,0.192}, {0.33,0,rim.solid and paint or bright}})
    if rim.solid then return end
    local count = math.min(rim.count, 8)
    for i = 1, count do
        local a, delta = (i-0.5)*tau/count, 1.72/count
        w:triangle(w.point(0.318,0.19,a), w.point(0.317,bore,a-delta), w.point(0.317,bore,a+delta), shadow)
    end
end

local function barrel(w, rim)
    local bore = rim.bore
    local lip = bore + (rim.wide and 0.135 or rim.rivets and 0.104 or 0.053)
    local profile = {{0,0.982}, {0.023,1,0x161b1f}, {0.204,1,rubber}, {0.293,0.928,0x353b3e}}
    if rim.whitewall then
        profile[#profile+1] = {0.313,0.862,rubber}
        profile[#profile+1] = {0.319,0.674,0xf6ebd0}
    end
    profile[#profile+1] = {0.319,lip+0.028,0x202429}
    profile[#profile+1] = {rim.rivets and 0.324 or 0.33,lip,bright}
    profile[#profile+1] = {rim.rivets and 0.324 or 0.286,bore,rim.lip or (rim.rivets and w.paint or iron)}
    if not rim.solid then
        profile[#profile+1] = {0.052,bore,0x364249}
        profile[#profile+1] = {0.052,0,shadow}
    end
    w:turn(24, profile)
    if rim.rivets then w:bolts(16, 0.33, bore+0.051, 0.026, bright) end
end

local function disc(w, bore)
    w:turn(16, {{0.053,bore*0.84}, {0.087,bore*0.82,iron}, {0.087,0,0x566268}})
    for i = 1, 12 do
        local a = i*tau/12
        w:triangle(w.point(0.09,bore*0.61,a), w.point(0.09,bore*0.76,a), w.point(0.09,bore*0.76,a+0.12), shadow)
    end
end

local function hub(w, heavy)
    local r = heavy and 0.292 or 0.208
    w:turn(heavy and 12 or 10, {{0.08,r}, {0.284,r,0x43535c}, {0.304,r-0.023,bright},
                {0.304,0.093,heavy and iron or 0x2d393f}, {0.327,0.074,iron}, {0.327,0,w.paint}})
    w:bolts(heavy and 8 or 5, 0.31, r-0.061, heavy and 0.04 or 0.025, heavy and shadow or bright)
end

-- X is the axle, centred on the caller's mount. No transform or upload escapes the mesh.
function Wheel.build(g, radius, level, index, colour)
    local rim = rims[index]
    if level ~= 0 then return fixed(g, radius, level, rim, colour) end
    local w = Face.new(g, radius)
    w.tip, w.enamel = rim.bore+0.014, rim.enamel
    w.paint, w.contrast = colour, Colour.contrast(colour)
    barrel(w, rim)
    if not rim.solid then
        if not rim.enamel then disc(w, rim.bore) end
        hub(w, rim.heavy)
    end
    for i = 1, rim.count do
        rim.draw(w, i*tau/rim.count, i, rim.count)
    end
end

return Wheel
