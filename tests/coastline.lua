package.path = "./?.lua;./?/init.lua;" .. package.path
local Kit = require("games.linden.scenery.buildings.kit")
local Coastline = require("games.linden.scenery.buildings.coastline")
local Probe = require("tests.coastline_probe")
local Stage = require("tests.coastline_scene")
local abs = math.abs

-- Test labels on a separate world origin, as the tile renderer does.
local function checkSigns(b, g)
    local count, marks = 0, 0
    local title = b.name
    if title == "" then title = nil end
    local font = {}
    function font:width(text, size, spacing)
        return #text*size*0.81 + (#text-1)*spacing
    end
    function font:sign(text, x, y, z, size, yaw, _, tracking)
        assert(text == title and #title > 0 and size > 0)
        x, z = x-3216, z+2112
        local dx, dz = math.sin(yaw), math.cos(yaw)
        local width = self:width(text, size, size*tracking)
        local boards = 0
        for _, box in ipairs(g.boxes) do
            local gap = (x-box.x)*dx+(z-box.z)*dz-abs(dx)*box.dx-abs(dz)*box.dz
            local edge = abs((x-box.x)*dz-(z-box.z)*dx)+width/2
            if gap > 0.02 and gap < 0.052 and edge < abs(dz)*box.dx+abs(dx)*box.dz
               and abs(y-box.y)+size/2 < box.dy then boards = boards+1 end
        end
        assert(boards == 1, "Lettering must fit one outward board")
        count = count+1
    end
    local brand = require("games.linden.brands.stores")[title]
    local badge = {}
    function badge:sign(id, x, y, z, width, height, yaw)
        assert(id == brand.tile and height == width)
        local dx, dz = math.sin(yaw), math.cos(yaw)
        for _, box in ipairs(g.boxes) do
            local u, v = x-3216-box.x, z+2112-box.z
            local gap = u*dx+v*dz-abs(dx)*box.dx-abs(dz)*box.dz
            if gap > 0.01 and gap < 0.02 and abs(y-box.y)+height/2 < box.dy
                and abs(u*dz-v*dx)+width/2 < abs(dz)*box.dx+abs(dx)*box.dz then
                marks = marks+1
                return
            end
        end
        error("Unsupported enamel sign")
    end
    Coastline.label({serif=font,bold=font,sheets={emblems=badge}}, b, b.x+3216, b.z-2112)
    assert(count == (b.kind == "frontage" and title and 1 or 0))
    assert(marks == (b.kind == "frontage" and brand and 2 or 0))
end

local function sample(b, detail, inspect, shared)
    local g = Probe.new(b, detail, inspect)
    if shared then g.planes = shared end
    local draw = b.kind == "frontage" and Coastline.shop or Coastline.home
    draw(Kit.new(g, b, detail), b)
    assert(abs(g.low+1.5) < 1e-6 and g.high >= b.h-0.21, "Incomplete footprint or roof")
    local right = (b.yaw == 90 and -3 or 1)*b.facing
    for _, axis in ipairs({1, -1, 3, -3}) do
        local joined = axis == right and b.joinRight or axis == -right and b.joinLeft
        if joined then
            assert(g.party[axis] and not g.wall[axis], "Party wall must reach the shared boundary")
            assert(not g.glass[axis], "Glazing buried in the party wall")
        else
            assert(not g.party[axis], "Unexpected party wall")
            local width = abs(axis) == 1 and b.d or b.w
            local inset = (abs(axis) == 1) == (b.yaw == 90) and 0.62 or 0.96
            local expected = (width-inset)*(g.eave+1.5)
            assert(abs(g.wall[axis]-expected) < 1e-5, "Gap or overlap in facade")
            if detail <= 2 then assert(g.glass[axis], "Blind wall") end
        end
    end
    if detail < 2 then
        checkSigns(b, g)
        if b.kind == "frontage" then
            local branded = require("games.linden.brands.stores")[b.name] ~= nil
            assert((g.overhang > 1.2) == branded, "A projecting sign needs a shop mark")
        end
    end
    return g.count
end

local tested = 0
local peak = {[0] = 0, 0, 0, 0}
local limit = {[0] = 4400, 1000, 450, 80}
local function check(kind, seed, w, d, h, left, right)
    local b = {kind=kind, x=-21.375, y=12.25, z=17.875, seed=seed, h=h, name="Bücher & Seemannsgarn"}
    if seed%3 == 2 then b.name = "Wellenbrecher" end
    if seed == 6 then b.name = nil end
    if seed == 7 then b.name = "" end
    b.joinLeft, b.joinRight = left, right
    local counts = {}
    for rotation = 0, 3 do
        b.facing = rotation < 2 and 1 or -1
        b.yaw = rotation%2 == 1 and 90 or nil
        b.w, b.d = w, d
        if b.yaw then b.w, b.d = d, w end
        for detail = 0, 3 do
            local ok, n = pcall(sample, b, detail, rotation == 0)
            assert(ok, ("%s seed %d @ %gx%gx%g, turn %d LOD %d | %s"):format(kind,seed,w,d,h,rotation,detail,n))
            assert(not counts[detail] or counts[detail] == n, "Rotation changed triangle count")
            assert(detail == 0 or n < counts[detail-1], "More distant meshes must be cheaper")
            assert(n <= limit[detail], "Triangle budget exceeded in sample matrix")
            peak[detail] = math.max(peak[detail], n)
            counts[detail] = n
            tested = tested+1
        end
    end
end

for seed = 0, 7 do
    check("frontage", seed, 7, 8, 9)
    check("frontage", seed, 9.5, 11, 12.6)
    check("frontage", seed, 14, 16, 16)
    check("captain", seed, 10, 8, 7.2)
    check("captain", seed, 13, 11, 8.5)
    check("captain", seed, 18, 13, 10)
    check("frontage", seed, 9.5, 11, 12.6, true, true)
    check("frontage", seed, 8.5, 12, 10.1, seed < 4, seed >= 4)
    check("captain", seed, 13, 11, 8.5, seed < 4, seed >= 4)
end
for seed = 0, 3 do
    check("frontage", seed, 7, 16, 16)
    check("frontage", seed, 14, 8, 9)
    check("captain", seed, 10, 13, 10)
    check("captain", seed, 18, 8, 7.2)
    check("captain", seed, 12, 9.5, 8.6, true, true)
end

-- Adjacent tiles may switch LOD independently. Look for intersections across their shared end walls.
for _, buildings in ipairs({Stage.shops, Stage.lane}) do
    for pass = 0, 3 do
        local shared = {}
        for i, b in ipairs(buildings) do
            sample(b, (i+pass)%4, false, shared)
            tested = tested+1
        end
    end
end
print("Peak triangles", peak[0], peak[1], peak[2], peak[3])
print("PASS coastline", tested, "meshes")
