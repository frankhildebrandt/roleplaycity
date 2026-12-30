local M = require("games.linden.scenery.materials")
local Rooms = {}

-- The first four motifs also furnish unmarked panes in rooms.glsl.
local lounge, kitchen, easel, desk, bed = 0, 1, 2, 3, 4
local meeting, workshop, crates, library, hotel, records = 5, 6, 7, 8, 9, 10
Rooms.stairs, Rooms.dispatch = {11}, {desk}
local flats = {lounge,kitchen,bed,library,lounge,bed,kitchen,desk}
local villas = {lounge,library,kitchen,lounge,bed,desk,bed}
local offices = {desk,meeting,desk,library,desk,meeting,desk}
local guestRooms = {hotel,hotel,desk,hotel,hotel,lounge,hotel}
local lobby = {lounge,library,desk,lounge}
local studios = {easel,desk,easel,workshop,library,easel}
local works = {workshop,crates,workshop,desk,workshop,crates}
local stores = {crates,crates,workshop,crates,desk}
local lights = {[offices]=3, [works]=2, [stores]=2, [guestRooms]=8, [Rooms.stairs]=10}
local districts = {
    tenement=flats, estate=flats, luxury=villas, residential=villas,
    finance=offices, loft=studios, mill=works, quay=stores,
}
local uses = {
    hotel=guestRooms, bank=offices, offices=offices, residences=villas,
    villa=villas, terrace=flats, walkup=flats, warehouse=stores, foundry=works, workshop=works, loft=studios,
    ["marine workshop"]=works, ["sail loft"]={workshop,desk,workshop,crates},
    ["textile studio"]={workshop,easel,workshop,desk}, ["sculpture studio"]={workshop,easel,workshop,library},
    ["photo studio"]={desk,library,easel,desk}, publisher={library,desk,library,meeting,desk},
    nightclub={records,records,desk,records,lounge},
}

-- Ground-floor hotel bays belong to the lobby, even beneath a tower of identical suites.
function Rooms.plan(b, ground)
    local profile = b.frontage or b.design
    local plan = profile and uses[profile.kind] or districts[b.style]
    if ground and plan == guestRooms then return lobby end
    return plan
end

-- Five blue-grey tints carry a room number in the blue channel. Keep the existing glass tags.
function Rooms.tint(plan, key)
    local pick = (key*key*47 + key*101)%65521
    local style = plan[pick%#plan+1]
    local lit = math.floor(pick/13)%17 < (lights[plan] or 6) or style == records
    return (lit and M.lit or M.glass) + 0x283840 + math.floor(pick/257)%5*0x080808 + style
end

return Rooms
