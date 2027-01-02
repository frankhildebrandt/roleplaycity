-- Lit rooms in the glass of walkable houses, for viewers so far away that the lamps behind it have faded out. By day and up
-- close only the real rooms are there.
local Frame = require("games.linden.scenery.city.frame")
local Hospital = require("games.linden.klint.hospital")
local KCPD = require("games.linden.klint.kcpd")
local Townhall = require("games.linden.klint.townhall")
local lantern = 0x18000000
-- Colours below the ceiling and above the sill. A room without them stays dark.
local bright,plain,dim = {0x4a4a46,0x32322f},{0x3e3e3b,0x282826},{0x242422,0x191917}
local lights = {bright,plain,bright,dim,plain,bright,false,plain,dim,plain,bright}
-- The rooms of a house change over in four groups, while the lamps behind them fade.
local distances = {98,104,110,116}
local proud,widest = 0.06,6
local houses = {Hospital.glass(),KCPD.glass(),Townhall.glass()}
local Rooms = {}
Rooms.__index = Rooms

function Rooms.new()
    return setmetatable({meshes={}},Rooms)
end

local function panel(k,x,w,h,light)
    local l,r,t,z = x-w/2,x+w/2,h/2,proud
    local high,low = lantern+light[1],lantern+light[2]
    k:tri(l,-t,z,r,-t,z,r,t,z,k.g:vertexColors(low,low,high))
    k:tri(l,-t,z,r,t,z,l,t,z,k.g:vertexColors(low,high,high))
end

-- The glass of a house in runs with centre, yaw, width and height. Each run holds several rooms.
local function build(house)
    local groups,key = {},0
    for i=1,#distances do groups[i] = Geometry.new() end
    for _,run in ipairs(house.runs) do
        local n = math.ceil(run.w/widest)
        for i=1,n do
            key = key+1
            local pick = (key*key*47+key*101)%65521
            local light,g = lights[pick%#lights+1],groups[pick%#groups+1]
            if light then panel(Frame.new(g,house,run,0),((i-0.5)/n-0.5)*run.w,run.w/n,run.h,light) end
        end
    end
    for _,g in ipairs(groups) do g:upload() end
    return groups
end

function Rooms:draw(renderer,eye,lamps)
    if lamps<=0 then return end
    for i,house in ipairs(houses) do
        local away = math.sqrt((eye.x-house.x)^2+(eye.z-house.z)^2)
        for j,distance in ipairs(distances) do
            if away<distance then break end
            self.meshes[i] = self.meshes[i] or build(house)
            renderer:draw(self.meshes[i][j],house.x,0,house.z,0,0,0)
        end
    end
end

return Rooms
