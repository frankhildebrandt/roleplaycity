-- The number plates of the cars. Everybody works out the same plate from the number of a car in the fleet.
local Registration = {longest = 7}
-- Without letters that look like digits, and without those of the pairs banned on German plates.
local letters = "ABCDEFGHKLMNPRTUVWXY"
local plates, stride = (#letters)^2 * 900, 138071

local function letter(index)
    return letters:sub(index + 1, index + 1)
end

-- The stride shares no factor with the count of plates, so no two cars get the same one.
function Registration.of(id)
    local index = id * stride % plates
    local pair = math.floor(index / 900)
    return ("%s%s %d"):format(letter(math.floor(pair / #letters)), letter(pair % #letters), 100 + index % 900)
end

-- Whether somebody could have read this on a car, including the plates from before that began with LH.
function Registration.valid(text)
    return #text <= Registration.longest and text:find("^%u[%u%d %-]*%d$") ~= nil
end

return Registration
