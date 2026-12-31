local Slot = {}
Slot.__index = Slot

-- A slot is the plot of one flat inside a storey. V runs from the facade to the entrance, U along the facade.
function Slot.new(plan,x1,x2,facade,entrance,flip)
    local side = entrance>facade and 1 or -1
    return setmetatable({plan=plan,x1=x1,x2=x2,facade=facade,side=side,flip=flip,
        width=x2-x1,depth=math.abs(entrance-facade)},Slot)
end

function Slot:x(u)
    return self.flip and self.x2-u or self.x1+u
end

function Slot:z(v)
    return self.facade+self.side*v
end

function Slot:space(kind,u1,u2,v1,v2,open)
    return self.plan:space(kind,self:x(u1),self:x(u2),self:z(v1),self:z(v2),self.unit,open and self.unit.id..open)
end

-- A door in a wall along the facade. It opens towards larger V for a positive swing.
function Slot:across(u,v,swing,style,width)
    return self.plan:door(self:x(u),self:z(v),false,swing*self.side,style or "room",width)
end

-- A door in a wall that runs away from the facade.
function Slot:along(u,v,swing,style,width)
    return self.plan:door(self:x(u),self:z(v),true,self.flip and -swing or swing,style or "room",width)
end

return Slot
