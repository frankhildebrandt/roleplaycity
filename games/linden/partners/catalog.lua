local Goods = require("games.linden.economy.goods")
local Catalog = {
    gestures = {"shake", "hug", "dance"},
    labels = {shake = "Händedruck", hug = "Umarmung", dance = "Paartanz"},
    reach = 1.15, wait = 12, contact = 84,
}

-- Only the visible prop belongs in a snapshot. The contents of a parcel stay between the two players.
function Catalog.prop(action)
    if action == "haze" or action == "spark" or action == "tide" then return "parcel" end
    return action
end

function Catalog.label(action)
    return Catalog.labels[action] or Goods[action] and Goods[action].name
end

-- All timing uses the simulation's 60 Hz clock, including the instant the hands change grip.
local ticks = {shake = 150, hug = 210, dance = 540}
function Catalog.duration(action)
    return ticks[action] or 168
end

return Catalog
