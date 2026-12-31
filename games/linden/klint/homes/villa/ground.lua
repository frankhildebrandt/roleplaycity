local kitchen,wash,guest = 4.2,2.2,4.6

-- Guest room and study. The open frame has windows only at the back, so there the guests sleep towards the garden.
local function pair(b,d,outer,inner,rear,z)
    local first,second,wall = "bed","study",z-guest
    if b.form.name=="frame" then first,second = second,first end
    d:space(first,outer,inner,wall,z)
    d:along(inner,z-1,-1)
    d:space(second,outer,inner,rear,wall)
    d:along(inner,wall-0.75,-1)
end

-- Garage or study, a bathroom and the guest rooms line up beside the hall.
local function quiet(d,b,stair)
    local outer,inner,front,rear = -b.w/2,stair.u1,b.d/2,-b.d/2
    local hall = front-stair.z
    local first = math.min(6.2,hall-1.3)
    local bath = hall>=8
    if bath then first = math.min(6.2,hall-wash-1.3) end
    local more = hall-wash-guest-1.3
    if more>5 then first = math.min(first,more) end
    local z = front-first
    d:space(b.garage and "garage" or "study",outer,inner,z,front)
    d:along(inner,front-first/2-0.6,-1)
    if bath then
        d:space("bath",outer,inner,z-wash,z)
        d:along(inner,z-wash/2,-1)
        z = z-wash
    end
    if z-guest-stair.z>1.29 then return pair(b,d,outer,inner,rear,z) end
    d:room("bed",outer,inner,rear,z)
    d:along(inner,z-0.75,-1)
end

-- The hall opens into one long living room with the kitchen towards the garden.
return function(b,d,stair)
    local front,rear,outer = b.d/2,-b.d/2,b.w/2
    d:space("hall",stair.u1,stair.u2,stair.z,front,"day")
    d:space("stair",stair.u1,stair.u2,rear,stair.z,"day")
    d:space("living",stair.u2,outer,rear+kitchen,front,"day")
    d:space("kitchen",stair.u2,outer,rear,rear+kitchen,"day")
    local entry = d:across((stair.u1+stair.u2)/2,front,-1,"house",1.1)
    entry.street,entry.height = true,2.5
    if b.level then d:slide(outer-1.4,rear).street = true end
    quiet(d,b,stair)
end
