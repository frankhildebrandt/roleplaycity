local boards = require("games.linden.klint.transit.boards")

-- The feet and braces of an advertisement in the frame of the house below it. It looks over the edge, so its frame
-- reaches back onto the roof.
return function(b)
    for _,p in ipairs(boards) do
        local x,z = (p.x-b.x)*b.facing,(p.z-b.z)*b.facing
        if not p.wall and math.abs(x)<=b.w/2+0.5 and math.abs(z)<=b.d/2+0.5 then
            local yaw = math.rad(p.angle)
            local u,v = math.sin(yaw)*b.facing,math.cos(yaw)*b.facing
            return {x=x-1.3*u,z=z-1.3*v,w=6.6*math.abs(v)+3*math.abs(u),d=6.6*math.abs(u)+3*math.abs(v)}
        end
    end
end
