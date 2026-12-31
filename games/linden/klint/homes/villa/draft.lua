local Kinds = require("games.linden.klint.homes.kinds")
local Units = require("games.linden.klint.homes.units")
local Draft = {}
Draft.__index = Draft
local limit = 7

-- A villa is planned once and mirrored for its other half. U runs from the garage towards the living rooms.
function Draft.new(b,plan)
    if plan.level==0 then
        b.owner = Units.open(b,0,nil,"1")
        b.owner.form,b.owner.furnished,b.owner.planned = "Villa",true,0
    end
    return setmetatable({b=b,plan=plan,unit=b.owner,side=b.form.side},Draft)
end

function Draft:space(kind,u1,u2,z1,z2,open)
    local s = self.side
    local space = self.plan:space(kind,s*u1,s*u2,z1,z2,self.unit,open and self.unit.id..open)
    if Kinds[kind].habitable then self.unit.planned = self.unit.planned+1 end
    return space
end

-- The family needs only so many bedrooms. Whatever is left becomes a place to work or to dress.
function Draft:room(kind,u1,u2,z1,z2,open)
    if self.unit.planned>=limit then kind = u2-u1>3.2 and "study" or "store" end
    return self:space(kind,u1,u2,z1,z2,open)
end

function Draft:solid(u1,u2,z1,z2)
    return self.plan:space("solid",self.side*u1,self.side*u2,z1,z2)
end

-- A door in a wall along the facade. It opens towards the garden or the front.
function Draft:across(u,z,swing,style,width)
    local d = self.plan:door(self.side*u,z,false,swing,style or "room",width)
    d.unit = self.unit
    return d
end

-- A door in a wall that runs from the front to the garden.
function Draft:along(u,z,swing,style,width)
    local d = self.plan:door(self.side*u,z,true,self.side*swing,style or "room",width)
    d.unit = self.unit
    return d
end

-- Sliding glass as high as the windows beside it.
function Draft:slide(u,z,upright)
    local d = self[upright and "along" or "across"](self,u,z,0,"terrace",1.5)
    d.height = self.b.glass
    return d
end

return Draft
