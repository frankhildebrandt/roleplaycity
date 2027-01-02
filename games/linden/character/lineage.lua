-- Which figure of an account somebody plays. The first one is number 0. Starting over with a Discord role and every death
-- lead to the next number, so nothing that belongs to a figure can pass to another one by accident.
local Lineage = {}

-- Only a figure after a death writes its number down. For all others the used reset tells it, as it always did.
local function index(player)
    return player.line or (player.resetUsed and 1 or 0)
end

local function name(player, number)
    return player.name .. ":" .. number
end

-- The name under which everything that lasts belongs to a figure.
function Lineage.figure(player)
    return name(player, index(player))
end

-- The figure that this one has replaced by starting over. It is gone, and its cars belong to this one. Nobody replaces the
-- dead.
function Lineage.replaced(player)
    local over = player.resetUsed
    if player.line then over = player.over end
    return over and name(player, index(player) - 1) or nil
end

-- All earlier figures of the account, apart from the one that this one has replaced.
function Lineage.past(player)
    local list, replaced = {}, Lineage.replaced(player)
    for number = 0, index(player) - 1 do
        local figure = name(player, number)
        if figure ~= replaced then list[#list + 1] = figure end
    end
    return list
end

-- The same figure in a new object, as after its registration.
function Lineage.keep(fresh, player)
    fresh.resetUsed, fresh.line, fresh.over = player.resetUsed, player.line, player.over
end

-- Start over with the Discord role.
function Lineage.reset(fresh, player)
    fresh.resetUsed = true
    if player.line then fresh.line, fresh.over = player.line + 1, true end
end

-- Follow a dead figure. This neither needs nor uses up the reset.
function Lineage.follow(fresh, former)
    fresh.resetUsed, fresh.line, fresh.over = former.resetUsed, index(former) + 1, nil
end

function Lineage.encode(player)
    return player.line and player.line .. (player.over and " over" or "") or nil
end

function Lineage.decode(player, text)
    local line, over = text:match("^([1-9]%d*)(.*)$")
    if not line or #line > 6 then return false end
    player.line, player.over = tonumber(line), over == " over" or nil
    return true
end

return Lineage
