-- Both lounges stand on timber at the corners with a view of the runway. Measures in the frame of the house.
local Terrace = {lounges={x=12.9,z=5.5,w=6.8,d=6}}

-- Sofas and armchairs around a low table, shaded by a sail.
local function lounge(place,side)
    local x,z = side*Terrace.lounges.x,Terrace.lounges.z
    place("eigenheim_sonnensegel",x,z,side==1 and 0 or 180)
    place("eigenheim_lattentisch",x,z,0,0.02)
    place("klint_wohn_leinensofa",x,z+1.45,180,0.02)
    for i=-1,1,2 do
        place("eigenheim_terrassensessel",x+i*0.75,z-1.45,0,0.02)
        place("zitrusbaum",x+i*2.6,z+3.4,0)
    end
    place("kneipe_windlicht",x+0.3,z,0,0.44)
end

local function meal(place,x,z)
    place("bistrotisch",x,z)
    place("kneipe_windlicht",x,z,0,0.78)
    for i=-1,1,2 do place("eigenheim_flechtstuhl",x+i*0.86,z,-90*i) end
end

-- Deck chairs rest against the quiet rear side, each pair shares a small table.
local function chairs(place,x)
    for i=-1,1,2 do place("lotsen_deckstuhl",x+i*0.85,-8.2,0) end
    place("klint_wohn_beistelltisch",x,-8.1)
end

-- The widest space of the roof stands for the whole terrace, all others stay empty.
function Terrace.furnish(place,space)
    if space.x2-space.x1<20 then return end
    for side=-1,1,2 do lounge(place,side) end
    for i=-1,1 do meal(place,i*4.2,4.6) end
    for i=-3,3,2 do place("zitrusbaum",i*2.3,8.9) end
    for i=0,2 do chairs(place,4+i*4.6) end
    chairs(place,-12.8)
    for _,x in ipairs({-7.9,-4.85}) do place("krankenhaus_gruenpflanze",x,-3.2) end
    for i=-3,3 do place("eigenheim_wegleuchte",i*2.3+1.15,2.5) end
end

return Terrace
