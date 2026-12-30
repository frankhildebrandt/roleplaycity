-- A season runs from its first to its last day, inclusive. "11-15" returns every year, "2027-06-01" only comes once.
local Season = {}

function Season.valid(season)
    if season == nil then return true end
    local from, to = season.from, season.to
    local yearly = from:match("^%d%d%-%d%d$") and to:match("^%d%d%-%d%d$")
    local once = from:match("^%d%d%d%d%-%d%d%-%d%d$") and to:match("^%d%d%d%d%-%d%d%-%d%d$") and from <= to
    return yearly ~= nil or once == true
end

-- A yearly season may cross New Year's Eve.
function Season.open(season, now)
    if not season then return true end
    local today = os.date(#season.from == 5 and "!%m-%d" or "!%Y-%m-%d", now)
    if season.from <= season.to then return today >= season.from and today <= season.to end
    return today >= season.from or today <= season.to
end

return Season
