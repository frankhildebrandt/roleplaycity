-- Each partition, its door and the sanitary fittings use the same stall centre line.
local Washrooms = {
    left = {-8.135,-6.565},
    right = {-5.10,-4.05,-3.00},
}
local panel, edge, steel = 0x345551, 0x223b3b, 0xb9bdb8
local threshold, width = -20.8, 0.82
local partitions = {}

local function partition(x,z,w,d)
    partitions[#partitions+1] = {x=x,z=z,w=w,d=d}
end

for _,row in ipairs({Washrooms.left,Washrooms.right}) do
    local pitch = row[2]-row[1]
    local wing = (pitch-width)/2
    for i,x in ipairs(row) do
        if i>1 then partition(x-pitch/2,-21.835,0.058,1.97) end
        for s=-1,1,2 do partition(x+s*(width+wing)/2,threshold,wing,0.104) end
    end
end

-- Leave room for the outward swing in the aisle. Inside, step past the latch to use the seat.
local function reachable(door,player)
    local v = player.z-door.z
    return (player.state.floor or 0)==0 and math.abs(player.x-door.x)<0.48 and v>=-0.72 and v<=1.62
end

function Washrooms.doors(place)
    local index = 0
    for _,row in ipairs({Washrooms.left,Washrooms.right}) do
        for _,x in ipairs(row) do
            index = index+1
            local spec = {x=x,z=threshold,w=width,h=2.14,style="privacy",swing=1,single=true,manual=true}
            local door = place(spec,index)
            door.reachable,door.cubicle = reachable,true
        end
    end
end

function Washrooms.fit(solid)
    for _,p in ipairs(partitions) do solid(p.x,p.z,p.w,p.d,2.13,0.06) end
    solid(-8.715,-18.76,0.41,1.90,1.13,0.14)
end

-- A continuous stainless trough with a rolled lip, two flush valves and a trapped outlet.
local function trough(k,z)
    local v = z-18.76
    k:box(-8.89,0.95,v,0.045,0.86,1.89,steel)
    k:box(-8.71,0.51,v,0.4,0.045,1.88,0x818e8d)
    k:box(-8.54,0.56,v,0.056,0.15,1.9,steel)
    k:tube(-8.54,0.64,v-0.95,-8.54,0.64,v+0.95,0.024,0.024,12,steel)
    k:tube(-8.82,1.26,v-0.91,-8.82,1.26,v+0.91,0.026,0.026,12,steel)
    k:tube(-8.71,0.53,v,-8.71,0.54,v,0.054,0.054,12,edge)
    k:tube(-8.71,0.51,v,-8.71,0.27,v,0.041,0.041,12,steel)
    k:tube(-8.71,0.27,v,-8.94,0.27,v,0.041,0.041,12,steel)
    for s=-1,1,2 do
        k:box(-8.71,0.58,v+s*0.94,0.39,0.16,0.023,steel)
        k:box(-8.79,0.37,v+s*0.72,0.26,0.24,0.042,0x657472)
        local a = v+s*0.48
        k:tube(-8.82,1.26,a,-8.82,1.48,a,0.022,0.022,12,steel)
        k:tube(-8.93,1.48,a,-8.78,1.48,a,0.049,0.049,12,steel)
        k:tube(-8.78,1.48,a,-8.764,1.48,a,0.032,0.032,12,edge)
    end
end

function Washrooms.draw(k,z)
    for _,p in ipairs(partitions) do
        k:box(p.x,1.125,z+p.z,p.w,2.13,p.d,panel)
        k:box(p.x,2.2,z+p.z,p.w+0.006,0.04,p.d+0.006,edge)
        if p.d>1 then
            k:tube(p.x,0.012,z-21,p.x,0.17,z-21,0.033,0.033,10,steel)
        end
    end
    for _,x in ipairs({-7.35,-4.05}) do
        k:box(x,2.225,z+threshold,3.16,0.08,0.125,edge)
        k:box(x,2.235,z+threshold+0.065,3.12,0.019,0.009,steel)
    end
    trough(k,z)
end

return Washrooms
