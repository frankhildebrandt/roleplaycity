local Leaves = require("games.linden.klint.homes.leaves")
local M = require("games.linden.scenery.materials")
local Openings = require("games.linden.klint.homes.openings")
local Pictures = require("games.linden.klint.homes.pictures")
local Kit = require("games.linden.scenery.buildings.kit")
local Plan = require("games.linden.klint.homes.plan")
local Covers = {}
Covers.__index = Covers
-- Rooms behind large panes keep their lamps on all night, as soon as somebody sees them for real.
local function glow(b) return b.host and b.host.palette and b.host.palette.lit or M.lit+0x59625f end

-- Closed doors and panes of storeys nobody has entered. They hide the empty shell behind.
function Covers.new()
    return setmetatable({meshes={}},Covers)
end

local function outside(b,d)
    if d.street then return end
    return d.style=="terrace" or b.layout=="gallery" and d.style=="flat"
end

-- A flat panel just behind the outer wall. The opening knows its wall by the line it stands on.
local function panel(mesh,o,at,line,y,w,h,thick,color)
    local across = line-o.out*0.13
    if o.upright then mesh:box(across,y+h/2,at,thick,h,w,color)
    else mesh:box(at,y+h/2,across,w,h,thick,color) end
end

-- The window shader paints the kind of room behind this pane that really lies there.
local function picture(mesh,o,at,line,y,w,h,tint)
    local across = line-o.out*0.13
    local spot = {x=o.upright and across or at,y=0,z=o.upright and at or across,facing=o.out,kind="house"}
    Kit.new(mesh,spot,0):panel(0,y+h/2,0,w,h,tint,o.upright)
end

-- Villas and lobbies stand there with their real rooms long before anybody could recognise a painted one.
local function glasshouse(b,n) return b.outline~=nil or b.glazed and (n==0 or b.site.bright and b.site.bright[n]) end

local function door(mesh,b,n,d)
    local y,w,h = b.heights[n],d.wide or d.width,d.height or 2.12
    local at,line = d.upright and d.z or d.x,d.upright and d.x or d.z
    local wall = {upright=d.upright,out=line>0 and 1 or -1}
    if d.style~="terrace" then return panel(mesh,wall,at,line,y,w,h,0.06,Leaves.tint(b,d)) end
    local inward = -0.3*wall.out
    local space = Plan.at(b.plans[n],d.x+(d.upright and inward or 0),d.z+(d.upright and 0 or inward))
    if glasshouse(b,n) then panel(mesh,wall,at,line,y,w,h,0.02,glow(b))
    else picture(mesh,wall,at,line,y,w,h,Pictures.tint(b,n,space)) end
    for i=-1,1 do panel(mesh,wall,at+i*(w/2-0.04),line,y,0.08,h,0.07,Leaves.tint(b,d)) end
    panel(mesh,wall,at,line,y,w,0.16,0.07,Leaves.tint(b,d))
end

-- From afar the glass of a villa or a lobby only shines.
local function panes(mesh,b,n)
    local out = {}
    for _,f in ipairs(Openings.faces(b,n)) do out[f.name] = f.out or (f.at<0 and -1 or 1) end
    for _,o in ipairs(b.plans[n].openings) do
        if o.face then panel(mesh,{upright=o.upright,out=out[o.face]},o.at,o.line,o.low,o.width,o.high-o.low,0.02,glow(b)) end
    end
end

local function build(b,n)
    local mesh = Geometry.new()
    for _,d in ipairs(b.plans[n].doors) do
        if outside(b,d) then door(mesh,b,n,d) end
    end
    if glasshouse(b,n) then panes(mesh,b,n) end
    if mesh:vertexCount()==0 then return false end
    mesh:upload()
    return mesh
end

function Covers:draw(renderer,b,loaded)
    local own = self.meshes[b]
    if not own then
        own = {}
        for n=0,b.top do own[n] = build(b,n) end
        self.meshes[b] = own
    end
    for n=0,b.top do
        if own[n] and not loaded(n) then renderer:draw(own[n],b.x,b.y,b.z,b.yaw,0,0) end
    end
end

return Covers
