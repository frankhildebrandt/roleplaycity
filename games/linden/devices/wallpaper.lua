-- The backgrounds to choose from. Klint comes first, because the devices are made there.
local shore = require("games.linden.devices.scenes.shore")
local skyline = require("games.linden.devices.scenes.skyline")
local streets = require("games.linden.devices.scenes.streets")

local Wallpaper = {scenes = {
    {id = "evening", name = "Skyline", draw = skyline}, {id = "night", name = "Nachts", draw = skyline},
    {id = "mist", name = "Mist Wharf", draw = skyline}, {id = "streets", name = "Crosscut", draw = streets},
    {id = "shore", name = "Lindenholm", draw = shore},
}}

local function find(id)
    for _, scene in ipairs(Wallpaper.scenes) do if scene.id == id then return scene end end
    return Wallpaper.scenes[1]
end

function Wallpaper.draw(ui, id)
    local scene = find(id)
    scene.draw(ui, scene.id)
end

return Wallpaper
