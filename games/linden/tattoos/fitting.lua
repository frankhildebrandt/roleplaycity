local Clothing = require("games.linden.character.clothing")
local Costumes = require("games.linden.character.costumes")
local Ownership = require("games.linden.character.ownership")
local Pieces = Clothing.labels.swimTop and require("games.linden.character.separates")
local Fitting = {}
Fitting.__index = Fitting

-- Same two columns as the wardrobe. A preview hides a physical slot, including its legacy cuts.
local slots = {
    {"Kopf", "hat", "hat", "headwear"}, {"Hals", "neck", "neck"},
    {"Jacke", "jacket", "coat", "jacket"}, {"Oberteil", "top", "top", "outfit"},
    {"Unterhemd", "vest", "vest"}, {"Wäsche oben", "foundation", "swimTop", "bra"},
    {"Hände", "gloves", "gloves"}, {"Armschmuck", "wrist", "wristL", "wristR"},
    {"Brille", "glasses", "glasses", "eyewear"}, {"Einteiler", "dress", "costume", "dress"},
    {"Überziehshorts", "shorts", "shorts"}, {"Hose", "trousers", "bottom", "trousers"},
    {"Wäsche unten", "briefs", "swimBottom", "briefs", "lower"},
    {"Strümpfe", "hosiery", "stockings"}, {"Socken", "socks", "socks"},
    {"Schuhe", "shoes", "shoeCut", "shoes"},
    {"Gürtel", "belt", "belt"}, {"Stulpen", "armwear", "armwear"}, {"Rock", "skirt", "skirt"},
    {"Maske", "mask", "mask"},
}

Fitting.count = #slots

local function worn(look, slot)
    local key = slot[2]
    if key == "hat" then
        local cut = Costumes.head(look)
        if cut then return key, Clothing.labels.costume[cut] end
    end
    if (key == "foundation" or key == "briefs") and look.swim > 1 then
        return "suit", Clothing.labels.swim[look.swim]
    end
    for i = 3, #slot do
        local field = slot[i]
        local cut = look[field]
        if cut and cut ~= Ownership.empty(field) and not (field == "bra" and cut == 17) then
            return key, Clothing.labels[field][cut]
        end
    end
    return key
end

function Fitting.new(saved)
    local look = Pieces and Pieces.view(saved) or saved
    local self = setmetatable({saved=saved, look=look, hidden={}, slots={}}, Fitting)
    for i,slot in ipairs(slots) do
        local key, title = worn(look, slot)
        self.slots[i] = {name=slot[1], icon=slot[2], key=key, title=title}
    end
    return self
end

-- Rebuild from the original selection so restoring a layer never depends on click order.
function Fitting:selection()
    if not next(self.hidden) then return self.saved end
    local view = setmetatable({}, {__index=self.look})
    for _,slot in ipairs(slots) do
        if self.hidden[slot[2]] then
            for i = 3, #slot do
                local field = slot[i]
                view[field] = Ownership.empty(field)
            end
        end
    end
    if self.hidden.hat then view.mascotHead = 2 end
    if self.hidden.dress and view.mascotHead == 1 then
        local cut = Costumes.head(self.look)
        if cut then
            for choice, suit in pairs(Costumes.suits) do
                if suit == cut then view.mascotHead = choice end
            end
        end
    end
    if self.hidden.suit then view.swim = 1 end
    if self.hidden.briefs or self.hidden.suit then
        view.briefs, view.swimBottom, view.lower, view.lowerPrint = 1, 1, 5, 1
    end
    local bare = view.outfit == 8 and view.bra == 1 and (view.swimTop or 1) == 1
        and (view.vest or 1) == 1 and view.swim == 1
    if self.hidden.foundation or self.hidden.suit or bare then
        view.bra, view.swimTop, view.braColor, view.braPrint = 14, 1, 1, 1
    end
    return view
end

function Fitting:toggle(index)
    local slot = self.slots[index]
    if not slot or not slot.title then return false end
    self.hidden[slot.key] = not self.hidden[slot.key] or nil
    return true
end

return Fitting
