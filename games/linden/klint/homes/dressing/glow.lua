local Glow = {}
-- Height of the bulb above the foot of a lamp, reach and strength.
local lamps = {
    klint_wohn_tischlampe={0.36,2.8,0.34},moewenhof_stehlampe={1.5,3.6,0.42},polizei_schreibtischlampe={0.34,2,0.3},
}

-- Standing and table lamps of a storey in the world. They only light the picture, the server never asks for them.
function Glow.of(level)
    local list = {}
    for _,item in ipairs(level.items) do
        local lamp = lamps[item.shape.id]
        if lamp then list[#list+1] = {x=item.x,y=item.y+lamp[1],z=item.z,range=lamp[2],gain=lamp[3]} end
    end
    return list
end

return Glow
