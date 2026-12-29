-- Reuse the two upper-storey layers and Klint's two road layers at this address.
local Steps = require("games.linden.klint.kcpd.steps")
local Site = {x=629,z=11987,y=0,yaw=0,heights={[0]=Steps.top,Steps.top+4.5,Steps.top+9,Steps.top+13.5,-4.5}}
function Site.inside(x,z)
    return z>=11987 and z<=12037 and x>=611 and x<=647
end

function Site.ground(x,z)
    local u,v = x-Site.x,z-Site.z
    if math.abs(u)<=Steps.front.width/2 and v<Steps.door then return Steps.height(Steps.front,v) end
    if Site.inside(x,z) then return Site.heights[0] end
    if u>18 and math.abs(v-30)<=Steps.side.width/2 and 18-u>=Steps.side.start then
        return Steps.height(Steps.side,18-u)
    end
    if u>18 and u<=34 and v>=0 and v<=40 then return 0.03 end
end

function Site.lot(x,z)
    return (x==624 or x==672) and (z==12000 or z==12048)
end

function Site.height(level,x,z)
    if level>=1 and level<=3 and Site.inside(x,z) then return Site.heights[level] end
end

return Site
