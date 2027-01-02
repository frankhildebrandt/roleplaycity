local Grid = require("engine.world.grid")
local Tiles = require("engine.client.tiles")
local Scene = require("engine.client.scene")

-- The streamed list must retain the order of its doors and the label rules through a view change.
local function verify(tiles, live)
    local view = tiles:view()
    assert(view == tiles:view())
    local index, signs = 0, 0
    for _, tile in pairs(tiles.loaded) do
        index = index + 1
        local cell, entry = tile.cell, view.meshes[index]
        assert(live[tile.mesh] and tile.mesh == entry.mesh)
        assert(cell.x == entry.x and cell.z == entry.z and entry.near == (tile.detail ~= 2))
        assert(entry.doors == (cell.i == 0) and view.doors[index] == (entry.doors and cell.doors or nil))
        if tile.detail <= tiles.scenery.labelDetail(cell) then
            signs = signs + 1
            assert(view.labels[signs] == cell)
        end
    end
    assert(index == #view.meshes and signs == #view.labels)
    return view
end

-- Somebody else on the same slot arrives with an avatar of their own, and the previous one is let go exactly once.
local function succession(scene)
    local released = {}
    scene.style.avatar.new = function()
        return {animate = function(self, actor) self.hidden = actor.undressed end,
                release = function(self) released[#released + 1] = self end}
    end
    local function show(name, undressed)
        scene:update({x = 477, z = 0}, {[2] = name and {id = 2, name = name, x = 480, z = 0, undressed = undressed}}, 0)
        return scene.avatars[2], scene.arrivals[2]
    end
    local mira = show("Mira")
    assert(show("Mira") == mira and #released == 0)
    local nobody, guest = show("Gast", true)
    assert(not nobody and guest ~= mira and released[1] == mira)
    assert(show("Gast") == guest and not scene.arrivals[2] and #released == 1)
    show("Jo", true)
    local back = show("Mira")
    assert(back ~= mira and back.name == "Mira" and #released == 3)
    assert(not show() and released[4] == back and not next(scene.arrivals))
end

-- Only a normal frame with the previous footprint in reach can stream after submission.
return function(mesh, live)
    local function generate(cell)
        cell.doors[1] = {object = true}
        if cell.i == 0 then cell.doors[2] = {id = cell.id} end
    end
    local scenery = {tile = function() return mesh("tile") end,
                     labelDetail = function(cell) return cell.j == 1 and 1 or 0 end}
    local tiles = Tiles.new(Grid.new(48, 64, generate), scenery)
    local scene = setmetatable({tiles = tiles, style = {scenery = scenery, avatar = {}}, avatars = {}, arrivals = {}}, Scene)
    local function visit(x, capture, defer)
        return scene:update({x = x, z = 0}, {}, 0, capture, defer)
    end
    assert(not visit(8, false, true) and #tiles.queue == 0)
    local first = verify(tiles, live)
    local work = assert(visit(12, false, true))
    assert(tiles.x == 8 and tiles:view() == first)
    work()
    assert(tiles.x == 12 and tiles.batch and verify(tiles, live) ~= first)
    assert(not visit(52, false, true) and tiles.x == 52)
    assert(not visit(54, true, true) and #tiles.queue == 0)
    assert(not visit(480, false, true) and tiles.x == 480 and #tiles.queue == 0)
    verify(tiles, live)
    assert(not visit(477, false, false) and tiles.x == 477)
    succession(scene)
    tiles:release()
    assert(tiles.batch == nil)
end
