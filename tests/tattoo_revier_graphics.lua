local Mouse = require("tests.tattoo_camera")

-- Fade each stamp in place. Cycle all pigments on the last code in the fifth bank.
local function inspect(studio, render, id)
    local panel, original = studio:layout(), studio.layer
    Mouse.press(studio, panel.controls[5], 9/19)
    assert(studio.design.strength == 50)
    render("half-" .. id)
    studio:undo()
    assert(studio.layer == original)
    if id ~= 320 then return end
    for dye, button in ipairs(panel.colors) do
        Mouse.press(studio, button)
        assert(studio.design.dye == dye)
        render("dye-" .. dye)
    end
    studio:undo()
    assert(studio.layer == original)
end

return {
    key = "revier", first = 309, adjust = 309, inspect = inspect,
    regions = {25, 38, 39, 29, 17, 41, 26, 16, 37, 40, 35, 18},
    pan = {[17]=112, [18]=-112, [29]=-9, [37]=12, [38]=9, [39]=-22, [40]=22, [41]=-10},
}
