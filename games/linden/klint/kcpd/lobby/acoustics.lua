local Site = require("games.linden.klint.kcpd.site")
local Acoustics = {}

-- Register a room with its actual door. The connecting door joins the two monitor rooms.
function Acoustics.room(b,x1,x2,z1,z2,door,monitor)
    local room = {left=Site.x+x1,right=Site.x+x2,front=Site.z+z1,back=Site.z+z2,door=door,monitor=monitor}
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

local function opened(world,room)
    return world.open[room.door.id] or room.backDoor and world.open[room.backDoor.id]
end

-- These rooms are built soundproof. Only an open door lets a voice in or out.
function Acoustics.path(world,speaker,listener,path)
    local rooms = world.objects and world.objects.kcpdRooms
    if not rooms or (speaker.state.floor or 0)~=0 then return path end
    local a,b = roomAt(rooms,speaker),roomAt(rooms,listener)
    if a==b then return path end
    if a and b and a.monitor and b.monitor and world.open[rooms.link.id] then return path end
    if a and not opened(world,a) or b and not opened(world,b) then return math.huge end
    return path
end

return Acoustics
