-- Tells which houses of Gilt Terrace bring their own ground floor and walls.
local Design = {}

-- The side and rear walls also show this ground floor beside a shop. Clubs and venues bring their own.
function Design.clad(b)
    return b.style=="luxury" and not b.club
end

function Design.whole(b)
    return Design.clad(b) and not (b.store or b.shop)
end

-- Real rooms lie behind the windows of a home, so those stay where they are.
function Design.dresses(b)
    return b.style=="luxury" and not b.pictures and not b.cuts
end

return Design
