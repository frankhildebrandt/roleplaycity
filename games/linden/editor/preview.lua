local Avatar = require("games.linden.avatar")
local Outfit = require("games.linden.character.outfit")
local Look = require("games.linden.character.look")
local Framing = require("games.linden.editor.framing")
local Preview = {frame = Framing.select}
Preview.__index = Preview

local clearFace = {hair = 9, beard = 1, beardCut = 1, glasses = 1, hat = 1, mask = 1, earL = 1, earR = 1, neck = 1}
local bareHands = {gloves = 1, notice = "Vorschau ohne Handschuhe"}
local ears = {hair = 9, notice = "Vorschau ohne Haare"}

-- A cropped view exposes the whole boot shaft or cuff while keeping the saved layers intact.
local function bareLegs(view)
    view.trousers, view.bottom, view.lower, view.briefs = 8, 1, 5, 6
    view.dress, view.costume, view.swim, view.coat = 1, 1, 1, 1
    return view
end

local closeups = {
    torso = {jacket = 1, notice = "Vorschau ohne Jacke"},
    waist = {bottom = 1, trousers = Look.limits.trousers, notice = "Vorschau ohne Hose"},
    feet = bareLegs({notice = "Vorschau mit freien Beinen"}),
    socks = bareLegs({shoes = 4, shoeCut = 1, stockings = 1, notice = "Vorschau ohne Schuhe und Strümpfe"}),
    hosiery = bareLegs({shoes = 4, shoeCut = 1, socks = 4, notice = "Vorschau mit freien Beinen"}),
    hair = {hat = 1, mask = 1, notice = "Vorschau ohne Hut und Maske"},
    beard = {mask = 1, notice = "Vorschau ohne Maske"},
    ringsL = bareHands, ringsR = bareHands,
    earL = ears, earR = ears,
}

function Preview.new()
    local player = {id = 1, x = 0, z = 0, yaw = 0.16, speed = 0, state = {wave = 0}}
    return setmetatable({avatar = Avatar.new(), player = player, zoom = 1}, Preview)
end

-- Leave room for waist-length cuts in the rear view while keeping hats hidden.
function Preview:angle(index)
    if index == 3 and self.view then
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
function Preview:selection(look, facial)
    self.notice = nil
    if self.player.studio then return Look.encode(look) end
    local overrides = self.clear and facial and clearFace or self.zoom >= 0.5 and closeups[self.view]
    local unmask = self.zoom >= 0.5 and self.view ~= "full" and Outfit.masked(look)
    if not overrides and not unmask then return Look.encode(look) end
    local copy = {}
    for _, key in ipairs(Look.fields) do
        copy[key] = (overrides and overrides[key]) or look[key]
        if copy[key] ~= look[key] then self.notice = overrides.notice end
    end
    if unmask then
        copy.costume = 1
        self.notice = self.notice or "Vorschau ohne Kostüm"
    end
    return Look.encode(copy)
end

function Preview:draw(renderer, look, layout, time)
    local w, h, zoom = layout.stage, layout.h, self.zoom
    self.player.state.look = self:selection(look, layout.facial)
    local distance, target, height, cx, cy = Framing.place(self, renderer, look, layout, time)
    overlay.clear(0x10232b)
    overlay.glow(w / 2, h * 0.43, w * 0.86, h * 0.86, 0x82a59f)
    overlay.glow(w * 0.28, h * 0.23, w * 0.62, h * 0.54, 0x47488e90)
    if zoom < 0.2 or self.view == "feet" or self.view == "socks" or self.view == "legs" then
        local ground = cy + h * target / height
        overlay.glow(cx, ground, h * 0.36, h * 0.048, 0xc407171a)
        overlay.glow(cx, ground, h * 0.18, h * 0.018, 0xde07171a)
    end
    renderer:studio(distance, target, 26, cx, cy, true)
    self.avatar:draw(renderer, self.player, time)
    renderer:finish()
end

return Preview
