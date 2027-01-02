local smokes = require("games.linden.economy.cigarettes")
-- What the hands hold while somebody uses an article up. "hand" and "other" name goods of gear/goods.lua, the ones below
-- exist only here. From the held point "reach" leads along the thumb to the place that touches the mouth, "rim" from the
-- middle to the edge on that side and "aside" towards the palm, all in metres. A bitten piece reaches less and less far,
-- down to "rest". "above" is the height at which the working hand dips into the other one, and "dip" how far it turns the
-- thing down there.
local finger = {0.16, 0.20, 0.95, 1.05, -0.02, 0.05, 0.08, 0.10, 0.45}
local wide = {0.42, 0.44, 0.46, 0.48, -0.04, 0.10, 0.10, 0.16, -0.10}
local pinch = {0.92, 1.05, 1.20, 1.30, -0.04, 0.10, 0.10, 0.16, 0.62}

-- "left" goods lose a piece with every bite, "once" disappears in the mouth and comes back with the next one.
local goods = {
    Water = {grip = "upright", model = "assets/objects/konsum_wasser/model.glb", scale = 0.72, at = {0, 0.110, 0}, round = 0.035},
    Carton = {grip = "tray", model = "assets/objects/pizzeria_karton_offen/model.glb", at = {0, 0, -0.10}},
    Beer = {grip = "upright", form = "openBottle", color = 0xe3a63a, at = {0, 0.085, 0}, round = 0.033},
    Spirit = {grip = "upright", form = "openBottle", color = 0xa4322c, at = {0, 0.085, 0}, round = 0.033},
    Apple = {grip = "upright", form = "appleBitten", at = {0, 0, 0}, round = 0.036, left = true},
    Croissant = {grip = "upright", form = "croissantBitten", at = {0, -0.030, 0}, round = 0.024, left = true},
    Sandwich = {grip = "upright", form = "sandwichBitten", at = {0, -0.032, 0}, round = 0.030, shape = wide, left = true},
    Burger = {grip = "upright", form = "burgerBitten", at = {0, -0.018, 0}, round = 0.033, shape = wide, left = true},
    Slice = {grip = "upright", form = "pizzaSlice", at = {0, -0.070, 0}, round = 0.008, left = true, shape = pinch},
    Fry = {grip = "upright", form = "fry", at = {0, -0.045, 0}, round = 0.004, once = true, shape = pinch},
    Bowl = {grip = "palm", form = "bowl", at = {0, 0, -0.01}},
    Spoon = {grip = "upright", form = "spoon", at = {0, 0, 0}, round = 0.005, shape = pinch},
    Pill = {grip = "upright", form = "pill", at = {0, -0.036, 0}, round = 0.004, once = true, shape = pinch},
    Salve = {grip = "upright", at = {0, 0, 0}, round = 0.006,
             shape = {0.10, 0.10, 0.12, 0.16, -0.10, 0.10, -0.10, 0.10, 0.10}},
    Patch = {grip = "upright", form = "patch", at = {0, 0, 0}, round = 0.004, shape = pinch},
    Dropper = {grip = "upright", form = "dropper", color = 0xe0a33c, at = {0, 0.034, 0}, round = 0.024},
    Cigarette = {grip = "finger", form = "cigarette", at = {0, 0, 0}, left = true, shape = finger},
    Joint = {grip = "finger", form = "joint", at = {0, 0, 0}, left = true, shape = finger},
}

local pill = {hand = "Pill", reach = 0.042, rim = 0}
local Servings = {
    water = {hand = "Water", reach = 0.093, rim = 0},
    beer = {hand = "Beer", reach = 0.133, rim = 0}, spirit = {hand = "Spirit", reach = 0.133, rim = 0},
    coffee = {hand = "coffee", reach = 0.062, rim = 0.038},
    cola = {hand = "cola", reach = 0.134, rim = 0, aside = 0.020},
    apple = {hand = "Apple", reach = 0.004, rim = 0.032},
    pastry = {hand = "Croissant", reach = 0.094, rest = 0.009, rim = 0}, bread = {hand = "Sandwich", reach = 0.097, rest = 0.013, rim = 0},
    burger = {hand = "Burger", reach = 0.068, rest = 0.010, rim = 0},
    stew = {hand = "Spoon", other = "Bowl", reach = 0.112, rim = 0, above = 0.060},
    fries = {hand = "Fry", other = "fries", reach = 0.078, rim = 0, above = 0.090},
    salve = {hand = "Salve", other = "salve", reach = 0, rim = 0},
    tiefblau = {hand = "Patch", reach = 0.010, rim = 0}, seeruh = {hand = "Dropper", reach = 0.085, rim = 0},
    haze = {hand = "Joint", reach = 0.030, rim = 0},
}
for _, id in ipairs({"moewenrot", "sturmflut", "deichgruen", "leuchtfeuer"}) do
    Servings[id] = {hand = "Slice", other = "Carton", reach = 0.140, rest = 0.014, rim = 0, above = 0.090, dip = 1.45}
end
for _, pack in ipairs(smokes) do Servings[pack.id] = {hand = "Cigarette", reach = 0.030, rim = 0} end

local function of(id)
    return Servings[id] or pill
end

-- The good that one hand of somebody shows who uses something up, or nothing for a hand that stays free or holds on to
-- something else.
local function held(state, side)
    local serving = of(state.consume)
    if (side == "left") == (state.consumeLeft == true) then return serving.hand end
    local carried = state.gear and state.gear[side]
    return (not carried or carried == state.consume) and serving.other or nil
end

return {goods = goods, of = of, held = held}
