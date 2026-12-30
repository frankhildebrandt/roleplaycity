-- Force distance without changing projection, animation phase or body. Include both shadow and colour.
local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Studio = require("tests.studio")

return function(renderer)
    assert(Avatar.prepare, "Enable RPC_CROP_PILOT")
    local draw = Avatar.draw
    function Avatar:draw(target, p, time)
        local start = clock.now()
        for _, part in ipairs(self.parts) do
            while not part.mesh:lodReady() do assert(clock.now() - start < 5) end
        end
        self.lodId, self.referenceLod = p.lodId, p.referenceLod
        draw(self, target, p, time, p.metres)
    end
    local function sheet(name, distances, portrait, id)
        Studio.sheet(renderer, "lod-" .. name, #distances, 2, function(p, i)
            local look = Look.neutral()
            look.body, look.top, look.outfit, look.trousers, look.bottom = i <= #distances and 1 or 2, 278, 8, 8, 60
            look.forearmsHair, look.forearmsHairLength, look.lashes = 4, 3, 4
            p.id, p.state.look, p.state.walk = 1, Look.encode(look), 1
            p.metres = distances[(i - 1) % #distances + 1]
            if name == "comparison" then
                p.lodId, p.referenceLod = id, i % 2 == 1
                return 5, look.body == 1 and 1.37 or 1.26, 1
            end
            if id then
                p.lodId, p.speed, p.lead = id, 7.6, 60 + (i - 1) % #distances * 3
                return 6, 1.24, 1 + (p.lead - 60) / 60
            end
            if portrait then return Studio.portrait(p, look, 2) end
            return 5, look.body == 1 and 1.37 or 1.26, 1
        end)
    end
    sheet("cloth", {26, 27.25, 28.5, 29.75, 31})
    sheet("geometry", {31, 31.75, 32.5, 33.25, 34})
    sheet("lashes", {5, 5.75, 6.5, 7.25, 8}, true)
    sheet("skin", {24, 27.5, 29, 30, 31})
    -- Sample early and late head transitions about every three sprint frames.
    sheet("early", {15, 15.38, 15.76, 16.14, 16.52}, false, 34)
    sheet("late", {19.46, 19.84, 20.22, 20.60, 20.98}, false, 55)
    sheet("comparison", {20, 20, 25, 25, 35, 35}, false, 34)
    Avatar.draw = draw
    print("PASS LOD fades | both rigs, fixed camera")
end
