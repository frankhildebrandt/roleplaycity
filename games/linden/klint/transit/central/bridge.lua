local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local green,worn,iron = M.iron+0x4a6a60,M.iron+0x6c5a48,M.iron+0x303636
local low,high,span = 9.3,12.9,26.2

-- Half of a crossed steel girder between the two office wings, high above the lanes. Its pipes carry the steam to the
-- other house. Local +X runs along the girder.
local function girder(k,seed)
    for _,y in ipairs({low,high}) do k:box(0,y,0,span,0.5,0.56,green) end
    local count = 5
    local step = span/count
    for i=1,count do
        local x = (i-(count+1)/2)*step
        for s=-1,1,2 do
            if k.detail>1 then
                local length,slope = math.sqrt(step^2+(high-low)^2),math.deg(math.atan2(high-low,step))
                Paint.face(k,x,(low+high)/2,0.1,length,0.34,green,s*slope)
                Paint.face(k:at(0,0,0,180),-x,(low+high)/2,0.1,length,0.34,green,s*slope)
            else k:rod(x-step/2,(low+high)/2-s*(high-low)/2,s*0.09,x+step/2,(low+high)/2+s*(high-low)/2,s*0.09,0.2,green) end
        end
        if k.detail<2 then
            k:box(x-step/2,(low+high)/2,0,0.34,high-low,0.4,(i+seed)%3==0 and worn or green)
            k:box(x,(low+high)/2,0,0.8,0.8,0.44,(i+seed)%2==0 and worn or green)
        end
    end
    if k.detail>1 then return end
    k:rod(-span/2,low+0.5,0,span/2,low+0.5,0,0.2,M.iron+0x8d8f88,8)
    k:box(0,high+0.28,0,span,0.06,0.9,iron)
end

return function(site)
    for s=-1,1,2 do
        for t=-1,1,2 do site.part(girder,264+t*span/2,12024+s*24,0,s+2*t) end
    end
end
