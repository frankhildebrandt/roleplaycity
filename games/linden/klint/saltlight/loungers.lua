local Site = require("games.linden.klint.saltlight.site")
local F = require("games.linden.klint.saltlight.finish")
-- Two loungers share one square parasol behind their heads. Local +Z points from the head to the feet. "turn" counts
-- in degrees, "y" is the ground below.
local Loungers = {spread=0.72,mast=-1.35}
local deck,quiet,beach = Site.levels.deck,Site.levels.quiet,Site.beach.y

Loungers.pool = {
    {u=20,v=-8.3,y=deck,turn=0},{u=24.6,v=-8.3,y=deck,turn=0},{u=29.2,v=-8.3,y=deck,turn=0},
    {u=20,v=8.3,y=deck,turn=180},{u=24.6,v=8.3,y=deck,turn=180},{u=29.2,v=8.3,y=deck,turn=180},
    {u=24.4,v=-34.3,y=quiet,turn=90},{u=24.4,v=-30.4,y=quiet,turn=90},{u=24.4,v=-26.5,y=quiet,turn=90},
}
Loungers.beach = {}
for _,v in ipairs({-19.5,-5.4,0,5.4,19.5,24.9,30.3}) do
    table.insert(Loungers.beach,{u=40.2,v=v,y=beach,turn=90})
end

-- A flat canvas pyramid with a deep hem. From above it shows one seam along every ridge.
local function parasol(k)
    local r,low,high = 1.45,2.42,2.95
    k:post(0,-0.3,0,0.03,3.3,F.brass,0.024,8)
    for i=0,3 do
        local side = k:at(0,0,0,90*i)
        side:tri(-r,low,r,r,low,r,0,high,0,F.linen)
        side:tri(r,low,r,-r,low,r,0,high,0,F.linen)
        side:box(0,low-0.08,r,2*r,0.18,0.016,F.night)
        if k.detail<2 then side:rod(0,high,0,r,low+0.006,r,0.014,F.timber,4) end
    end
    if k.detail<2 then k:box(0,0.05,0,0.5,0.1,0.5,F.coping) end
end

function Loungers.build(b)
    for _,list in ipairs({Loungers.pool,Loungers.beach}) do
        for _,p in ipairs(list) do
            local set = b:at(p.u,p.y,p.v,p.turn):at(0,0,Loungers.mast)
            set:draw(0,0,3,parasol)
            set:solid(-0.12,0.12,-0.12,0.12,-0.2,2.3)
        end
    end
end

return Loungers
