local Catalog = require("games.linden.jobs.catalog")

-- Put a player on duty with one of the ranks a new server starts with: 1 to 5 police, 6 to 10 clinic, 11 to 15
-- workshop. Without a rank the shift ends.
return function(player, id, jobs)
    local rank = id and (jobs or Catalog.new()).ranks[id]
    player.rank, player.state.duty = rank, rank and rank:dress()
    return rank
end
