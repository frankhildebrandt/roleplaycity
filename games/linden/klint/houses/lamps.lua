-- One light for the fixtures around each front door that houses/street.lua and its frontages draw.
local Lamps = {}

-- Height, distance from the wall, reach, colour and power.
local residential = {2.7,0.9,4.8,0xffca83,0.72}
local loading = {3.2,1.1,5.4,0xffce8d,0.85}
local doors = {
    finance={2.9,1.5,6.6,0xffd89a,1.1}, luxury={2.9,1.4,5.8,0xffd89a,0.95},
    tenement=residential, estate=residential, mill=loading, quay=loading,
}
local marquee = {2.75,1.5,5.4,0xffba71,0.95}

-- Shops, clubs and rebuilt houses bring their own lights.
local function door(b)
    if b.rebuilt or b.club or b.store or b.shop or b.levels then return end
    if b.frontage and b.frontage.kind=="nightclub" then return marquee end
    return doors[b.style]
end

function Lamps.lights(renderer,cell,power)
    if power<=0 then return end
    for _,b in ipairs(cell.houses or {}) do
        local lamp = door(b)
        if lamp then
            local y,out,reach,color,level = unpack(lamp)
            renderer:light(b.x,b.y+y,b.z+b.facing*(b.d/2+out),reach,color,level*power)
        end
    end
end

return Lamps
