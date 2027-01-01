-- The machine of Berth: a slim column with a screen and the lit mark on top, low enough for the parking decks.
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local signet = require("games.linden.berth.signet")
local petrol, gold, iron = M.lacquer + 0x1f4b57, M.lacquer + 0xf3c969, M.wear + 0x2a3436
local black, glow, lines, mark = 0x14191c, 0x01173f4b, 0x01bfe0dc, 0x18f3c969

local function front(k)
    k:bevel(0, 1.36, 0.212, 0.52, 0.4, 0.05, black, 0.016)
    Paint.face(k, 0, 1.36, 0.239, 0.46, 0.335, glow)
    signet(k, -0.15, 1.44, 0.241, 0.09, mark)
    for i = 0, 2 do
        Paint.face(k, -0.13, 1.33 - i*0.055, 0.241, 0.12, 0.034, lines)
        Paint.face(k, 0.075, 1.33 - i*0.055, 0.241, 0.24, 0.014, lines)
    end
    k:bevel(0, 1.035, 0.216, 0.4, 0.13, 0.06, iron, 0.014)
    Paint.face(k, 0, 1.05, 0.248, 0.26, 0.022, black)
    k:box(0, 0.995, 0.255, 0.3, 0.012, 0.05, gold)
    Paint.face(k, 0, 0.62, 0.202, 0.42, 0.5, iron)
    for i = -2, 2 do Paint.face(k, 0, 0.5 + i*0.03, 0.204, 0.3, 0.011, black) end
end

return function(k)
    k:bevel(0, 0.07, 0, 0.74, 0.14, 0.54, M.concrete + 0x757570, 0.03)
    k:bevel(0, 0.93, 0, 0.64, 1.6, 0.4, petrol, 0.05, nil, true)
    k:bevel(0, 1.755, 0.03, 0.7, 0.07, 0.48, gold, 0.02, nil, true)
    k:post(0, 1.78, 0, 0.035, 0.14, iron)
    k:bevel(0, 2.17, 0, 0.54, 0.54, 0.11, petrol, 0.03)
    if k.detail > 1 then return end
    for turn = 0, 180, 180 do signet(k:at(0, 0, 0, turn), 0, 2.17, 0.058, 0.36, mark) end
    front(k)
end
