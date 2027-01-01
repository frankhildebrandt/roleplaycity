-- Saw-tooth roofs of the mills: steep panes to one side, sheet metal to the other, and a strip with ducts around them.
local M = require("games.linden.scenery.materials")
local Programmes = require("games.linden.klint.rooftops.programmes")
local Rooftops = require("games.linden.scenery.rooftops")
local Spot = require("games.linden.scenery.rooftops.spot")
local Sheds = {}
local iron,zinc = M.iron+0x343b3c,M.iron+0x7c8385
local sheets = {M.iron+0x5f6b6d,M.iron+0x6f5347,M.iron+0x6b7270}
local panes = {M.glass+0x4a626b,M.glass+0x55686a}

-- One tooth rises towards its panes, which stand almost upright.
local function tooth(s,w,d,rise,wall,sheet,pane)
    local u,v,top = w/2,d/2,d/2-0.5
    s:quad({-u,0.1,-v},{-u,rise,top},{u,rise,top},{u,0.1,-v},sheet)
    s:quad({-u,0.5,v},{u,0.5,v},{u,rise,top},{-u,rise,top},pane)
    s:quad({-u,0,v},{u,0,v},{u,0.5,v},{-u,0.5,v},iron)
    for side=-1,1,2 do
        s:tri(side*u,0,side*v,side*u,0,-side*v,side*u,rise,top,wall)
    end
    s:tri(u,0,v,u,rise,top,u,0.5,v,wall)
    s:tri(-u,0,v,-u,0.5,v,-u,rise,top,wall)
    if s.detail>1 then return end
    s:box(0,rise+0.05,top,w+0.2,0.14,0.3,zinc)
    if s.detail>0 then return end
    for i=0,math.floor(w/1.5) do
        local x = -u+i*1.5
        s:quad({x-0.03,0.5,v+0.02},{x+0.03,0.5,v+0.02},{x+0.03,rise,top+0.02},{x-0.03,rise,top+0.02},iron)
    end
end

function Sheds.draw(k,b,color,y)
    local w,d = b.w*0.8,b.d*0.84
    local count = math.max(3,math.floor(d/5.5))
    local field,span = {x=0,z=0,w=b.w-1.5,d=b.d-1.5},d/count
    local stack = {x=-b.w/4,z=-b.d/4,w=4,d=4}
    local blocked = {{x=0,z=0,w=w,d=d},b.seed%3~=0 and stack or nil}
    local list = Rooftops.plan(field,blocked,Programmes.mill,b.seed)
    Rooftops.draw(k,field,y,list,"bitumen",{wall=color},b.seed)
    for i=1,count do
        tooth(Spot.new(k,0,y+0.03,(i-(count+1)/2)*span),w,span-0.1,2.5,color,sheets[b.seed%#sheets+1],panes[b.seed%2+1])
    end
end

return Sheds
