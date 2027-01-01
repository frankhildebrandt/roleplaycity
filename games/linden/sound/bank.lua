local Bank = {}
Bank.__index = Bank
local singles = {
    "open", "close", "car", "coins", "start", "brake", "bag", "zip", "take", "drop", "cap", "tap", "crack", "thunder", "swing", "blow", "shot", "alarm",
    "surf", "wind", "rain", "horn", "idle", "engine", "electric", "road",
    "squeal", "turbo", "nitro", "vent", "pop", "crash",
    "ringmoewe", "ringkai", "ringdisko", "ringklassik", "ping", "wecker",
}
-- Five steps of every kind of shoe and of the ball of a hard sole on every hard floor.
-- Loose ground covers the difference between soles.
local steps = {grass = 5, sand = 5, gravel = 5, snow = 5, wet = 7}
for _, floor in ipairs({"asphalt", "paving", "tile", "wood", "metal"}) do
    steps["ball" .. floor] = 5
    for _, shoe in ipairs(require("games.linden.sound.shoes").names) do steps[shoe .. floor] = 5 end
end

-- A missing sample must not prevent login. Only the affected source stays silent.
function Bank.new(offline)
    local mixer = offline or audio.effects()
    local function load(name)
        local id = mixer:load("assets/sounds/" .. name .. ".wav")
        if id == 0 then print("Sound unavailable: " .. name) end
        return id
    end
    local sounds = {}
    for _, name in ipairs(singles) do sounds[name] = load(name) end
    for name, count in pairs(steps) do
        sounds[name] = {}
        for i = 1, count do sounds[name][i] = load(name .. i) end
    end
    return setmetatable({mixer = mixer, sounds = sounds, playing = {},
                         ready = offline ~= nil or mixer:start()}, Bank)
end

-- Start each round differently. Leave two other sounds between uses of a recording,
-- since boots and sandals draw twice per step from the same set.
local function nextClip(clips)
    local n = #clips
    if not clips.index or clips.index == n then
        for i = 1, n - 1 do
            local first, last = i, n
            if clips.index and i == 1 then first, last = 2, n - 2 end
            if clips.index and i == 2 then last = n - 1 end
            local j = math.random(first, last)
            clips[i], clips[j] = clips[j], clips[i]
        end
        clips.index = 0
    end
    clips.index = clips.index + 1
    return clips[clips.index]
end

function Bank:play(group, name, volume, pan, pitch)
    local gain = self[group] * volume
    if gain < 0.001 then return end
    local clip = self.sounds[name]
    if type(clip) == "table" then clip = nextClip(clip) end
    self.mixer:play(clip, gain, pan or 0, pitch or 1)
end

-- Keep an individual source's cursor across ticks, including changes in pitch or camera direction.
function Bank:loop(slot, group, name, volume, pan, pitch)
    local gain = self[group] * volume
    if gain < 0.001 then
        if not self.playing[slot] then return end
        self.playing[slot], gain = nil, 0
    else
        self.playing[slot] = true
    end
    self.mixer:loop(slot, self.sounds[name], gain, pan or 0, pitch or 1)
end

function Bank:clear()
    self.mixer:clear()
    self.playing = {}
end

return Bank
