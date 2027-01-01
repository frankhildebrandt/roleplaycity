-- Local +Z points out past the ladder. A half-turn keeps the stairs on the harbour approach.
local Plan = {
    level = 3, approach = 0.72, tread = 0.30, landing = 1.80,
    pitch = 0.28, ladder = 0.18, grip = 0.44, anchor = 0.69,
}
Plan.sites = {
    {name = "Südhafen · Werftlauf", sign = "WERFTLAUF", x = 405.8, z = 3501.5, facing = -1,
        half = 1.16, bay = 5, steps = 12, rungs = 14},
    {name = "Westhafen · Reusenblick", sign = "REUSENBLICK", x = -3596.4, z = -655.5, facing = 1,
        half = 1.65, bay = 4.2, steps = 10, rungs = 12, timber = true},
}

for id, site in ipairs(Plan.sites) do
    site.id, site.yaw = id, site.facing == 1 and 0 or math.pi
    site.height, site.run = site.rungs * Plan.pitch, site.steps * Plan.tread
    site.deck = 4 * site.bay
    site.length = site.deck + 2 * site.run + Plan.landing
    site.board = {x = -site.half - 1.10, y = 1.52, z = -site.length + 0.25}
end

function Plan.point(site, u, v)
    return site.x + site.facing * u, site.z + site.facing * v
end

function Plan.pier(site, i)
    return -0.25 - (site.deck - 0.5)*i/4
end

-- Include the approaches and clearance for foot placement at the ends of the deck.
function Plan.locate(x, z)
    for _, site in ipairs(Plan.sites) do
        if math.abs(x - site.x) < site.half + 0.8 then
            local v = (z - site.z) * site.facing
            if v > -site.length - 2 and v < 1.9 then return site, (x - site.x) * site.facing, v end
        end
    end
end

-- The continuous walking surface intersects each tread at its centre.
function Plan.rise(site, v)
    local distance = v + site.length
    local first = math.max(0, math.min(site.run, distance))
    local second = math.max(0, math.min(site.run, distance - site.run - Plan.landing))
    return (first + second) * site.height / (2 * site.run)
end

-- The height of the drawn tread below a point, for things that lie on the stairs.
function Plan.step(site, v)
    local distance = v + site.length
    local start = distance > site.run + Plan.landing/2 and site.run + Plan.landing or 0
    local way = distance - start
    if way > 0 and way < site.run then v = v - way + (math.floor(way/Plan.tread) + 0.5)*Plan.tread end
    return Plan.rise(site, v)
end

function Plan.supports(site, u, v)
    return math.abs(u) < site.half and v >= -site.length - Plan.approach and v <= 0
end

-- Change layers on the flat apron so an interpolated player can still finish the last tread.
function Plan.advance(player, site, u, v)
    if not Plan.supports(site, u, v) then
        player.state.floor = 0
    elseif v + site.length < 0.4 then
        player.state.floor = Plan.level
    end
end

return Plan
