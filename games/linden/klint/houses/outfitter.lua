local Models = require("games.linden.combat.models")
local Lost = require("games.linden.scenery.traces.models.lost")
local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local mark = require("games.linden.klint.houses.marks")
local Outfitter = {}
local Shelf = {}
Shelf.__index = Shelf
local board, rail, felt = M.planks+0x7d6243, M.iron+0x33383a, 0xa08d62
local screen = {x=3.9, z=-5.35, w=5.2, h=2.62, d=0.16}
local till = {x=3, z=-3, w=3.2, h=1.03, d=0.84}
local case = {x=-3.1, z=-5.9, w=2.6, h=0.98, d=0.86}

-- A turned stand that accepts the drawing calls of the hand-held weapon meshes.
local function shelf(k, x, y, z, yaw)
    local b = k.b
    return setmetatable({g=k.g, x=b.x+x, y=b.y+y, z=b.z+z, yaw=yaw, c=math.cos(yaw), s=math.sin(yaw)}, Shelf)
end

function Shelf:point(x, y, z)
    return self.x + x*self.c + z*self.s, self.y + y, self.z + z*self.c - x*self.s
end

function Shelf:box(x, y, z, w, h, d, color, yaw, pitch, roll)
    local u, v, t = self:point(x, y, z)
    self.g:box(u, v, t, w, h, d, color, self.yaw + (yaw or 0), pitch, roll)
end

function Shelf:tube(x, y, z, u, v, w, r, tip, sides, color)
    local ax, ay, az = self:point(x, y, z)
    local bx, by, bz = self:point(u, v, w)
    self.g:tube(ax, ay, az, bx, by, bz, r, tip, sides, color)
end

function Shelf:triangle(x, y, z, u, v, w, a, b, c, color)
    local ax, ay, az = self:point(x, y, z)
    local bx, by, bz = self:point(u, v, w)
    local cx, cy, cz = self:point(a, b, c)
    self.g:triangle(ax, ay, az, bx, by, bz, cx, cy, cz, color)
end

local function row(k, id, count, x, y, z, dx, dz, yaw)
    for i = 0, count-1 do Models[id](shelf(k, x+i*dx, y, z+i*dz, yaw)) end
end

function Outfitter.fit(solid)
    solid(screen.x,screen.z,screen.w,screen.d,screen.h)
    solid(till.x,till.z,till.w,till.d,till.h)
    solid(case.x,case.z,case.w,case.d,case.h)
    solid(-6.78,-5.1,0.34,4.7,2.5)
end

-- Pistols hang behind the till, out of reach from the sales floor. The brass vane marks the counter wall.
local function wall(k, site, z)
    local front = z+screen.z+screen.d/2
    k:box(screen.x,screen.h/2,z+screen.z,screen.w,screen.h,screen.d,board)
    k:box(screen.x,screen.h+0.03,z+screen.z,screen.w+0.08,0.07,screen.d+0.08,rail)
    k:box(screen.x,1.62,front+0.012,3.48,0.92,0.024,felt)
    for i = 0, 1 do
        k:box(screen.x,1.36+i*0.42,front+0.045,3.34,0.022,0.07,rail)
        row(k,"pistol",6,2.62+i*0.12,1.43+i*0.42,front+0.05,0.5,0,math.pi/2)
    end
    k:box(screen.x,2.02,front+0.15,3.5,0.03,0.28,rail)
    k:box(screen.x,2.0,front+0.24,3.3,0.02,0.03,0x01000000+site.light)
end

local function counter(k, site, z)
    local v = z+till.z
    k:box(till.x,0.06,v,till.w-0.1,0.12,till.d-0.1,rail)
    k:box(till.x,0.55,v,till.w,0.86,till.d,M.planks+site.color)
    k:box(till.x,0.93,v+till.d/2+0.006,till.w,0.03,0.012,site.ink)
    k:box(till.x,1.0,v,till.w+0.12,0.06,till.d+0.1,board)
end

-- Bats stand upright on the west wall, with the crowbars on the rail beside them.
local function rack(k, z)
    k:box(-6.9,1.3,z-5.1,0.08,2.4,4.7,board)
    for _,y in ipairs({0.78,1.38}) do k:box(-6.8,y,z-5.1,0.13,0.035,4.6,rail) end
    row(k,"bat",9,-6.7,0.62,z-3.05,0,-0.24,0)
    row(k,"bat",9,-6.7,1.58,z-3.05,0,-0.24,0)
    row(k,"crowbar",8,-6.72,0.92,z-5.55,0,-0.25,0)
    row(k,"crowbar",8,-6.72,1.72,z-5.55,0,-0.25,0)
end

-- The low case in the aisle holds the knives upright in a felt block under glass.
local function knives(k, site, z)
    local v = z+case.z
    k:box(case.x,0.32,v,case.w,0.64,case.d,board)
    k:box(case.x,0.66,v,case.w-0.06,0.04,case.d-0.06,felt)
    for i = -4, 4 do Models.knife(shelf(k,case.x+i*0.26,0.74,v-0.02,math.pi/2)) end
    for s = -1, 1, 2 do
        for t = -1, 1, 2 do
            k:box(case.x+s*(case.w/2-0.02),0.82,v+t*(case.d/2-0.02),0.035,0.34,0.035,rail)
        end
    end
    if M.pane then k:box(case.x,0.985,v,case.w,0.012,case.d,M.pane+0xffffff) end
    mark(k,site,case.x,0.33,v+case.d/2+0.02)
end

function Outfitter.draw(k, site, z)
    wall(k,site,z)
    counter(k,site,z)
    rack(k,z)
    knives(k,site,z)
    local ledge = Frame.new(k.g,{x=0,z=0},{x=k.b.x-4.2,y=k.b.y+0.456,z=k.b.z+z-0.93,yaw=0},k.detail)
    for i = -1, 1 do Lost.rucksack(ledge:at(i*0.62,0,0,i*14)) end
    row(k,"bat",5,3.5,0.64,z-0.98,0.3,0,0)
end

return Outfitter
