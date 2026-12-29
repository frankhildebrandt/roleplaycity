-- The admission name is internal. A one-time character reset starts a new generation.
return function(player)
    return player.name .. (player.resetUsed and "-1" or "-0")
end
