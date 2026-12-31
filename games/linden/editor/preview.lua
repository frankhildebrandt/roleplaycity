local Avatar = require("games.linden.avatar")
local Armwear = require("games.linden.character.armwear")
local BodyHair = require("games.linden.character.body_hair")
local Coats = require("games.linden.character.coats")
local Finish = require("games.linden.closet.finish")
local Outfit = require("games.linden.character.outfit")
local Harness = require("games.linden.character.harness")
local Look = require("games.linden.character.look")
local Masks = require("games.linden.character.accessories.mask_layers")
local Pieces = require("games.linden.character.separates")
local Stockings = require("games.linden.character.stockings")
local Framing = require("games.linden.editor.framing")
local Preview = {frame = Framing.select, framing = Framing.capture, restore = Framing.restore}
Preview.__index = Preview

local clearFace = {hair = 9, beard = 1, beardCut = 1, glasses = 1, eyewear = 1, hat = 1, headwear = 1, mask = 1, earL = 1, earR = 1, neck = 1}
local bareHands = {gloves = 1, armwear = 1, notice = "Vorschau ohne Handschuhe"}
local ears = {hair = 9, notice = "Vorschau ohne Haare"}
local shirt = {coat = 1, notice = "Vorschau ohne geschlossene Jacke"}

local layers = {
    {label = "Automatisch"},
    {label = "Ganzes Outfit"},
    {label = "Ohne Jacke", coat = 1, jacket = 1, coatClosure = 1},
    {label = "Unterwäsche", coat = 1, jacket = 1, coatClosure = 1, top = 1, outfit = 8,
        dress = 1, costume = 1, mascotHead = 2, swim = 1, swimTop = 1, swimBottom = 1,
        skirt = 1, shorts = 1, trousers = 8, bottom = 1, belt = 1, harness = 1, shoes = 4, shoeCut = 1,
        gloves = 1, armwear = 1, hat = 1, headwear = 1, neck = 1, mask = 1},
}

function Preview:layerName()
    return layers[self.level or 1].label
end

function Preview:layerActive()
    return (self.level or 1) > 1
end

-- Compare layers in the same framing without changing the saved selection.
function Preview:layer(delta)
    self.level = ((self.level or 1) - 1 + delta) % #layers + 1
    self.notice = nil
    return self:layerName()
end

function Preview:reset()
    self:restore({view = self.view, yaw = 0.16, zoom = 0})
end

-- A cropped view exposes the whole boot shaft or cuff while keeping the saved layers intact.
local function bareLegs(view)
    view.skirt, view.belt = 1, 1
    view.trousers, view.bottom, view.shorts, view.lower, view.briefs = 8, 1, 1, 5, 6
    view.dress, view.costume, view.swim, view.swimBottom, view.coat, view.jacket = 1, 1, 1, 1, 1, 1
    return view
end

local closeups = {
    arms = {dress = 1, costume = 1, swim = 1, outfit = 8, top = 1, vest = 2, jacket = 1, coat = 1,
        notice = "Vorschau mit freien Armen"},
    belt = {dress = 1, costume = 1, swim = 1, coat = 1, jacket = 1, outfit = 8, vest = 1, top = 5,
        notice = "Vorschau mit freier Taille"},
    harness = {coat = 1, jacket = 1, vest = 2, notice = "Vorschau über einem Unterhemd"},
    open = {coat = 1, jacket = 1, notice = "Vorschau ohne Jacke"},
    suit = {harness = 1, skirt = 1, belt = 1, top = 1, coat = 1, jacket = 1, outfit = 8, vest = 1, dress = 1, costume = 1, bottom = 1,
        shorts = 1, trousers = 8, stockings = 1, notice = "Vorschau ohne Oberbekleidung"},
    vest = {harness = 1, top = 1, coat = 1, jacket = 1, outfit = 8, dress = 1, costume = 1, swim = 1,
        notice = "Vorschau ohne Oberbekleidung"},
    foundation = {harness = 1, top = 1, coat = 1, jacket = 1, outfit = 8, vest = 1, dress = 1, costume = 1, swim = 1,
        notice = "Vorschau ohne Oberbekleidung"},
    waist = {skirt = 1, belt = 1, bottom = 1, shorts = 1, trousers = Look.limits.trousers, dress = 1, costume = 1, swim = 1, jacket = 1, coat = 1, stockings = 1,
        notice = "Vorschau ohne Überbekleidung"},
    feet = bareLegs({notice = "Vorschau mit freien Beinen"}),
    socks = bareLegs({shoes = 4, shoeCut = 1, notice = "Vorschau ohne Schuhe"}),
    hosiery = bareLegs({shoes = 4, shoeCut = 1, socks = 4, notice = "Vorschau mit freien Beinen"}),
    cuff = bareLegs({shoes = 4, shoeCut = 1, socks = 4, stockings = 9, notice = "Abschluss am Probestrumpf"}),
    hair = {hat = 1, headwear = 1, mask = 1, notice = "Vorschau ohne Hut und Maske"},
    beard = {mask = 1, notice = "Vorschau ohne Maske"},
    eyes = clearFace, lips = clearFace, face = clearFace,
    ringsL = bareHands, ringsR = bareHands,
    earL = ears, earR = ears,
}
-- Body hair shows on the skin. The lower layer always stays on.
local bare = {coat = 1, jacket = 1, top = 1, outfit = 8, vest = 1, dress = 1, costume = 1, swim = 1, swimTop = 1, swimBottom = 1,
    skirt = 1, shorts = 1, trousers = 8, bottom = 1, belt = 1, lower = 5, briefs = 5, stockings = 1, socks = 4, shoes = 4,
    shoeCut = 1, gloves = 1, armwear = 1, bra = 17, notice = "Vorschau in Unterwäsche"}
