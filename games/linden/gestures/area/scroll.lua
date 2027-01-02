local UI = require("games.linden.ui.panel")
-- The part of a list that fits into a column. "first" counts the rows that have moved out at the top.
local Scroll = {}
local max, min = math.max, math.min

function Scroll.clamp(first, count, rows)
    return max(0, min(first, count - rows))
end

-- Move just far enough to show an entry.
function Scroll.reveal(first, index, count, rows)
    return Scroll.clamp(max(index - rows, min(first, index - 1)), count, rows)
end

-- The track next to a column and the handle on it, or nothing if everything fits.
function Scroll.bar(column, first, count, rows, width)
    if count <= rows then return end
    local height = column.h * rows / count
    local track = UI.rect(column.x + column.w - width, column.y, width, column.h)
    track.thumb = UI.rect(track.x, track.y + (track.h - height) * first / (count - rows), width, height)
    return track
end

-- The place in the list that a click on the track asks for.
function Scroll.at(track, y, count, rows)
    local way = track.h - track.thumb.h
    return Scroll.clamp(math.floor((y - track.y - track.thumb.h / 2) / way * (count - rows) + 0.5), count, rows)
end

return Scroll
