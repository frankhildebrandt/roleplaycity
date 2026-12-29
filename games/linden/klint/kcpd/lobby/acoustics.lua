local Site = require("games.linden.klint.kcpd.site")
local Acoustics = {}

-- Register a room with its actual door. The monitor has a feed from just one interview.
function Acoustics.room(b,x1,x2,z1,z2,door,feed)
    local room = {left=Site.x+x1,right=Site.x+x2,front=Site.z+z1,back=Site.z+z2,door=door,feed=feed}
    b.rooms = b.rooms or {}
    b.rooms[#b.rooms+1] = room
    return room
end

local function roomAt(rooms,p)
    if not Site.inside(p.x,p.z) then return end
    for _,r in ipairs(rooms) do
        if p.x>=r.left and p.x<r.right and p.z>=r.front and p.z<r.back then return r end
    end
end

function Acoustics.path(world,speaker,listener,path)
    local rooms = world.objects and world.objects.kcpdRooms
    if not rooms or (speaker.state.floor or 0)~=0 then return path end
    local a,b = roomAt(rooms,speaker),roomAt(rooms,listener)
    if a==b then return path end
    if a and b then
        if b.feed==a then return math.min(1.5,path) end
        if a.feed and b.feed and world.open[rooms.link.id] then return path end
        return math.huge
    end
    local r = a or b
    if world.open[r.door.id] or (r.backDoor and world.open[r.backDoor.id]) then return path end
    return math.huge
end

return Acoustics
