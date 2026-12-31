if not ... then package.path = "./?.lua;./?/init.lua;" .. package.path end
local Frame = require("games.linden.scenery.city.frame")
local Live = require("games.linden.scenery.traces.models.live")
local Walk = require("games.linden.klint.sidewalk")
local props = {"gitarrenkoffer","verstaerker","plattenkiste","setliste"}

-- Collect the corners of every shape in drawing order. A box pitches after it has turned, as in native Geometry.
local function recorder()
    local mesh = {points={},shapes=0}
    local function add(...) mesh.points[#mesh.points+1] = {...} end
    function mesh:triangle(a,b,c,d,e,f,g,h,i)
        self.shapes = self.shapes+1
        add(a,b,c)
        add(d,e,f)
        add(g,h,i)
    end
    function mesh:box(x,y,z,w,h,d,_,yaw,pitch)
        self.shapes = self.shapes+1
        local c,s = math.cos(yaw or 0),math.sin(yaw or 0)
        local p,q = math.cos(pitch or 0),math.sin(pitch or 0)
        for i=0,7 do
            local u,v,t = (i%2-0.5)*w,(math.floor(i/2)%2-0.5)*h,(math.floor(i/4)-0.5)*d
            local r,l = u*c+t*s,t*c-u*s
            add(x+r,y+v*p-l*q,z+v*q+l*p)
        end
    end
    function mesh:tube(x,y,z,u,v,w)
        self.shapes = self.shapes+1
        add(x,y,z)
        add(u,v,w)
    end
    return mesh
end

-- Draw the real scene and keep the shapes of each prop apart.
local function draw(cell,item,detail)
    local mesh,parts,original = recorder(),{},{}
    for _,name in ipairs(props) do
        original[name] = Live[name]
        Live[name] = function(k)
            local first = #mesh.points
            original[name](k)
            parts[name] = {first+1,#mesh.points}
        end
    end
    local ok,err = pcall(item.model.draw,Frame.new(mesh,cell,item,detail),item)
    for name,model in pairs(original) do Live[name] = model end
    assert(ok,err)
    return mesh,parts
end

-- Compare every corner of the base with the pavement below it. Nothing else may sink in.
local function measure(cell,item,detail)
    local mesh,parts = draw(cell,item,detail)
    local result = {shapes=mesh.shapes}
    for name,range in pairs(parts) do
        local plain = recorder()
        Live[name](Frame.new(plain,{x=0,z=0},{x=0,y=0,z=0,yaw=0},detail))
        assert(#plain.points==range[2]-range[1]+1)
        local floor = math.huge
        for _,p in ipairs(plain.points) do floor = math.min(floor,p[2]) end
        local base = {low=math.huge,high=-math.huge,lowest=math.huge,corners=0,back=math.huge}
        for i,p in ipairs(plain.points) do
            local x,y,z = unpack(mesh.points[range[1]+i-1])
            local gap = y-Walk.lift(x+cell.x,z+cell.z)
            base.lowest = math.min(base.lowest,gap)
            base.back = math.min(base.back,item.d/2+(z+cell.z-item.z)*math.cos(item.yaw))
            if p[2]<floor+0.000001 then
                base.low,base.high,base.corners = math.min(base.low,gap),math.max(base.high,gap),base.corners+1
            end
        end
        result[name] = base
    end
    return result
end

-- Cases, amplifier and crate stand flush on the falling forecourt. The set list lies on it like a sheet of paper.
local function check(cell,item)
    for detail=0,1 do
        local result = measure(cell,item,detail)
        for _,name in ipairs(props) do
            local base = result[name]
            if base then
                local text = ("%s at %.2f / %.2f, base %.2f to %.2f mm"):format(name,item.x,item.z,base.low*1000,base.high*1000)
                local paper = name=="setliste" and 0.0025 or 0
                assert(base.corners>3 and base.low>paper-0.0011 and base.high<paper+0.0011,text)
                assert(base.lowest>-0.0011,text)
                assert(base.back>0,name.." leans out of its place")
            else
                assert(detail==1 and (name=="plattenkiste" or name=="setliste"),name)
            end
        end
    end
end

if ... then return check end
local Game = require("games.linden")
local bounds = require("games.linden.klint.plan").bounds
local sites = 0
require("engine.world").new(Game.layout).grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
    for _,item in ipairs(cell.furniture or {}) do
        if item.kind=="soundcheck" then
            sites = sites+1
            check(cell,item)
        end
    end
end)
assert(sites==5)
print("Klint · "..sites.." soundchecks stand flush on the sloping forecourt")
