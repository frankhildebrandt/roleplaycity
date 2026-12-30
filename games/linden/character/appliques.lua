local Edges = require("games.linden.character.motifs.edges")
local Emblems = require("games.linden.character.motifs.emblems")
local Finish = require("games.linden.closet.finish")
local Motifs = require("games.linden.closet.motifs")
local Places = require("games.linden.closet.places")

-- Prepare the appliques of a garment for the renderer, which lays them on the fitted cloth.
local Appliques = {}
local inks = {seam = 2, metal = 4}
local first = 13
local drawings, slots = {}, {coat = true, jacket = true, top = true, vest = true, dress = true}

function Appliques.carries(slot)
    return slots[slot] == true
end

local function drawing(motif)
    local key = Motifs[motif][1]
    drawings[motif] = drawings[motif] or (Emblems[key] or Edges[key])()
    return drawings[motif]
end

local function scaled(line, scale)
    local result = {}
    for i, value in ipairs(line) do result[i] = value * scale end
    return result
end

local function patches(motif, scale, role)
    local list = {}
    for i, patch in ipairs(motif > 1 and drawing(motif) or {}) do
        list[i] = {role = inks[patch.ink] or role, lift = patch.lift * (0.4 + 0.6 * scale),
                   left = scaled(patch.left, scale), right = scaled(patch.right, scale)}
    end
    return list
end

local function place(name, index, motif, slot, cut, body)
    local spot, area = Places[name], Places.original(name, slot, cut, body) or {}
    local x, y = Places.middle(name, body)
    return {
        back = spot.back, edge = spot.edge, x = x, y = y,
        left = area[1], bottom = area[2], width = area[3], height = area[4],
        patches = patches(motif, Places.scale(name, body), first + index),
    }
end

-- Return the places of a finished piece and a tag that tells its mesh from others of the same cut.
function Appliques.of(finish, slot, cut, body)
    if not slots[slot] then return end
    local list, tag = {}, ""
    for i, spot in ipairs(Finish.places) do
        local name, choice = spot[1], finish[spot[1]]
        if choice then
            list[#list + 1] = place(name, i, choice.motif, slot, cut, body)
            tag = tag .. spot[2] .. choice.motif
        end
    end
    if #list > 0 then return list, tag end
end

return Appliques
