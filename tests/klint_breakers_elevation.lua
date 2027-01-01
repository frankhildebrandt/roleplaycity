local world = require("engine.world").new(require("games.linden").layout)
local Frame = require("games.linden.scenery.city.frame")
local Glimmer = require("games.linden.scenery.glimmer")
local M = require("games.linden.scenery.materials")
local City = require("games.linden.klint.city")
local Leaves = require("games.linden.klint.homes.leaves")
local residence = require("games.linden.klint.breakers.residence")
local Garage = require("games.linden.klint.breakers.garage")
local origin = {x=0,y=0,z=0,yaw=0}
local min,max,abs = math.min,math.max,math.abs

-- Read the outward rectangles in house coordinates. No lit or furnished panes at this distance.
local function draw(b,detail)
    local mesh = {boxes={},count=0}
    local function material(color)
        local layer = color-color%0x1000000
        assert(layer~=M.pane and layer~=0x18000000 and (not M.isPane(color) or layer==M.glass or layer==M.lit),b.address)
    end
    function mesh:box(x,y,z,w,h,d,color)
        material(color)
        assert(not b.residents or color~=b.palette.glass,b.address.." glass box")
        self.boxes[#self.boxes+1] = {x=x,y=y,z=z,w=w,h=h,d=d,color=color}
        self.count = self.count+12
    end
    function mesh:triangle(x,y,z,u,v,w,a,h,c,color)
        material(color)
        self.count = self.count+1
        if y~=v or h<=y or a~=u or c~=w then return end
        local side = x==u
        local left,right = side and w or x,side and z or u
        local at,from,to = side and x or z,min(left,right),max(left,right)
        for _,q in ipairs(self) do
            if q.side==side and abs(q.at-at)<0.004 and min(q.high,h)>max(q.low,y)+0.001 then
                assert(min(q.to,to)<=max(q.from,from)+0.001,b.address.." overlapping panels")
            end
        end
        self[#self+1] = {side=side,at=at,from=from,to=to,low=y,high=h,out=right>left and 1 or -1,color=color}
    end
    residence(Frame.new(mesh,origin,origin,detail),b)
    return mesh
end

-- A side panel can disappear only when a solid block encloses the whole rectangle.
local function enclosed(q,blocks)
    if not q.side then return false end
    for _,m in ipairs(blocks) do
        if abs(q.at-m.x)<m.w/2 and q.from>=m.z-m.d/2 and q.to<=m.z+m.d/2
            and q.low>=m.y-m.h/2 and q.high<=m.y+m.h/2 then return true end
    end
    return false
end

-- A tile is replaced in one step. The visible spans, their normals and colours must agree.
local function skyline(b,mesh,far)
    assert(#far.boxes==#mesh.boxes,b.address)
    for i,box in ipairs(mesh.boxes) do
        for key,v in pairs(box) do assert(far.boxes[i][key]==v,b.address.." skyline block") end
    end
    local i = 0
    for _,q in ipairs(mesh) do
        if not enclosed(q,far.boxes) then
            i = i+1
            local other = assert(far[i],b.address.." missing skyline panel")
            for key,v in pairs(q) do assert(other[key]==v,b.address.." skyline "..key) end
        end
    end
    assert(i==#far and far.count==mesh.count-2*(#mesh-i),b.address)
end

-- Check that the actual skyline patch includes the panels in world space.
local function patch(b)
    local function skip() end
    local g = {box=skip,tube=skip,oval=skip,vertexCount=function() return 0 end}
    local missing = {}
    function g:triangle(...) missing[table.concat({...},",")] = true end
    residence(Frame.new(g,origin,b,3),b)
    function g:triangle(...) missing[table.concat({...},",")] = nil end
    local cell = world.grid:at(b.x,b.z)
    City.horizon(g,{x=cell.x-24,z=cell.z-24,size=48,lamps=Glimmer.new()})
    assert(not next(missing),b.address.." incomplete horizon patch")
end

-- Probe the real room outlines, including the offset entrance, high bath windows and recessed decks.
local function check(b,mesh)
    local home,p = b.residents,b.palette
    local function at(side,line,u,y,out)
        for _,q in ipairs(mesh) do
            if q.side==side and q.out==out and abs(q.at-line)<0.001
                and q.from<=u and q.to>=u and q.low<y and q.high>y then return q.color end
        end
    end
    for n=0,home.top do
        local y = home.heights[n]
        for _,f in ipairs(home.outline(n)) do
            local side = f.upright or false
            assert(at(side,f.at,(f.from+f.to)/2,y+1.3,f.out),b.address.." open wall")
            for _,o in ipairs(home.plans[n].openings) do
                if o.face==f.name then
                    local height = home.y-b.y+(o.low+o.high)/2
                    assert(at(side,f.at,o.at,height,f.out)==p.lit,b.address.." window")
                    if f.space.kind=="bath" then
                        assert(at(side,f.at,o.at,y+1,f.out)==p.stone,b.address.." bath sill")
                    end
                end
            end
        end
        if n>0 and home.form.name=="estate" then
            for _,e in ipairs(home.plans[n].walls) do
                if e.kind=="rail" then
                    local found = at(e.upright or false,e.at,(e.from+e.to)/2,y+home.y-b.y+1.07,e.a and 1 or -1)
                    assert(found==p.metal,b.address.." railing")
                end
            end
        elseif n>0 then
            local front = home.form.decks[n].z2-0.02
            assert(at(false,front,0,y+home.y-b.y+1.07,1)==p.metal,b.address.." railing")
        end
        if n==1 and home.form.name=="pier" then
            local pier = home.form.blocks[1]
            for i=-1,1 do
                local u = pier.x+i*pier.w*0.45
                assert(at(false,home.form[n].z2,u,y+1.3,1)==p.stone,b.address.." split pier")
            end
        end
    end
    for _,d in ipairs(home.plans[0].doors) do
        if d.style=="house" then
            assert(at(false,d.z,d.x,1.3,1)==Leaves.tint(home,d),b.address.." door")
            assert(at(false,d.z,d.x+d.width/2+0.24,1.3,1)==p.wood,b.address.." door surround")
        end
    end
    local wing = home.form.wing.x
    local front = b.d/2-(b.garage and 0 or 0.18)
    assert(at(false,front,wing,1.3,1)==(b.garage and Garage.color(b) or p.wood),b.address.." wing")
end

-- Crossing the room radius must not expose the trees behind an unfurnished villa.
local function windows(home)
    local tiles = require("engine.client.tiles").new(world.grid,{})
    local inner = require("games.linden.klint.homes.interior").new()
    local id = world.grid:at(home.host.x,home.host.z).id
    local count
    function inner.covers:draw(_,b)
        if b==home then count = count+1 end
    end
    local function expect(distance,detail,fading,visible)
        tiles.loaded[id] = detail and {detail=detail}
        tiles.fades[id] = fading and {detail=fading}
        inner:update(world,{x=home.x,z=home.z-distance})
        count = 0
        inner:draw({},tiles)
        assert(count==(visible and 1 or 0),home.address.." window covers at "..distance)
    end
    expect(169.999,1,nil,true)
    expect(170.001,1,nil,true)
    expect(170.001,2,1,true)
    expect(170.001,2,nil,false)
    expect(169.999,2,nil,false)
    expect(169.999,1,2,true)
    expect(220,0,1,true)
    tiles.pending = {[id]={detail=1}}
    expect(220,nil,nil,false)
end

local lived,closed,saved = 0,0,0
for _,b in ipairs(require("games.linden.klint.oldtown").houses) do
    if b.home=="villa" then
        local mesh,far = draw(b,2),draw(b,3)
        if b.residents then
            windows(b.residents)
            check(b,mesh)
            skyline(b,mesh,far)
            patch(b)
            -- Keep the original glass pavilion as the budget reference for this exact plot.
            local plain = draw(setmetatable({residents=false},{__index=b}),3)
            assert(#mesh.boxes<#plain.boxes and mesh.count<2*plain.count,b.address)
            lived,saved = lived+1,saved+mesh.count-far.count
        else
            assert(#mesh.boxes==#far.boxes and mesh.count==far.count,b.address)
            closed = closed+1
        end
    end
end
assert(lived>0 and closed>0)
print(("PASS Breakers L2/L3 · %d occupied, %d unchanged, %d hidden triangles omitted"):format(lived,closed,saved))
