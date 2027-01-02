-- Who waits for a parcel. All of them are on Klint, behind an open counter at street level and far enough from the board
-- that the way is the work. "base" is the station whose people work there and "front" the door to it,
-- which they may lock. A long desk takes parcels at several "spots".
local Clinic = require("games.linden.klint.hospital.site")
local Places = require("games.linden.economy.places")
local Police = require("games.linden.klint.kcpd.site")
local sites = require("games.linden.klint.motors.sites")
local workshop = sites[6]
local Goals = {}

local function add(id, x, z, name, base, front)
    local goal = {id = id, x = x, z = z, name = name, base = base, front = front}
    goal.spots = {goal}
    Goals[#Goals + 1], Goals[id] = goal, goal
end

add("kcpd", Police.x + 9, Police.z + 6.4, "KCPD", 1, {x = Police.x, z = Police.z + 1.75})
add("klinthospital", Places.klinthospital.x, Places.klinthospital.z, Places.klinthospital.name, 2,
    {x = Clinic.x + 34, z = Clinic.z + 45})
local x, z = sites.point(workshop, -6.85, workshop.front - 4.1)
add("tiefgang", x, z, workshop.name, 3, {x = workshop.x, z = workshop.z + workshop.front + 0.295})
for _, side in ipairs({-2.6, 2.6}) do
    table.insert(Goals.kcpd.spots, {id = "kcpd", x = Goals.kcpd.x + side, z = Goals.kcpd.z})
end
for _, id in ipairs({"klintmorrow", "threetides", "rubyrooms", "aftercut", "velvetfinch", "klintvane", "klintsaltlight"}) do
    add(id, Places[id].x, Places[id].z, Places[id].name)
end

-- Whether nobody gets in to this recipient, because the front door is locked.
function Goals.closed(world, goal)
    if not goal.front then return false end
    for _, door in ipairs(world.objects.klintDoors or {}) do
        if (door.floor or 0) == 0 and math.abs(door.x - goal.front.x) < 0.5 and math.abs(door.z - goal.front.z) < 0.5 then
            return door.lockId ~= nil and world.open[door.lockId] == true
        end
    end
    return false
end

-- Which of some recipients somebody stands in front of, on foot and in sight.
function Goals.at(world, player, goals)
    if #goals == 0 then return end
    local spots = {}
    for _, goal in ipairs(goals) do
        for _, spot in ipairs(goal.spots) do spots[#spots + 1] = spot end
    end
    return Goals[Places.at(world, player, spots)]
end

return Goals
