-- check3d auftauchen [csv]. Strangers in varied clothes come into sight one by one, all at once and again after a short
-- absence. Prints how much longer a frame takes than in the settled scene and which step is to blame.
local Cast = require("tests.arrival_cast")
local Steps = require("tests.arrival_steps")
local Client = require("engine.client")
local open = window.open
window.open = function(w, h, title) open(w, h, title, true) end
net.connect = function()
    return {poll = function() return "" end, disconnect = function() end, flush = function() end}
end
local client = Client.new(nil, {game = "linden", slot = 0, name = "Lotse", host = "127.0.0.1", port = 21703})
window.limit(60)
client:connect()
client.session.id, client.session.deadline = 1, math.huge
local me = client.game.spawn(1, "Lotse")
client.session.players[1] = me
local csv = arg[3] and assert(io.open(arg[3], "w"))
if csv then csv:write("phase;bild;uhr_mehr;cpu_mehr;schritte\n") end

local function frame()
    client.session.tick = client.session.tick + 1
    Steps.begin()
    client:poll(1 / 60)
    client:render(clock.now())
    return Steps.finish()
end

local function fitted(id)
    local avatar = client.scene.avatars[id]
    return avatar and not avatar.provisional and not avatar.fitting and not client.actors.visible[id].cropJobs
end

local function settled(cast)
    for _, one in ipairs(cast) do
        if client.session.players[one.id] and not fitted(one.id) then return false end
    end
    return true
end

local function quantile(rows, key, share)
    local values = {}
    for i, row in ipairs(rows) do values[i] = row[key] end
    table.sort(values)
    return values[math.max(1, math.ceil(#values * share))]
end

-- What a frame costs with the people who are already there: the median of the calm frames before the next arrival.
local function usual(rows, last, key)
    local calm = {}
    for i = math.max(1, last - 9), last do calm[#calm + 1] = rows[i] end
    return quantile(calm, key, 0.5)
end

local function extra(rows, first, last)
    local cpu, wall = usual(rows, last, "cpu"), usual(rows, last, "wall")
    for i = first, last do rows[i].moreCpu, rows[i].moreWall = rows[i].cpu - cpu, rows[i].wall - wall end
end

-- Play frames until everybody in the cast is dressed and the pause after the last arrival is over.
local function play(title, cast, gap)
    local rows, shown, index, rest, first, longest = {}, 0, 0, 0, 1, 0
    local since = {}
    repeat
        if shown < #cast and index % gap == 0 then
            if index > 0 then extra(rows, first, index) end
            first = index + 1
            repeat
                shown = shown + 1
                client.session.players[cast[shown].id] = cast[shown]
            until gap > 1 or shown == #cast
        end
        index = index + 1
        rows[index] = frame()
        for i = 1, shown do
            local id = cast[i].id
            since[id] = since[id] or not fitted(id) and {index} or nil
            if since[id] and not since[id].done and fitted(id) then
                since[id].done = true
                longest = math.max(longest, index - since[id][1])
            end
        end
        rest = shown == #cast and settled(cast) and rest + 1 or 0
        assert(index < 6000, "Somebody never arrives")
    until rest == 25
    extra(rows, first, index)
    local worst, sums, over = rows[1], {}, 0
    for i, row in ipairs(rows) do
        if row.moreCpu > worst.moreCpu then worst = row end
        if row.moreCpu > 0.5 then over = over + row.moreCpu end
        for name, time in pairs(row.steps) do sums[name] = (sums[name] or 0) + time end
        if csv then csv:write(("%s;%d;%.3f;%.3f;%s\n"):format(title, i, row.moreWall, row.moreCpu, Steps.list(row.steps))) end
    end
    print(("%-16s CPU max %6.1f  p99 %6.1f  Summe %6.1f | Uhr max %6.1f | vollständig nach höchstens %d Bildern"):format(title,
        worst.moreCpu, quantile(rows, "moreCpu", 0.99), over, quantile(rows, "moreWall", 1), longest))
    print("    schlechtestes Bild: " .. Steps.list(worst.steps))
    print("    Summe: " .. Steps.list(sums))
end

local function leave(frames)
    for id in pairs(client.session.players) do
        if id ~= 1 then client.session.players[id] = nil end
    end
    for _ = 1, frames do frame() end
end

for _ = 1, 150 do frame() end
local calm = {}
for i = 1, 90 do calm[i] = frame() end
print(("%s in ms. Ohne Fremde: CPU %.2f (p99 %.2f), Uhr %.2f"):format(Steps.clock, quantile(calm, "cpu", 0.5),
    quantile(calm, "cpu", 0.99), quantile(calm, "wall", 0.5)))
local first, second = Cast.make(client.game, me, 2, 12), Cast.make(client.game, me, 14, 12)
play("kalt, einzeln", first, 30)
leave(60)
play("kalt, gemeinsam", second, 1)
leave(10)
play("warm, gemeinsam", second, 1)
leave(90)
play("warm, einzeln", first, 30)
if csv then csv:close() end
client:close()
