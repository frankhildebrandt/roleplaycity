-- Footprints between the places people like, pressed into the sand with every second step to the other side.
local Terrain = require("games.linden.island.terrain")
local Grounds = require("games.linden.klint.grounds")
local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Trails = {}
local hollow, rim = M.sand+0x9c8350, M.sand+0xcdb680
local round = {1,1,1,1,1,1}
local stride, width = 0.68, 0.12
local routes = {
    {{886,13005},{896,13011},{905,13014},{913,13014},{955,13018},{984,13011},{1008,12979},{1017,12952}},
    {{903,13013},{905,13023}}, {{1017,12952},{1030,12956}},
    {{1019,12944},{1040,12916},{1082,12875},{1089,12869}}, {{1092,12869},{1104,12888}},
    {{716,12974},{716,12988}}, {{719,12971},{748,12958},{786,12965}},
    {{798,12964},{826,12986},{850,12998}}, {{612,12956},{636,12945},{668,12956},{690,12970},{712,12973}},
}
local steps = {}

-- A slow weave keeps the trail from looking ruled.
for r,route in ipairs(routes) do
    local n = 0
    for i = 2,#route do
        local a,b = route[i-1],route[i]
        local dx,dz = b[1]-a[1],b[2]-a[2]
        local length = math.sqrt(dx*dx+dz*dz)
        dx,dz = dx/length,dz/length
        for t = 0,length-stride,stride do
            n = n+1
            local off = (n%2*2-1)*width+0.5*math.sin(n*0.11+r)
            steps[#steps+1] = {x=a[1]+dx*t-dz*off,z=a[2]+dz*t+dx*off,
                yaw=math.atan2(-dz,dx)+(n%2*2-1)*0.1}
        end
    end
end

function Trails.draw(g,cell)
    for _,p in ipairs(steps) do
        local x,z = p.x-cell.x,p.z-cell.z
        if x >= -24 and x < 24 and z >= -24 and z < 24 then
            local k = Frame.new(g,cell,p,0)
            k.y = Terrain.interpolate(p.x,p.z,Grounds.height)+0.014
            Paint.spot(k,0.06,0,0,0.13,0.075,hollow,round,rim)
            Paint.spot(k,-0.1,0,0,0.075,0.06,hollow,round,rim)
        end
    end
end

return Trails
