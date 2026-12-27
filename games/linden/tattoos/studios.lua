-- Thresholds, facing and usable floor in metres. The WC occupies the outer rear corner.
local Studios = {
    {id = "stich", name = "Stich & Sturm", description = "Tattoostudio am Fischerweg · Westhafen",
     x = -3524, z = -711, yaw = 0, distance = 5.5, side = 1, halfWidth = 5.4},
    {id = "mohn", name = "Mohn & Tinte", description = "Tattoostudio am Kaiweg · Südhafen",
     x = 525, z = 3484, yaw = 180, distance = 7, side = -1, halfWidth = 5.1},
}

-- Both WCs occupy the east rear corner. Compare directly with the world-space wall faces
-- so a point on the edge stays outside even several kilometres from the map origin.
function Studios.at(player)
    if (player.state and player.state.floor or player.floor or 0) ~= 0 then return end
    for id, studio in ipairs(Studios) do
        local z, front = player.z * studio.side, studio.z * studio.side
        if player.x > studio.x - studio.halfWidth and player.x < studio.x + studio.halfWidth
            and z < front - .3 and z > front - 10.1
            and (z > front - 6.94 or player.x < studio.x + (studio.halfWidth - 3.8)) then
            return id
        end
    end
end

-- A fresh pose in the centre aisle, looking towards the working area.
function Studios.center(id)
    local studio = Studios[id]
    if not studio then return end
    return {x = studio.x, z = studio.z - studio.side * 4.8, yaw = math.rad(studio.yaw), floor = 0}
end

return Studios
