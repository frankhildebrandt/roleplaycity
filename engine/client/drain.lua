-- Put every item in its place whose mesh is there. False once the time is up.
local function collect(queue, deadline, place)
    for i = #queue, 1, -1 do
        if place(queue[i]) then table.remove(queue, i) end
        if clock.now() >= deadline then return false end
    end
    return true
end

-- Work off a queue from its near end within a time budget. An item whose mesh is still on its way keeps its place. In a
-- hurry, the game builds from the far end itself until it meets the disk, so it never takes longer than without one.
return function(queue, shelf, cache, hurry, deadline, place)
    repeat
        local timely = collect(queue, deadline, place)
        if shelf then shelf:expect(queue, cache) end
        if not timely or not hurry or #queue == 0 then return end
        place(queue[1], true)
        table.remove(queue, 1)
    until #queue == 0 or clock.now() >= deadline
end
