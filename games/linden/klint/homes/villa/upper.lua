local passage,suite = 1.4,2.6

local function covered(form,level,x)
    for _,s in ipairs(form.screens) do
        if s.level==level and math.abs(x-s.x)<s.w/2+0.8 then return true end
    end
end

-- Look for the middle of the free glass in front of a room. The timber screens stay in front of closed panes.
local function exit(d,b,room,storey)
    local deck = storey.deck
    local low,high = math.max(room.u1+1,deck.u1+0.9),math.min(room.u2-1,deck.u2-0.9)
    if deck.beside or low>high then return end
    for i=0,20 do
        local u = (low+high)/2+(i%2==0 and 1 or -1)*math.ceil(i/2)*0.05*(high-low)
        if not covered(b.form,storey.level,d.side*u) then return d:slide(u,storey.front) end
    end
end

-- A bedroom at the front. Deep houses add a bathroom of its own behind it.
local function chamber(d,b,storey,u1,u2,z,entrance)
    local deep = storey.front-z>(storey.tower and 9 or 8)
    local low = deep and z+suite or z
    d:room("bed",u1,u2,low,storey.front)
    if deep then
        d:space("bath",u1,u2,z,low)
        d:across((u1+u2)/2,low,-1)
        d:along(entrance,low+0.8,entrance==u1 and 1 or -1)
    else d:across(entrance==u1 and u1+0.75 or u2-0.75,low,1) end
    exit(d,b,{u1=u1,u2=u2},storey)
end

-- One, two or three rooms look out over the sun deck. The middle one is open to the gallery.
local function front(d,b,storey,z)
    local u1,u2 = storey.u1,storey.u2
    local w = u2-u1
    if w<7 then
        local low = z
        if storey.front-z>8 then
            low = storey.front-5.5
            d:space("living",u1,u2,z,low,"up")
        end
        d:room("bed",u1,u2,low,storey.front)
        d:across((u1+u2)/2,low,1)
        exit(d,b,{u1=u1,u2=u2},storey)
        return
    end
    local left = u1+w*(w<11 and 0.5 or 0.34)
    local right = w<11 and u2 or u2-w*0.34
    chamber(d,b,storey,u1,left,z,left)
    d:space("living",left,right,z,storey.front,"up")
    exit(d,b,{u1=left,u2=right},storey)
    if right<u2 then chamber(d,b,storey,right,u2,z,right) end
end

-- Beside the stair a bathroom comes first, then bedrooms, then whatever still fits.
local function back(d,storey,stair)
    local parts = {}
    for _,p in ipairs({{storey.u1,stair.u1,stair.u1},{stair.u2,storey.u2,stair.u2}}) do
        if p[2]-p[1]>0.2 then parts[#parts+1] = {u1=p[1],u2=p[2],w=p[2]-p[1],inner=p[3]} end
    end
    local wet
    for _,p in ipairs(storey.tower and {} or parts) do
        if p.w>=2 and (not wet or p.w<wet.w) then wet = p end
    end
    for _,p in ipairs(parts) do
        local u1,u2 = p.u1,p.u2
        if p==wet then
            local cut = p.w>4.9 and 2.4 or p.w
            local far = p.inner==u1 and u1+cut or u2-cut
            d:space("bath",p.inner,far,storey.rear,stair.z)
            d:across((p.inner+far)/2,stair.z,-1)
            if p.inner==u1 then u1=far else u2=far end
        end
        if u2-u1>0.2 then
            if u2-u1>2.5 then d:room("bed",u1,u2,storey.rear,stair.z)
            else d:space("store",u1,u2,storey.rear,stair.z) end
            d:across((u1+u2)/2,stair.z,-1)
        end
    end
end

-- The stone tower holds two bathrooms, one for the gallery and one for the bedroom next to it.
local function tower(d,storey,stair)
    local t,z = storey.tower,stair.z+passage+0.2
    d:space("bath",t.u1,t.u2,storey.rear,z)
    d:along(t.u1,stair.z+passage/2,1)
    d:space("bath",t.u1,t.u2,z,t.front)
    d:along(t.u1,z+1.4,1)
end

-- Shallow houses have a landing with the big bedroom on one side and the bathroom on the other.
local function compact(d,b,storey,stair)
    d:space("hall",stair.u1,stair.u2,stair.z,storey.front,"up")
    d:room("bed",storey.u1,stair.u1,storey.rear,storey.front)
    d:along(stair.u1,stair.z+1.2,-1)
    d:space("bath",stair.u2,storey.u2,stair.z,storey.front)
    d:along(stair.u2,stair.z+1.2,-1)
    d:space("store",stair.u2,storey.u2,storey.rear,stair.z)
    d:across((stair.u2+storey.u2)/2,stair.z,-1)
    exit(d,b,{u1=storey.u1,u2=stair.u1},storey)
end

local function decks(d,b,storey)
    local k = storey.deck
    if k.beside then
        d:space("balcony",k.u1,storey.u1,k.beside,k.front,"deck")
        d:solid(storey.block.u1,storey.block.u2,storey.block.z1,storey.block.z2)
        local low = math.max(k.beside,storey.front-5.5)
        d:slide(storey.u1,(low+storey.front)/2,true)
        return
    end
    d:space("balcony",k.u1,k.u2,storey.front,k.front,"deck")
    if storey.tower then d:space("balcony",storey.tower.u1,b.form.decks[1].x2,storey.tower.front,k.front,"deck") end
end

return function(b,d,stair,storey)
    d:space("stair",stair.u1,stair.u2,storey.rear,stair.z,"up")
    if storey.front-stair.z-passage<3 then compact(d,b,storey,stair)
    else
        d:space("hall",storey.u1,storey.u2,stair.z,stair.z+passage,"up")
        front(d,b,storey,stair.z+passage)
        back(d,storey,stair)
        if storey.tower then tower(d,storey,stair) end
    end
    decks(d,b,storey)
end
