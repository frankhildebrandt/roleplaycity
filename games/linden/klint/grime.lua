local Plan = require("games.linden.klint.plan")
local M = require("games.linden.scenery.materials")
local Profile = require("games.linden.klint.lanes.profile")
local kerb = Profile.road
local gutter = require("games.linden.klint.wear.gutter")
local Paint = require("games.linden.scenery.traces.paint")
local Coffee = require("games.linden.scenery.traces.models.coffee")
local Returns = require("games.linden.scenery.traces.models.returns")
local Spills = require("games.linden.scenery.traces.models.spills")
local Wrap = require("games.linden.scenery.traces.models.wrappers")
local Grime = {}

local litter = {
    mill = {Wrap.folienrest, Wrap.wickelpapier, Returns.knickdose},
    quay = {Wrap.folienrest, Wrap.wickelpapier, Returns.scherben},
    tenement = {Returns.scherben, Returns.knickdose, Wrap.chipstuete},
    estate = {Wrap.wickelpapier, Wrap.chipstuete, Returns.knickdose},
    loft = {Coffee.kassenbon, Wrap.wickelpapier, Wrap.folienrest},
}
local scraps = {Coffee.kassenbon, Coffee.zuckerbrief}
local waste = {Wrap.faltkarton, Wrap.schmutzbeutel, Wrap.versandtasche, Wrap.pizzaschachtel}
local edge = {1,0.61,1.12,0.76,1.23,0.57,0.98,1.31,0.62}
local wet = {0.91,1.05,0.62,1.02,0.73,1.21}
local sediment = M.palette(M.soil,{0x453e34,0x35312b,0x574837})
local flakes = M.palette(M.wear,{0x805831,0x665131,0x91703f,0x5d5137})

-- Local +Z points into the kerb. Runoff collects the darkest sediment against the stone.
local function drift(k,seed,style,grid)
    local width = 0.46+seed%9*0.078
    Paint.spot(k,0,0.004,-0.13,width,0.098,sediment[seed%3+1],edge)
    Paint.spot(k,-width*0.31,0.006,-0.082,width*0.53,0.061,M.soil+0x302b25,wet)
    for i=1,3+seed%5 do
        local x = width*math.sin(seed+i*2.7)
        local z = -0.07-0.037*((seed+i*3)%5)
        local dx,dz = 0.018+i*0.004,0.028*math.sin(seed+57*i)
        local color = flakes[(seed+i)%4+1]
        -- Both tips settle on the gutter or on the asphalt five millimetres below it.
        local lo,hi = 0.009,0.009
        if grid then
            lo = z-dz < -0.175 and -0.005 or 0
            hi = z+dz < -0.175 and -0.005 or 0
        end
        k:tri(x-dx,lo,z-dz,x-dz/2,0.013,z+dx/2,x+dx,hi,z+dz,color)
        k:tri(x+dx,hi,z+dz,x+dz/2,0.01,z-dx/2,x-dx,lo,z-dz,color)
    end
    local items = litter[style]
    if not items and seed%4~=0 then return end
    items = items or scraps
    items[math.floor(seed/11)%#items+1](k:at(width*0.26,0.007,-0.215,seed))
end

local stains = {
    mill = Spills.kettenfett, quay = Spills.salzausbluehung, estate = Spills.schlammfahne,
    tenement = Spills.fussspur, loft = Spills.kalkspritzer, park = Spills.fussspur,
}
local tracks = {Spills.oelhaut, Spills.reifenbogen, Spills.tropfspur, Spills.wasserstand}

-- Use the intact paving beyond the drain. Shortened kerbs end at a driveway.
function Grime.street(k,s,t,seed,style,finish)
    if k.detail~=0 or finish<22 then return end
    if style=="freight" then style="mill" end
    local yaw = t==1 and 0 or 180
    gutter(k:at(Profile.drain*s,0.035,kerb*t,yaw),s*t,seed,style)
    local track = tracks[math.floor(seed/19)%#tracks+1]
    track(k:at((26+seed%18)*s,0.031,(kerb-1.03)*t,yaw+seed%35-17))
    local x = 19+seed%math.floor(finish-20)
    drift(k:at(x*s,0.035,kerb*t,yaw),seed,style,true)
    if litter[style] and seed%3~=0 then drift(k:at(14.24*s,0.035,kerb*t,yaw),seed+31,style,true) end
    if seed%3==0 or style=="mill" then
        local draw = stains[style] or Spills.kaffeelache
        draw(k:at((x-1.6)*s,0.154,(kerb+1.4)*t,yaw+seed%49-24))
    end
end

-- Old streets are clipped at every crossing. Use only a full-height straight run.
function Grime.lane(k,p)
    local a,b = p.a,p.b
    if a.h~=1 or b.h~=1 then return end
    local dx,dz = b.x-a.x,b.z-a.z
    if dx*dx+dz*dz<49 then return end
    local _,style = Plan.district(p.x,p.z)
    local seed = math.floor(p.x*71+p.z*53)
    if seed%3==1 then return end
    local offset = (seed%11-5)*0.05
    drift(k:at(offset*dx,0.056,offset*dz,math.deg(math.atan2(-dz,dx))),seed,style)
end

function Grime.bin(k,s,t,seed)
    -- Let the fresh trench and patch faces show through the older stain.
    Paint.spot(k,38*s,0.154,(kerb+1)*t,1.16,0.55,M.flags+0x514b41,edge)
    waste[math.floor(seed/13)%#waste+1](k:at(38*s,0.158,(kerb+0.47)*t,seed%13-6))
    Wrap.wickelpapier(k:at(37.24*s,0.157,(kerb+0.44)*t,seed))
    Wrap.folienrest(k:at((38.7+seed%6*0.12)*s,0.157,(kerb+0.42)*t,seed+43))
    Spills.tropfspur(k:at(38.5*s,0.155,(kerb+1.62)*t,seed%23-11))
end

return Grime
