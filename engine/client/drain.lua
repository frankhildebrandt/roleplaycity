-- Work off a queue from its end within a time budget. An item whose mesh is still on its way keeps its place.
return function(queue, shelf, cache, patient, deadline, place)
    local i = #queue
    local stop = shelf and not patient and math.max(0, i - shelf.ahead) or 0
    while i > stop do
        if shelf then shelf:expect(queue, i, cache) end
        if place(queue[i]) then table.remove(queue, i) end
        i = i - 1
        if clock.now() >= deadline then return end
    end
end
