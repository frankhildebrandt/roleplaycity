local Game = require("games.linden")
local Frame = require("games.linden.scenery.city.frame")
local Mesh = require("tests.klint_airport_fleet.mesh")
local grid = require("engine.world").new(Game.layout).grid
local tyre = {[0x222325]=true,[0x2c2c2b]=true,[0x131415]=true}
local slab = 0.021

-- Every truck keeps its place, heading and collision box.
local placements = {
    {"fuel",-327.2,13112,0},{"cold",-289,13105.42,0},{"cargo",-265,13105.42,0},{"cold",-215,13107.42,0},
    {"cargo",-191,13107.42,0},{"cargo",-137,13112,-28},{"fuel",-307,13119,94},{"cold",-233,13119,94},
    {"cold",-156,13119,94},{"fire",179,13094,0},{"fire",195,13092,0},
}
local kinds,tiles,trucks = {},{},0
for _,p in ipairs(placements) do
    local cell = grid:get(grid:index(p[2]),grid:index(p[3]))
    local part,solid
    for _,q in ipairs(cell.airfield) do
        if q.x==p[2] and q.z==p[3] and q.args[1]==p[1] then part = assert(not part and q) end
    end
    for _,b in ipairs(cell.solids) do
        if b.x==p[2] and b.z==p[3] and b.w==2.64 then solid = assert(not solid and b) end
    end
    assert(part and part.y==0 and part.yaw==math.rad(p[4]) and #part.args==1,p[1].." is missing")
    assert(solid.d==8.63 and solid.h==(p[1]=="fire" and 3.17 or 3.66) and solid.y==0 and solid.volume)
    assert(solid.cos==math.cos(part.yaw) and solid.sin==math.sin(part.yaw))
    kinds[p[1]],p.part,p.cell = part.draw,part,cell
    tiles[cell] = true
end
for cell in pairs(tiles) do
    for _,q in ipairs(cell.airfield) do trucks = trucks+(kinds[q.args[1]] and 1 or 0) end
end
assert(trucks==#placements)

local function record(draw,detail,cell,part)
    local mesh = Mesh.new()
    local k = Frame.new(mesh,cell or {x=0,z=0},part or {x=0,y=0,z=0,yaw=0},detail)
    draw(k,unpack(part and part.args or {}))
    return mesh
end

-- Six treads stand on one level facet each. Nothing else comes near the ground.
local function contact(mesh,name)
    local wheels = {}
    for _,t in ipairs(mesh) do
        for j=1,7,3 do
            assert(t[j+1]>slab-1e-6,name.." sinks into the slab")
            if t[j+1]<slab+1e-6 then
                local side,axle = t[j]<0 and -1 or 1
                for _,z in ipairs({3.04,-2.14,-3.39}) do if math.abs(t[j+2]-z)<0.3 then axle = z end end
                assert(axle and tyre[t[10]%2^24],name.." touches the ground beside its wheels")
                local id = side.."/"..axle
                local w = wheels[id] or {n=0,axle=axle,lo={9,9},hi={-9,-9}}
                if not wheels[id] then wheels[#wheels+1],wheels[id] = w,w end
                w.lo[1],w.hi[1] = math.min(w.lo[1],side*t[j]),math.max(w.hi[1],side*t[j])
                w.lo[2],w.hi[2] = math.min(w.lo[2],t[j+2]-axle),math.max(w.hi[2],t[j+2]-axle)
            end
        end
    end
    assert(#wheels==6,name.." stands on "..#wheels.." wheels")
    for _,w in ipairs(wheels) do
        w.width,w.length = w.hi[1]-w.lo[1],w.hi[2]-w.lo[2]
        assert(w.width>0.24 and w.length>0.17 and w.length<0.5 and math.abs(w.lo[2]+w.hi[2])<1e-6,name.." stands on an edge")
    end
    return wheels
end

-- The tyres keep clear of the arches, the mudguards and the frame.
local function clear(mesh,name)
    local tyres,rest = {},{}
    for _,t in ipairs(mesh) do
        local z = (t[3]+t[6]+t[9])/3
        local near = math.min(math.abs(z-3.04),math.abs(z+2.14),math.abs(z+3.39))<0.52
        local reach = math.max(t[2],t[5],t[8])<1.12 and math.min(math.abs(t[1]),math.abs(t[4]),math.abs(t[7]))>0.75
        local list = tyre[t[10]] and near and reach and tyres or rest
        list[#list+1] = t
    end
    assert(#tyres>=6*35,name.." has lost tyre faces")
    local a,b = Mesh.cut(tyres,rest)
    assert(not a,a and ("%s: a tyre at %.2f, %.2f, %.2f cuts colour %x"):format(name,a[1],a[2],a[3],b[10]))
end

-- Mirrors stand out above head height. Everything below them stays inside the collision box.
local function outline(mesh,kind,detail)
    local low,all = {},mesh
    for _,t in ipairs(mesh) do if math.max(t[2],t[5],t[8])<2.1 then low[#low+1] = t end end
    local lo,hi = Mesh.bounds(all)
    assert(lo[1]>-1.6 and hi[1]<1.6 and lo[3]>=-8.63/2-0.03 and hi[3]<=8.63/2+0.05,kind.." is too long at "..detail)
    assert(hi[2]<=(kind=="fire" and 3.66 or 3.9),kind.." is too high")
    local a,b = Mesh.bounds(low)
    assert(a[1]>=-1.34 and b[1]<=1.34,("%s is %.3f wide at %d"):format(kind,b[1]-a[1],detail))
    return {a[1],b[1],lo[2],hi[2],lo[3],hi[3]}
end

local limits = {fire={9700,2310,400},fuel={8300,1970,420},cold={7200,1860,360},cargo={7600,1790,340}}
for _,kind in ipairs({"fire","fuel","cold","cargo"}) do
    local near,previous
    local draw = function(k) kinds[kind](k,kind) end
    for detail=0,2 do
        local mesh = record(draw,detail)
        local name = kind.." at detail "..detail
        assert(#mesh<=limits[kind][detail+1],name..": "..#mesh.." triangles")
        assert(not previous or #mesh<previous/3.5,name.." hardly saves anything")
        previous = #mesh
        local wheels = contact(mesh,name)
        clear(mesh,name)
        local shape = outline(mesh,kind,detail)
        near = near or shape
        -- From 60 m on, only thin rails and ladders on the roof may drop out of the outline.
        for i=1,6 do
            assert(math.abs(shape[i]-near[i])<(detail==1 and 0.05 or 0.19),
                ("%s: outline %d moves from %.3f to %.3f"):format(name,i,near[i],shape[i]))
        end
        print(("%s: %d triangles, contact %.0f x %.0f mm in front, %.0f x %.0f mm at the rear"):format(name,#mesh,
            1000*wheels[1].width,1000*wheels[1].length,1000*wheels[#wheels].width,1000*wheels[#wheels].length))
    end
    assert(#record(draw,3)==0)
end

-- Height of the highest level face of the surroundings below a point.
local function ground(mesh,x,z)
    local top = -math.huge
    for _,t in ipairs(mesh) do
        if t[2]==t[5] and t[5]==t[8] and t[2]<0.5 then
            local a = (t[4]-t[1])*(z-t[3])-(t[6]-t[3])*(x-t[1])
            local b = (t[7]-t[4])*(z-t[6])-(t[9]-t[6])*(x-t[4])
            local c = (t[1]-t[7])*(z-t[9])-(t[3]-t[9])*(x-t[7])
            if math.min(a,b,c)>=0 or math.max(a,b,c)<=0 then top = math.max(top,t[2]) end
        end
    end
    return top
end

-- All eleven real places: the slab reaches below each wheel, painted marks lie at most 12 mm above it.
for detail=0,2 do
    local low,high = math.huge,-math.huge
    for _,p in ipairs(placements) do
        local c,s = math.cos(p.part.yaw),math.sin(p.part.yaw)
        local floor = Mesh.new()
        for x=-48,48,48 do
            for z=-48,48,48 do
                local cell = grid:get(grid:index(p[2]+x),grid:index(p[3]+z))
                for _,q in ipairs(cell and cell.airfield or {}) do
                    if not kinds[q.args[1]] then q.draw(Frame.new(floor,{x=0,z=0},q,detail),unpack(q.args)) end
                end
            end
        end
        for side=-1,1,2 do
            for _,v in ipairs({3.04,-2.14,-3.39}) do
                local u = side*1.08
                local y = ground(floor,p[2]+u*c+v*s,p[3]+v*c-u*s)
                assert(y>=slab and y<=0.0331,("No slab below a wheel of %s at %g, %g: %g"):format(p[1],p[2],p[3],y))
                low,high = math.min(low,y),math.max(high,y)
            end
        end
    end
    print(("Ground below 66 wheels at detail %d: %.0f to %.0f mm, treads at %.0f mm"):format(detail,1000*low,1000*high,1000*slab))
end

-- Trucks per tile. The distant level costs less than the plain boxes did, whose busiest tile held 1480 triangles.
local peaks = {0,0,0}
for cell in pairs(tiles) do
    for detail=0,2 do
        local mesh = Mesh.new()
        for _,q in ipairs(cell.airfield) do
            if kinds[q.args[1]] then q.draw(Frame.new(mesh,cell,q,detail),unpack(q.args)) end
        end
        peaks[detail+1] = math.max(peaks[detail+1],#mesh)
    end
end
assert(peaks[1]<=23100 and peaks[2]<=5650 and peaks[3]<=1150,table.concat(peaks,", "))
print("Trucks in the busiest tile: "..table.concat(peaks,", ").." triangles")
