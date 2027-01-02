-- Visit the routes, search every cell in sight and collect what is worth a look.
local Judge = require("tests.overlaps.judge")
local Source = require("tests.overlaps.source")
local Walk = require("tests.overlaps.walk")
local Layout = require("games.linden.layout")
local Report = require("tests.overlaps.report")
local size = Layout.size

-- The cells around a view that may hold something within sight.
local function gather(grid, views, sight)
    local cells = {}
    for _, view in ipairs(views) do
        for i = grid:index(view.x-sight), grid:index(view.x+sight) do
            for j = grid:index(view.z-sight), grid:index(view.z+sight) do
                local id = grid:id(i, j)
                if id then
                    cells[id] = cells[id] or {id = id, i = i, j = j, views = {}}
                    table.insert(cells[id].views, view)
                end
            end
        end
    end
    local list = {}
    for _, cell in pairs(cells) do list[#list+1] = cell end
    table.sort(list, function(a, b) return a.i < b.i or a.i == b.i and a.j < b.j end)
    return list
end

local Tour = {}
Tour.__index = Tour
function Tour.new(world) return setmetatable({world = world, tiles = {}}, Tour) end

-- The walk goes from west to east, so older columns are not needed again.
function Tour:tile(i, j)
    local id = self.world.grid:id(i, j)
    if not id then return end
    if not self.tiles[id] then
        for old, tile in pairs(self.tiles) do if math.abs(tile.i-i) > 2 then self.tiles[old] = nil end end
        collectgarbage()
        local cell = self.world.grid:get(i, j)
        local tile = Source.tile(cell, 0)
        tile.i, tile.x, tile.z = i, cell.x, cell.z
        self.tiles[id] = tile
    end
    return self.tiles[id]
end

-- A cell with its neighbours and every model that reaches into them.
function Tour:scene(i, j)
    local x, z = i*size, j*size
    local scene, sources = ScanScene.new(x, z), {}
    for a = i-1, i+1 do
        for b = j-1, j+1 do
            local tile = self:tile(a, b)
            if tile then sources[scene:add(tile.mesh, tile.x, 0, tile.z)] = tile end
        end
    end
    for _, item in ipairs(Layout.objects.all) do
        local reach = 1.5*size + item.radius
        if not item.shape.grow and math.abs(item.cx-x) < reach and math.abs(item.cz-z) < reach then
            local model = Source.model(item.shape)
            sources[scene:add(model.mesh, item.x, item.y, item.z, item.yaw, item.scale)] = model
        end
    end
    return scene, sources, x, z
end

local function eyes(views, x, z)
    local list = {}
    for i, view in ipairs(views) do list[i] = {x = view.x-x, y = view.y, z = view.z-z} end
    return list
end

local function describe(finding, sources, cell, x, z, all)
    local a, p, b, q = finding:sides()
    local one, other = {id = sources[a].id, stack = sources[a].trace(p)}, {id = sources[b].id, stack = sources[b].trace(q)}
    if not Judge.wanted(finding, one, other, all) then return end
    local names = {Judge.label(one.stack), Judge.label(other.stack)}
    table.sort(names)
    local point, eye = finding:point(), finding:eye()
    return {
        id = ("%d-%s-%d-%d-%d-%d"):format(cell.id, finding.kind, a, p, b, q), kind = Judge.kind(finding, one, other),
        score = Judge.score(finding), size = finding.size, depth = finding.depth,
        x = point.x+x, y = point.y, z = point.z+z, eyeX = eye.x+x, eyeY = eye.y, eyeZ = eye.z+z,
        i = cell.i, j = cell.j, one = names[1], other = names[2],
    }
end

function Tour:search(cell, options)
    local scene, sources, x, z = self:scene(cell.i, cell.j)
    local list, hidden = {}, 0
    for _, finding in ipairs(scene:search(size/2, eyes(cell.views, x, z), options.sicht, {})) do
        local entry = describe(finding, sources, cell, x, z, options.alles)
        if entry then list[#list+1] = entry elseif finding.seen then hidden = hidden+1 end
    end
    scene:release()
    return list, hidden
end

-- The same scene gives the same numbers, so the picture shows what was measured.
function Tour:picture(entry, path)
    local scene, _, x, z = self:scene(entry.i, entry.j)
    local views = eyes({{x = entry.eyeX, y = entry.eyeY, z = entry.eyeZ}, {x = entry.x, y = entry.y, z = entry.z}}, x, z)
    for _, finding in ipairs(scene:search(size/2, {}, 0, {})) do
        local a, p, b, q = finding:sides()
        if entry.id:match("%-.*$") == ("-%s-%d-%d-%d-%d"):format(finding.kind, a, p, b, q) then
            local saved = scene:picture(finding, views[1], views[2], path, 640, 400)
            scene:release()
            return saved
        end
    end
    scene:release()
    return false
end

-- Every cell in sight of the views, each one once.
function Tour:visit(views, options, emit)
    local cells, dropped = gather(self.world.grid, views, options.sicht), 0
    for _, cell in ipairs(cells) do
        local found, hidden = self:search(cell, options)
        dropped = dropped+hidden
        for _, entry in ipairs(found) do emit(entry) end
    end
    return {views = #views, cells = #cells, dropped = dropped}
end

local function visit(routes, options, emit)
    local world = Walk.world()
    local tour, views = Tour.new(world), {}
    for _, path in ipairs(routes) do
        local count = Walk.explore(world, path, views)
        io.stderr:write(("%s · %d Standpunkte\n"):format(path.title, count))
    end
    return tour, tour:visit(views, options, emit)
end

local fields = {"id", "kind", "score", "size", "depth", "x", "y", "z", "eyeX", "eyeY", "eyeZ", "i", "j", "one", "other"}
local function write(file, entry)
    local row = {}
    for i, field in ipairs(fields) do
        local value = entry[field]
        row[i] = type(value) == "number" and ("%.9g"):format(value) or value
    end
    file:write(table.concat(row, "\t"), "\n")
end

local function read(path, emit)
    local totals
    local file = assert(io.open(path), "Ein Teil des Rundgangs ist gescheitert, die Meldung steht weiter oben")
    for line in file:lines() do
        local entry, i = {}, 0
        for value in line:gmatch("[^\t]+") do
            i = i+1
            entry[fields[i] or i] = i > 2 and i < 14 and tonumber(value) or value
        end
        if entry.id == "total" then
            totals = {views = tonumber(entry.kind), cells = entry.score, dropped = entry.size}
        else
            emit(entry)
        end
    end
    file:close()
    return assert(totals, "Ein Teil des Rundgangs ist abgebrochen: " .. path)
end

-- Give every process neighbouring routes, so that few cells are searched twice.
local function spread(routes, options, emit)
    table.sort(routes, function(a, b)
        local p, q = a.points[1], b.points[1]
        if (p.z > 10000) ~= (q.z > 10000) then return p.z < q.z end
        return p.x < q.x or p.x == q.x and a.name < b.name
    end)
    local running, next = {}, 1
    for job = 1, options.jobs do
        local last = math.floor(#routes*job/options.jobs + 0.5)
        local quoted = {}
        for i = next, last do quoted[#quoted+1] = '"' .. routes[i].name .. '"' end
        next = last+1
        if #quoted > 0 then
            local path = ("%s/teil-%d.tsv"):format(options.ordner, job)
            os.remove(path)
            local command = ('"%s" %s --radius %g --sicht %g --jobs 1 --teil "%s" --kerne %d%s'):format(arg[0],
                table.concat(quoted, " "), options.radius, options.sicht, path,
                math.max(1, math.floor(scan.cores()/options.jobs)), options.alles and " --alles" or "")
            -- The Windows shell strips the outer pair of quotes.
            if package.config:sub(1, 1) == "\\" then command = '"' .. command .. '"' end
            running[#running+1] = {pipe = assert(io.popen(command)), path = path}
        end
    end
    local sum = {views = 0, cells = 0, dropped = 0}
    for _, job in ipairs(running) do
        job.pipe:read("*a")
        job.pipe:close()
        for key, value in pairs(read(job.path, emit)) do sum[key] = sum[key]+value end
        os.remove(job.path)
    end
    return sum
end

function Tour.run(names, options)
    local begun = clock.now()
    local routes = Walk.routes(names, options.radius)
    if options.teil then
        scan.threads(tonumber(options.kerne))
        local file = assert(io.open(options.teil, "w"))
        local _, totals = visit(routes, options, function(entry) write(file, entry) end)
        file:write(("total\t%d\t%d\t%d\n"):format(totals.views, totals.cells, totals.dropped))
        file:close()
        return
    end
    scan.directory(options.ordner)
    local jobs = options.jobs > 0 and options.jobs or math.max(1, math.min(4, math.floor(scan.cores()/2)))
    options.jobs = math.min(jobs, math.ceil(#routes/3))
    local entries, known = {}, {}
    local function emit(entry)
        local old = known[entry.id]
        if not old then
            entries[#entries+1], known[entry.id] = entry, entry
        elseif entry.score > old.score then
            for key, value in pairs(entry) do old[key] = value end
        end
    end
    local tour, totals
    if options.jobs > 1 then
        totals = spread(routes, options, emit)
        tour = Tour.new(Walk.world())
    else
        tour, totals = visit(routes, options, emit)
    end
    Report.write(options, names, entries, totals, tour, begun)
end

return Tour
