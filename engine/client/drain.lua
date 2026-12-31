-- An item in its place leaves the queue, and so does its order.
local function finish(queue, i, shelf)
    local item = table.remove(queue, i)
    if shelf then shelf:cancel(item) end
end

-- Put every item in its place whose mesh is there. False once the time is up.
local function collect(queue, shelf, deadline, place)
    for i = #queue, 1, -1 do
        if place(queue[i]) then finish(queue, i, shelf) end
        if clock.now() >= deadline then return false end
    end
    return true
end

-- Work off a queue from its near end within a time budget. An item whose mesh is still on its way keeps its place. In a
-- hurry, the game builds the light items at the far end itself until it meets the disk, so it is never idle.
return function(queue, shelf, cache, hurry, deadline, place)
    repeat
        local timely = collect(queue, shelf, deadline, place)
        if shelf then shelf:expect(queue, cache) end
        if not timely or not hurry or #queue == 0 then return end
        place(queue[1], true)
        finish(queue, 1, shelf)
    until #queue == 0 or clock.now() >= deadline
end
