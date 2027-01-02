local Sites = require("games.linden.klint.clubs.sites")
local Shell = require("games.linden.klint.clubs.shell")
local Loft = require("games.linden.klint.clubs.ruby.loft")
local Outlook = {depth=5}

-- The clubs are closed on all sides but their fronts. For an eye inside one, this gives the facade as the place to
-- look from, out to the street. The town behind the back wall never shows and need not be drawn. The lobby of Ruby
-- Rooms turns twice, so from this many metres behind its door on a reach of one metre keeps the club and drops the rest.
function Outlook.from(eye)
    for _,p in ipairs(Sites) do
        local x,z = eye.x-p.origin.x,eye.z-p.origin.z
        local ruby = p.id=="rubyrooms"
        local top = ruby and Loft.top or 3.75
        if math.abs(x)<7 and z<0 and z>-Shell.back(p) and eye.y>0 and eye.y<top then
            if ruby and z<-Outlook.depth then return {eye=eye,yaw=0,reach=1} end
            return {eye=p.origin,yaw=math.pi}
        end
    end
end

return Outlook
