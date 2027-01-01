-- Usage: check3d waist_layers [VIEW] [BODY] [TOP] [BRIEFS]. Briefs under tops, skirts and corsets, pictures go to
-- build/waist-*.png. VIEW is melde for the reported outfits, stoff for closed and open cloth, haltung for the poses.
-- check3d waist_layers check compares every combination with the same briefs without a top.
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")

assert(os.ensureDirectory("build"))
window.open(1800, 1200, "Bund", true)
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local hip = {0.984, 0.892}
if arg[3] == "check" then return require("tests.waist_layers_pixels")(renderer, hip) end
local view, body, cut, slip = arg[3] or "melde", tonumber(arg[4] or 2), tonumber(arg[5] or 8), tonumber(arg[6] or 117)

local function wear(values)
    return function(look)
        for key, value in pairs(values) do look[key] = value end
    end
end

local top, net = wear({top = cut, topColor = 23}), wear({topCloth = 15})
local lace, belt = wear({briefsCloth = 17}), wear({belt = 18})
local corset = wear({harness = 12, harnessColor = 118, harnessFinish = 3})
local skirt = wear({skirt = 2, skirtColor = 118, skirtCloth = 23})
local trousers, shorts = wear({bottom = 60, bottomColor = 31}), wear({shorts = 2, shortsColor = 31})

-- A scene holds the turn of the figure, its pose and then its clothes.
local function sheet(columns, rows, scene)
    Studio.sheet(renderer, ("waist-%s-%d-%d-%d"):format(view, body, cut, slip), columns, rows, function(p, i)
        local look = Look.neutral()
        wear({body = body, hair = 1, outfit = 8, trousers = 8, lower = 5, socks = 4, shoes = 4,
              bra = 23, braColor = 118, briefs = slip, briefsColor = 23})(look)
        local yaw, pose, clothes = scene(i)
        for _, garment in ipairs(clothes) do garment(look) end
        p.id, p.yaw, p.state.look, p.state.sitting = 1, yaw, Look.encode(look), pose == "sit"
        if pose == "walk" then p.speed, p.lead = 1.55, 34 end
        local scale = Stature.scale(body, look.height)
        local drop = p.state.sitting and Stature.seatDrop(body, scale) or 0
        return 1.15 * rows * scale, (hip[body] + 0.06 - drop) * scale, 2
    end)
end

local front, back = 0.45, math.pi - 0.4
local views = {}

function views.melde()
    local scenes = {
        {front, "stand", {top, net, lace, corset}}, {math.pi - 0.2, "stand", {top, net, lace, corset}},
        {math.pi - 0.75, "stand", {top, net, lace, corset, skirt, belt}},
        {math.pi, "stand", {top, net, lace, skirt}}, {front, "stand", {top, net, lace}}, {front, "stand", {lace}},
    }
    sheet(3, 2, function(i) return unpack(scenes[i]) end)
end

function views.stoff()
    local columns = {{}, {lace}, {top}, {top, lace}, {top, net}, {top, net, lace}}
    sheet(6, 4, function(i)
        local row = math.ceil(i / 6)
        local clothes = {unpack(columns[(i - 1) % 6 + 1])}
        if row > 2 then clothes[#clothes + 1] = skirt end
        return row % 2 == 1 and front or back, "stand", clothes
    end)
end

function views.haltung()
    local columns = {{}, {corset}, {skirt}, {skirt, corset, belt}, {trousers}, {shorts, corset}}
    local rows = {{front, "walk"}, {math.pi / 2, "stand"}, {back, "walk"}, {math.pi - 0.9, "sit"}}
    sheet(6, 4, function(i)
        local yaw, pose = unpack(rows[math.ceil(i / 6)])
        return yaw, pose, {top, net, lace, unpack(columns[(i - 1) % 6 + 1])}
    end)
end

assert(views[view], "Unknown view")()
