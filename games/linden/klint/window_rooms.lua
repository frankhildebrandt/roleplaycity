local M = require("games.linden.scenery.materials")
local Rooms = {}

-- The first four motifs also furnish unmarked panes in rooms.glsl.
local lounge, kitchen, easel, desk, bed = 0, 1, 2, 3, 4
local meeting, workshop, crates, library, hotel, records, stairs, bare = 5, 6, 7, 8, 9, 10, 11, 12
Rooms.stairs, Rooms.dispatch = {stairs}, {desk}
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

-- Tell whether a row ends with more equal rooms than allowed, or with a pair or trio standing there for the third time.
local function monotonous(row, alike)
    for size = 1, 3 do
        local i = #row
        local first = i-(size == 1 and alike or 2*size)
        while i > first and row[i] == row[i-size] do i = i-1 end
        if i == first then return true end
    end
    return false
end

-- Add the picked room to a row, or the next one of its plan that breaks the series.
-- Club rooms never step in for others because their light is always on. Guest rooms may form longer series.
local function extend(row, plan, pick)
    local n, alike = #row+1, plan == guestRooms and 3 or 2
    for i = pick, pick+#plan-1 do
        local style = plan[i%#plan+1]
        if i == pick or style ~= records then
            row[n] = style
            if not monotonous(row, alike) then break end
        end
    end
    return row[n]
end

-- Motifs for the rooms of walkable homes. All others show their bare walls.
local motifs = {living=lounge, kitchen=kitchen, bed=bed, study=desk, lounge=library, stair=stairs}

local function shade(key, lit, style)
    return (lit and M.lit or M.glass) + 0x283840 + math.floor(key/257)%5*0x080808 + style
end

local function scatter(key)
    return (key*key*47 + key*101)%65521
end

-- The pane in front of a real room. Equal keys give equal light, so all windows of one room belong together.
function Rooms.before(kind, key)
    local pick = scatter(key)
    return shade(pick, math.floor(pick/13)%17 < 6, motifs[kind] or bare)
end

-- Five blue-grey tints carry a room number in the blue channel. Keep the existing glass tags.
-- Offices on one storey pull their blinds to one height, which the tint tells blinds.glsl. So they share the tint of the first.
-- An optional list collects the rooms of one row from left to right and keeps them varied. The key decides the light unless the caller does.
function Rooms.tint(plan, key, row, lit)
    local pick = scatter(key)
    local style = plan[pick%#plan+1]
    if lit == nil then lit = math.floor(pick/13)%17 < (lights[plan] or 6) or style == records end
    local tone = pick
    if row then
        style = extend(row, plan, pick)
        if plan == offices then row.tone = row.tone or pick tone = row.tone end
    end
    return shade(tone, lit, style)
end

return Rooms
