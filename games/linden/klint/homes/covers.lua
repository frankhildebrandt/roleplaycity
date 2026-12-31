local Leaves = require("games.linden.klint.homes.leaves")
local M = require("games.linden.scenery.materials")
local Rooms = require("games.linden.klint.window_rooms")
local Covers = {}
Covers.__index = Covers
local plan = Rooms.plan({style="estate"})

-- Closed doors for balconies and walkways of storeys nobody has entered. They hide the empty shell behind.
function Covers.new()
    return setmetatable({meshes={}},Covers)
end

local function outside(b,d)
    if d.street then return end
    return d.style=="terrace" or b.layout=="gallery" and d.style=="flat"
end

local function build(b,n)
    local mesh
    for _,d in ipairs(b.plans[n].doors) do
        if outside(b,d) then
            mesh = mesh or Geometry.new()
            local y,w,h = b.heights[n],d.wide or d.width,d.height or 2.12
            local z = d.z-(d.z>0 and 0.13 or -0.13)
            if d.style=="terrace" then
                local tint = Rooms.tint(plan,b.seed+n*7+math.floor(d.x*5))
                mesh:box(d.x,y+h/2,z,w,h,0.02,tint)
                for i=-1,1 do mesh:box(d.x+i*(w/2-0.04),y+h/2,z,0.08,h,0.07,Leaves.tint(b,d)) end
                mesh:box(d.x,y+0.08,z,w,0.16,0.07,Leaves.tint(b,d))
            else mesh:box(d.x,y+h/2,z,w,h,0.06,Leaves.tint(b,d)) end
        end
    end
    if mesh then mesh:upload() end
    return mesh or false
end

function Covers:draw(renderer,b,loaded)
    local own = self.meshes[b]
    if not own then
        own = {}
        for n=1,b.top do own[n] = build(b,n) end
        self.meshes[b] = own
    end
    for n=1,b.top do
        if own[n] and not loaded(n) then renderer:draw(own[n],b.x,b.y,b.z,b.yaw,0,0) end
    end
end

return Covers