for _, area in ipairs(BodyHair.areas) do closeups[area.form] = bare end
-- An undershirt keeps the natural skin on the arms and legs.
local undershirt = setmetatable({vest = 2}, {__index = bare})
for _, key in ipairs({"arms", "forearms", "legs", "buttocks"}) do closeups[key .. "Hair"] = undershirt end
closeups.bodyHair = undershirt

closeups.briefs = setmetatable({outfit = 8, top = 1, vest = 1, swimBottom = 1}, {__index = closeups.waist})

-- A closed pullover masks the shirt. Tights have no cuff to display.
local function closeup(view, look)
    if view == "harness" then return Harness.bare(look) and closeups.harness or closeups.open end
    if view == "head" and Masks.coversHat(look) or view == "portrait" and Masks.coversEyes(look) then
        return closeups.beard
    end
    if view == "arms" and Armwear.showsDress(look) then return end
    if (view == "torso" or view == "shirt") and Coats.closed[look.coat] then return shirt end
    if view == "cuff" and look.stockings ~= 1 and not Stockings.tights(look) then return closeups.hosiery end
    return closeups[view]
end

function Preview.new()
    local player = {id = 1, x = 0, z = 0, yaw = 0.16, speed = 0, state = {wave = 0}}
    return setmetatable({avatar = Avatar.new(), player = player, zoom = 1}, Preview)
end

-- Leave room for waist-length cuts in the rear view while keeping hats hidden.
function Preview:angle(index)
    if index == 3 and self.view and self.view:find("Hair$") then
        self.player.yaw = math.pi
    elseif index == 3 and self.view then
        self.player.yaw, self.zoom = math.pi, 0.68
        return
    elseif index == 3 then
        self.clear = not self.clear
    else
        self.player.yaw = index == 1 and 0 or math.pi * 0.5
    end
    self.zoom = 1
end

-- Strip occluders only from the preview, never from a saved or replicated selection.
function Preview:selection(look, facial, gallery, allowLayers)
    self.notice = nil
    if self.region or gallery then return Look.encode(look) end
    local manual = allowLayers ~= false and not facial and self:layerActive()
    if manual and self.level == 2 then return Look.encode(look) end
    local overrides = manual and layers[self.level] or self.clear and facial and clearFace
        or self.zoom >= 0.5 and closeup(self.view, look)
    local unmask = not manual and self.zoom >= 0.5 and self.view ~= "full" and self.view ~= "mascot" and Outfit.masked(look)
    if not overrides and not unmask then return Look.encode(look) end
    look = Pieces.view(look)
    local copy = {}
    for _, key in ipairs(Look.fields) do
        copy[key] = (overrides and overrides[key]) or look[key]
        if copy[key] ~= look[key] then self.notice = overrides.notice end
    end
    for _, field in ipairs(Finish.fields) do copy[field] = look[field] end
    if manual then return Look.encode(copy) end
    if unmask then
        copy.costume, copy.mascotHead = 1, 2
        self.notice = self.notice or "Vorschau ohne Kostüm"
    end
    if self.view == "vest" and Pieces.suit(look.swim) then copy.swim = look.swim end
    if self.view == "briefs" and copy.bra == 1 and copy.swimTop == 1 then copy.bra = 3 end
    if (self.view == "foundation" or self.view == "vest" or self.view == "suit") and copy.bra == 1 and copy.swimTop == 1 then
        copy.bra = 17
    end
    return Look.encode(copy)
end

function Preview:draw(renderer, look, layout, time, allowLayers)
    local w, h, zoom = layout.stage, layout.h, self.zoom
    self.player.state.look = self:selection(look, layout.facial, layout.gallery, allowLayers)
    local distance, target, height, cx, cy = Framing.place(self, renderer, look, layout, time)
    overlay.clear(0x10232b)
    overlay.glow(w / 2, h * 0.43, w * 0.86, h * 0.86, 0x82a59f)
    overlay.glow(w * 0.28, h * 0.23, w * 0.62, h * 0.54, 0x47488e90)
    if zoom < 0.2 or self.view == "feet" or self.view == "socks" or self.view == "legs" then
        local ground = cy + h * target / height
        overlay.glow(cx, ground, h * 0.36, h * 0.048, 0xc407171a)
        overlay.glow(cx, ground, h * 0.18, h * 0.018, 0xde07171a)
    end
    cx, cy = cx + (self.panX or 0), cy + (self.panY or 0)
    local fov = 26
    if self.region then
        fov = require("games.linden.tattoos.camera").project(self, distance, target, height, cx, cy, h)
    end
    renderer:studio(distance, target, fov, cx, cy, true, self.pitch or 0)
    self.avatar:draw(renderer, self.player, time)
    renderer:finish()
end

return Preview
