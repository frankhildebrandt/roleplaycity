local Block = require("games.linden.klint.homes.block")
local Gallery = {walk=1.6}
local half,length = 1.25,4.5

-- Open walkways run along the rear. A steel stair at the end links them with the yard.
function Gallery.storey(b,plan,spec,upper)
    local wall = -b.d/2
    local out = wall-Gallery.walk
    Block.row(b,plan,spec.front,b.d/2,wall,upper)
    plan:space("gallery",-b.w/2,b.w/2,out,wall,nil,"hall")
    for _,side in ipairs(b.spec.stairs or {-1}) do
        local x = side*(b.w/2-half-0.15)
        if upper or plan.level>0 then
            plan:space("landing",x-half-0.15,x+half+0.15,out-length,out,nil,"hall")
        end
        if upper then b.exterior[plan:flight(x,out,1,half,length,upper)] = true end
    end
end

return Gallery
