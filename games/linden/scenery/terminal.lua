local Terminal = {}
local teal, frame, dark, brass = 0x125052, 0x236b6c, 0x122e35, 0xe7b266
local ivory, aqua = 0x01ffe9b7, 0x018fecd8

-- Build once with the pavement. The display and key lights need no local lamp.
function Terminal.draw(g, cell, detail)
    local t = cell.terminal
    local x, z = t.x - cell.x, t.z - cell.z
    local function box(u, v, w, width, height, depth, color)
        g:box(x + u, t.y + v, z + w, width, height, depth, color)
    end
    box(0, .005, .04, 1.04, .072, .90, 0xb5b6ab)
    box(0, .10, 0, .96, .14, .72, dark)
    box(0, 1.10, -.05, .90, 1.86, .58, teal)
    box(0, 2.04, 0, .99, .16, .80, frame)
    if detail > 1 then return end
    box(0, 1.82, .26, .91, .27, .08, dark)
    box(0, 1.97, .391, .99, .04, .035, brass)
    box(0, 1.40, .25, .79, .53, .06, frame)
    box(-.085, 1.40, .29, .50, .36, .05, dark)
    box(-.085, 1.40, .319, .44, .30, .012, 0x01257581)
    box(0, 1.05, .29, .79, .105, .29, frame)
    box(0, .79, .246, .54, .125, .04, dark)
    box(0, .81, .267, .39, .012, .012, aqua)
    if detail > 0 then return end
    for _, side in ipairs({-1, 1}) do
        box(.39 * side, 1.39, .33, .045, .58, .205, teal)
        box(.383 * side, .58, .244, .012, .68, .01, brass)
    end
    box(.269, 1.40, .295, .155, .09, .04, dark)
    box(.269, 1.40, .318, .114, .014, .012, aqua)
    box(0, .73, .292, .55, .035, .11, frame)
    box(-.085, 1.106, .355, .25, .014, .118, dark)
    for i = 0, 3 do
        for j = 0, 2 do
            local color = i == 3 and ({0xc65a48, brass, aqua})[j+1] or 0xc3d2c9
            box(i*.053 - .165, 1.118, .32 + .035*j, .042, .014, .026, color)
        end
    end
    -- A lighthouse and two light beams above the waterline.
    box(-.085, 1.38, .331, .059, .113, .01, ivory)
    box(-.085, 1.435, .332, .078, .02, .014, brass)
    box(-.085, 1.47, .331, .048, .05, .01, aqua)
    box(-.085, 1.5, .331, .067, .014, .01, ivory)
    for _, side in ipairs({-1, 1}) do box(-.085 + side * .11, 1.47, .33, .112, .009, .01, aqua) end
    box(-.085, 1.32, .331, .368, .014, .01, aqua)
    box(-.085, 1.29, .331, .26, .008, .01, aqua)
end

function Terminal.label(fonts, t)
    fonts.bold:sign("INSELBANK", t.x, t.y + 1.82, t.z + .31, .128, 0, 0xffebc7, .015)
    fonts.body:sign("I > B", t.x + .265, t.y + 1.535, t.z + .292, .062, 0, 0xffebc7, .01)
end

return Terminal
