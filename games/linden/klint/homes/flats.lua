local Flats = {}
local wet = 3.15

local function clamp(value,low,high) return math.max(low,math.min(high,value)) end

-- The inner strip needs room for an entrance beside a bathroom. In narrow flats the kitchen gives some of it.
local function inner(l,w) return math.min(l,w-wet) end

-- Bathroom, entrance and storage share the inner strip, away from the daylight.
-- Where the strip begins before the hall, the bathroom comes first and the entrance keeps its full opening.
local function service(s,hall,right,low,open,baths,seed)
    local left = inner(hall,right)
    local width,at = right-left,left
    local entry = clamp(width*0.42,1.24,1.7)
    local bath = clamp(width-entry,1.55,2.45)
    local rest = width-entry-bath
    local second = baths>1 and rest>1.6
    local function place(kind,size)
        if kind=="hall" then
            s:space("hall",at,at+size,low,s.depth,open)
            s.entry = at+size/2
        else
            s:space(kind,at,at+size,low,s.depth)
            s:across(at+size/2,low,1)
        end
        at = at+size
    end
    if rest<1.2 then bath,rest = width-entry,0 end
    if (seed%2==0 or rest==0) and hall-left<0.15 then
        place("hall",entry)
        place("bath",bath)
    else
        place("bath",bath)
        place("hall",entry)
    end
    if rest>0 then place(second and "bath" or "store",rest) end
end

-- A deep studio is one open room: living by the window, then bed and kitchen side by side, then bathroom and entrance.
local function deep(s)
    local w,low = s.width,s.depth-2.9
    local edge,middle = w-1.9,low-2.9
    s:space("living",0,w,0,middle,"day")
    s:space("bed",0,edge,middle,low,"day")
    s:space("kitchen",edge,w,middle,low,"day")
    s:space("bath",0,edge,low,s.depth)
    s:space("hall",edge,w,low,s.depth,"day")
    s:along(edge,low+1.1,-1)
    s.entry = (edge+w)/2
end

-- A single room keeps its kitchen in a niche and its bathroom beside the entrance.
function Flats.studio(s)
    if s.depth>10 then return deep(s) end
    local inner = clamp(s.depth*0.3,2.15,2.7)
    local v,w = s.depth-inner,s.width
    local bath,wide = math.max(1.7,math.min(w*0.62,2.6,w-1.3)),w>=5.5
    if wide then
        s:space("living",0,w,0,v,"day")
        s:space("kitchen",0,w-bath-1.45,v,s.depth,"day")
    else
        s:space("living",0,w,0,v-1.95,"day")
        s:space("kitchen",0,w,v-1.95,v,"day")
    end
    local left = wide and w-bath-1.45 or 0
    s:space("hall",left,w-bath,v,s.depth,"day")
    s:space("bath",w-bath,w,v,s.depth)
    s:along(w-bath,v+inner*0.38,1)
    s.entry = (left+w-bath)/2
end

-- Rooms along the facade open onto one inner hall. The living room reaches past it to the kitchen.
-- With an alcove the first bed stands in an open sleeping area beside the living room.
function Flats.rooms(s,living,beds,seed,alcove)
    local v = clamp(s.depth*0.54,3.75,5.7)
    local w,l = s.width,living*s.gap
    local low = v+s.strip
    local closed,pantry = seed%3==0,l>5.2 and seed%4==1 and 1.9 or 0
    s:space("living",0,l,0,low,"day")
    local edge = inner(l,w)
    s:space("kitchen",pantry,edge,low,s.depth,not closed and "day" or nil)
    if pantry>0 then
        s:space("store",0,pantry,low,s.depth)
        s:across(pantry/2,low,1)
    end
    if closed then s:across(pantry+math.min((edge-pantry)/2,1.6),low,1) end
    s:space("hall",l,w,v,low,"hall")
    s:along(l,v+s.strip/2,-1)
    local bays,at = math.floor((w-l)/s.gap+0.5),l
    for i=1,beds do
        local size = math.min(math.floor(bays/(beds-i+1)+0.5)*s.gap,w-at)
        bays = bays-math.floor(size/s.gap+0.5)
        local open = alcove and i==1
        s:space("bed",at,at+size,0,v,open and "day" or nil)
        if not open then s:across(at+math.min(size/2,1.4),v,-1) end
        at = at+size
    end
    service(s,l,w,low,"hall",beds>2 and 2 or 1,seed)
end

-- The lower half of a maisonette: living on this storey, a private stair in the last bay.
function Flats.lower(s,living,seed)
    local v = clamp(s.depth*0.54,4.45,5.7)
    local w,l = s.width,living*s.gap
    local low = v+s.strip
    s:space("living",0,l,0,low,"day")
    local edge = inner(l,w)
    s:space("kitchen",0,edge,low,s.depth,"day")
    s:space("hall",l,w,v,low,"hall")
    s:along(l,v+s.strip/2,-1)
    s:space("stair",l,w,0,v,"hall")
    s.stair = {u=(l+w)/2,v=v,half=(w-l)/2-0.13}
    service(s,l,w,low,"hall",1,seed)
end

-- The upper half has no door to the corridor. Everyone arrives by the private stair.
function Flats.upper(s,living,beds,seed)
    local v = clamp(s.depth*0.54,4.45,5.7)
    local w,l = s.width,living*s.gap
    local low = v+s.strip
    local at,bays = 0,living
    for i=1,beds do
        local n = math.floor(bays/(beds-i+1)+0.5)
        s:space("bed",at,at+n*s.gap,0,v)
        s:across(at+math.min(n*s.gap/2,1.4),v,-1)
        at,bays = at+n*s.gap,bays-n
    end
    s:space("stair",l,w,0,v,"hall")
    s:space("hall",0,w,v,low,"hall")
    local bath = l<3.2 and l or math.min(3.1,l*0.55)
    s:space("bath",0,bath,low,s.depth)
    s:across(bath/2,low,1)
    if bath<l then
        s:space("store",bath,l,low,s.depth)
        s:across((bath+l)/2,low,1)
    end
    s:space(w-l>1.6 and "bath" or "store",l,w,low,s.depth)
    s:across((l+w)/2,low,1)
end

return Flats
