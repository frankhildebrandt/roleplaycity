-- Scenes prepared in advance. A scene has a name and steps, and every step is a line of orders.lua that runs on its own.
local Orders = require("games.linden.gamemaster.orders")
local Text = require("games.linden.social.text")
local Wire = require("games.linden.records.wire")
local Scenes = {most = 40, steps = 10, name = 32}
Scenes.__index = Scenes

function Scenes.new(database)
    local self = setmetatable({database = database, list = {}, serial = 0}, Scenes)
    for _, row in ipairs(database and database:read("SELECT id, name, steps FROM gamemaster_scenes ORDER BY id") or {}) do
        local scene = {id = tonumber(row[1]), name = row[2], steps = row[3] ~= "" and Wire.split(row[3], "\n") or {}}
        self.list[#self.list + 1], self.serial = scene, scene.id
    end
    return self
end

local function save(self, scene)
    if not self.database then return end
    self.database:write([[INSERT INTO gamemaster_scenes (id, name, steps) VALUES ($1, $2, $3)
        ON CONFLICT (id) DO UPDATE SET name = excluded.name, steps = excluded.steps]],
        scene.id, scene.name, table.concat(scene.steps, "\n"))
end

function Scenes:find(id)
    for i, scene in ipairs(self.list) do
        if scene.id == id then return scene, i end
    end
end

-- Returns the new scene, or nothing and the reason.
function Scenes:create(name)
    if not Text.valid(name, Scenes.name) then return nil, "invalid" end
    if #self.list >= Scenes.most then return nil, "full" end
    self.serial = self.serial + 1
    local scene = {id = self.serial, name = Text.trim(name), steps = {}}
    self.list[#self.list + 1] = scene
    save(self, scene)
    return scene
end

-- Add a step at the end. Returns the reason if that is not possible.
function Scenes:add(scene, line)
    if not Orders.read(line) then return "invalid" end
    if #scene.steps >= Scenes.steps then return "full" end
    scene.steps[#scene.steps + 1] = line
    save(self, scene)
end

function Scenes:cut(scene, step)
    table.remove(scene.steps, step)
    save(self, scene)
end

function Scenes:remove(id)
    local _, index = self:find(id)
    table.remove(self.list, index)
    if self.database then self.database:write("DELETE FROM gamemaster_scenes WHERE id = $1", id) end
end

function Scenes.describe(scene)
    return table.concat({scene.id, scene.name, unpack(scene.steps)}, "\n")
end

return Scenes
