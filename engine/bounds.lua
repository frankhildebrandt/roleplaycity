-- What a snapshot may say about a person, in thousandths. The sender and the receiver ask the same functions, so nobody
-- gets a value the other end refuses.
local Bounds = {yaw = 3150, speed = 100000, state = 1024}
local abs, ceil, pi = math.abs, math.ceil, math.pi

-- The last whole millimetre inside of the world.
function Bounds.edge(layout)
    return ceil(layout.size * (layout.extent + 0.5) * 1000) - 1
end

-- Every comparison fails for a value that is not a number.
function Bounds.pose(x, z, yaw, speed, edge)
    return abs(x) <= edge and abs(z) <= edge and abs(yaw) <= Bounds.yaw and speed >= 0 and speed <= Bounds.speed
end

-- Return the state of a valid code. The last accepted one saves the game from checking the same parts again.
function Bounds.read(game, extra, previous)
    if #extra > Bounds.state or not extra:match("^[%w_:~%-]+$") then return false end
    if game.state then
        local state = game.state.decode(extra, previous)
        return state ~= nil, state
    end
    return extra == "-"
end

function Bounds.finite(value)
    return type(value) == "number" and value - value == 0
end

-- The same heading within half a turn to both sides. One that already is stays exactly as it is.
function Bounds.heading(yaw)
    return abs(yaw) <= pi and yaw or (yaw + pi) % (2 * pi) - pi
end

return Bounds
