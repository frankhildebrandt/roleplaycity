local Track = {}

local function ease(t)
    return t * t * (3 - 2 * t)
end

-- Keys repeat after a number of beats. Each one arrives on its beat "at" after moving for "span" beats and then
-- holds until the next one sets off.
function Track.new(keys, beats)
    local track = {beats = beats}
    for i, key in ipairs(keys) do
        key.start = (key.at - key.span) % beats
        track[i] = key
    end
    table.sort(track, function(a, b) return a.start < b.start end)
    for i, key in ipairs(track) do
        local following = track[i + 1]
        local room = (following and following.start or track[1].start + beats) - key.start
        assert(#track == 1 or key.span <= room + 1e-6, "The key after beat " .. key.at .. " sets off too early")
        key.previous = track[i > 1 and i - 1 or #track]
        key.following = following or track[1]
    end
    return track
end

-- The key that is moving or holding at this beat and the eased share of the way from the one before.
function Track.find(track, beat)
    beat = beat % track.beats
    local key
    for i = #track, 1, -1 do
        if track[i].start <= beat then
            key = track[i]
            break
        end
    end
    if not key then key, beat = track[#track], beat + track.beats end
    local way = (beat - key.start) / key.span
    if way >= 1 then return key, 1, 1 end
    return key, ease(way), way
end

return Track
