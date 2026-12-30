local M = require("games.linden.scenery.materials")
local Fixtures = require("games.linden.places.cape.fixtures")
local white, orange, dark = 0xfff0cf, 0xf16925, 0x404f51
local hub, radius = 14, 7.72
local Pad = {}

-- Keep the marked disk entirely free of colliders. The inset beacons are outside the ring.
function Pad.install(site)
    site:box(8.16,3.54,-7.76, 0.2,7.19,0.2)
    for s = -1, 1, 2 do
        site:light(hub,0.26,s*7.18, 3.64,0x68ffd3,0.75,true)
    end
end

local function windsock(k)
    local x, z = 8.16, -7.76
    k:tube(x,-0.16,z, x,7.02,z, 0.096,0.063,5,dark)
    k:box(x,7.08,z, 0.21,0.26,0.21,0x18ff5b27)
    k:tube(x,6.51,z, x+0.65,6.91,z, 0.044,0.044,4,dark)
    k:tube(x,6.51,z, x+0.65,6.11,z, 0.044,0.044,4,dark)
    k:flag(x+0.65, z, function()
        for i = 0, 4 do
            local u, r, y = x+0.65+i*0.52, 0.4-0.041*i, 6.51-i*i*0.032
            k:tube(u,y,z, u+0.52,y-(2*i+1)*0.032,z, r,r-0.041,k.detail == 0 and 8 or 5,i%2 == 0 and orange or white)
        end
    end)
end

function Pad.draw(k)
    local n = ({40, 28, 20, 12})[k.detail+1]
    windsock(k)
    k:tube(hub,-0.28,0, hub,0.014,0, radius,radius,n,M.asphalt+0x626e6b)
    Fixtures.ring(k,hub,0.026,0, 5.57,5.91,n,0xffd66b)
    k:box(hub,0.019,0, 2.82,0.022,0.752,white)
    for s = -1, 1, 2 do k:box(hub+s*1.72,0.019,0, 0.8,0.022,5.23,white) end
    if k.detail >= 2 then return end
    for i = 0, 11 do
        local x, z = hub+7.18*math.cos(i*math.pi/6), 7.18*math.sin(i*math.pi/6)
        k:box(x,0.027,z, 0.342,0.049,0.342,dark)
        k:box(x,0.062,z, 0.228,0.049,0.228,0x184fffb7)
    end
    k:box(5.41,-0.052,5.13, 5.81,0.138,2.38,M.concrete+0xafad9d)
    if k.detail == 0 then
        for i = 0, 7 do k:box(3.12+0.633*i,0.018,5.13, 0.266,0.018,1.63,white) end
    end
end

return Pad
