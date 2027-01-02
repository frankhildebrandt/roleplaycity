local Icons = {}
local circle, line, rect, arc, tri = overlay.circle, overlay.line, overlay.rect, overlay.arc, overlay.triangle
local shapes = {}

function shapes.contacts(c)
    circle(0, -6, 5.7, c)
    arc(0, 10, 10, 10, 180, 360, c)
    rect(-10, 9, 20, 3, 1.5, c)
end

function shapes.messages(c)
    rect(-13, -10, 26, 19, 8, c)
    tri(-8, 5, 2, 6, -9, 13, c)
end

-- Waves that leave a phone.
function shapes.airshare(c)
    circle(0, 5, 3.4, c)
    for r = 8, 20, 6 do arc(0, 5, r, 2.6, 215, 325, c) end
end

-- The bow of a packet boat under sail, with the fold of an envelope.
function shapes.mail(c)
    tri(-2, -14, -2, 3, -12, 3, c)
    tri(1, -14, 12, 3, 1, 3, c)
    tri(-15, 6, 15, 6, -9, 13, c)
    tri(15, 6, 9, 13, -9, 13, c)
end

function shapes.map(c)
    for i = 0, 2 do
        local x, y = -13 + i * 9, i % 2 == 0 and -8 or -12
        local top = i % 2 == 0 and -12 or -8
        tri(x, y, x + 7, top, x, y + 20, c)
        tri(x, y + 20, x + 7, top, x + 7, top + 20, c)
    end
end

function shapes.audio(c)
    for i, size in ipairs({4, 8, 13, 6, 10, 4}) do
        rect(i * 5 - 19, -size, 3, size * 2, 1.5, c)
    end
end

function shapes.speaker(c)
    rect(-13, -5, 7, 10, 1.5, c)
    tri(-9, 0, 1, 11, 1, -11, c)
    for r = 6, 11, 5 do arc(2, 0, r, 2.6, -48, 48, c) end
end

function shapes.help(c)
    arc(0, -5, 7.6, 3.8, 192, 446, c)
    rect(-1.9, 0, 3.8, 5.9, 1.9, c)
    circle(0, 10.5, 2.3, c)
end

function shapes.editor(c)
    arc(0, 0, 15, 2, 0, 360, c)
    arc(0, -1, 8, 2.5, 20, 160, c)
    for x = -5, 5, 10 do circle(x, -4, 1.7, c) end
end

function shapes.pin(c)
    arc(0, -4, 10, 5.5, 0, 360, c)
    tri(-8.1, 2, 8.1, 2, 0, 14, c)
end

function shapes.next(c)
    line(-5, -11, 6, 0, 3.2, c)
    line(6, 0, -5, 11, 3.2, c)
    circle(6, 0, 1.6, c)
end

function shapes.up(c)
    line(-10, 5, 0, -6, 3.2, c)
    line(0, -6, 10, 5, 3.2, c)
    circle(0, -6, 1.6, c)
end

function shapes.down(c)
    line(-10, -5, 0, 6, 3.2, c)
    line(0, 6, 10, -5, 3.2, c)
    circle(0, 6, 1.6, c)
end

function shapes.send(c)
    tri(-12, -12, 14, 0, -8, -2, c)
    tri(-12, 12, 14, 0, -8, 2, c)
end

function shapes.back(c)
    line(5, -11, -6, 0, 3.2, c)
    line(-6, 0, 5, 11, 3.2, c)
    circle(-6, 0, 1.6, c)
end

function shapes.close(c)
    line(-8, -8, 8, 8, 2.6, c)
    line(8, -8, -8, 8, 2.6, c)
end

function shapes.call(c)
    arc(10, -10, 22, 5.8, 87, 181, c)
    line(-12, -9, -6, -4, 7, c)
    line(9, 12, 4, 6, 7, c)
    circle(-10, -10, 4.1, c)
    circle(10, 10, 4.1, c)
end

function shapes.hang(c)
    arc(0, 15, 21, 6, 226, 314, c)
    for x = -11, 11, 22 do rect(x - 5, -3, 10, 9, 3, c) end
end

function shapes.mic(c)
    rect(-4.6, -13, 9.2, 16, 5, c)
    arc(0, -1, 10, 2.6, 0, 180, c)
    rect(-1.5, 8, 3, 5, 1, c)
end

function shapes.camera(c)
    rect(-14, -8, 28, 19, 4, c)
    rect(-6, -12, 12, 6, 2, c)
    circle(0, 1.5, 6.6, 0x263e40)
    circle(0, 1.5, 4, c)
end

function shapes.clock(c)
    arc(0, 0, 13.5, 2.8, 0, 360, c)
    line(0, 1, 0, -7.5, 2.6, c)
    line(0, 1, 5.5, 4, 2.6, c)
end

function shapes.cloud(c)
    circle(-6, 1, 6, c)
    circle(2, -3, 8, c)
    circle(9, 2, 5, c)
    rect(-11, 1, 25, 6.5, 3, c)
end

function shapes.sun(c)
    circle(0, 0, 6.6, c)
    for i = 0, 7 do
        local x, y = math.cos(i * math.pi / 4), math.sin(i * math.pi / 4)
        line(x * 9.4, y * 9.4, x * 13.4, y * 13.4, 2.4, c)
    end
end

function shapes.moon(c)
    for i = 0, 9 do
        local a = math.rad(70 + i * 24.5)
        circle(math.cos(a) * 7.6, math.sin(a) * 7.6, 1.6 + 2.5 * math.sin(math.pi * (i + 0.6) / 10.2), c)
    end
end

local function falling(draw)
    return function(c)
        overlay.push(0, -5, 0.86)
        shapes.cloud(c)
        overlay.pop()
        draw(c)
    end
end

shapes.rain = falling(function(c)
    for x = -7, 7, 7 do line(x + 1.5, 5, x - 1.5, 12, 2.2, c) end
end)

shapes.snow = falling(function(c)
    for x = -7, 7, 7 do circle(x, x == 0 and 11.5 or 7, 2, c) end
end)

shapes.storm = falling(function(c)
    tri(3, 2, -5, 9, 1, 9, c)
    tri(-1, 8, 5, 8, -3, 15, c)
end)

function shapes.fog(c)
    for i, width in ipairs({18, 26, 22, 14}) do rect(-width / 2 + (i % 2) * 2, i * 6 - 17, width, 2.8, 1.4, c) end
end

function shapes.calculator(c)
    rect(-10.5, -14, 21, 28, 3.5, c)
    rect(-7, -10.5, 14, 6, 1.4, 0x4a5162)
    for x = -5, 5, 5 do
        for y = 0, 10, 5 do circle(x, y, 1.6, 0x4a5162) end
    end
end

function shapes.look(c)
    arc(0, 0, 13, 2.4, 0, 360, c)
    for i = 0, 6 do rect(0, -10.5 + i * 3, math.sqrt(math.max(0, 110 - (i * 3 - 9)^2)), 3.2, 0, c) end
end

function shapes.rescue(c)
    rect(-3.6, -12, 7.2, 24, 2, c)
    rect(-12, -3.6, 24, 7.2, 2, c)
end

function shapes.heart(c)
    circle(-4.6, -3.4, 5.6, c)
    circle(4.6, -3.4, 5.6, c)
    tri(-9.6, -0.6, 9.6, -0.6, 0, 11.5, c)
end

-- A tank on the roof, the sign of Rooftalk.
function shapes.rooftalk(c)
    tri(-10, -6, 10, -6, 0, -14, c)
    rect(-8.5, -5, 17, 9.5, 1, c)
    for side = -1, 1, 2 do line(side * 6, 4, side * 8, 13, 2.2, c) end
    line(-6.5, 9, 6.5, 9, 1.8, c)
end

function shapes.mistcast(c)
    overlay.push(0, -5, 0.86)
    shapes.cloud(c)
    overlay.pop()
    rect(-13, 5, 20, 2.6, 1.3, c)
    rect(-7, 10, 20, 2.6, 1.3, c)
end

-- The stepped gable of Langford Trust.
function shapes.steps(c)
    for i = 0, 2 do rect(-13 + i * 9, 5 - i * 8.5, 7.6, 7.5 + i * 8.5, 0.8, c) end
end

-- The book spines of Marlow Books.
-- A bay with a car in it, seen from above.
function shapes.berth(c)
    line(-12, -12, -12, 12, 3.2, c)
    line(12, -12, 12, 12, 3.2, c)
    line(-12, -12, 12, -12, 3.2, c)
    rect(-6, -6, 12, 18, 4, c)
end

function shapes.spines(c)
    rect(-13, -10, 5.4, 22, 1, c)
    rect(-6.4, -13, 5.4, 25, 1, c)
    line(4, -9, 10.5, 9.5, 5.4, c)
end

-- A written page.
function shapes.note(c)
    rect(-10, -13, 20, 26, 3, c)
    for y = -7, 5, 4 do rect(-6, y, y < 5 and 12 or 7, 1.8, 0.8, 0x50000000) end
end

-- A house with an open door.
function shapes.house(c)
    line(-13, -1, 0, -12, 3.4, c)
    line(0, -12, 13, -1, 3.4, c)
    rect(-9, -2, 5, 14, 1, c)
    rect(4, -2, 5, 14, 1, c)
    rect(-9, -4, 18, 4.5, 1, c)
end

function shapes.folder(c)
    rect(-13, -10, 12, 8, 2, c)
    rect(-13, -7, 26, 18, 2.5, c)
end

function shapes.eye(c)
    arc(0, 9, 15, 2.6, 215, 325, c)
    arc(0, -9, 15, 2.6, 35, 145, c)
    circle(0, 0, 4.4, c)
end

-- A sealed bag with a label.
function shapes.bag(c)
    rect(-10, -13, 20, 4.5, 1.5, c)
    rect(-12, -6.5, 24, 19, 2.5, c)
    rect(-7, -2, 14, 8, 1, 0x60000000)
end

function shapes.lock(c)
    arc(0, -4, 7, 2.6, 180, 360, c)
    rect(-10, -3, 20, 15, 3, c)
end

function shapes.unit(c)
    rect(-11, -12, 22, 15, 3, c)
    tri(-11, 1, 11, 1, 0, 14, c)
end

function shapes.list(c)
    for y = -9, 9, 9 do
        circle(-10, y, 2.2, c)
        rect(-5, y - 1.5, 17, 3, 1, c)
    end
end

function shapes.coin(c)
    arc(0, 0, 14, 2.2, 0, 360, c)
    arc(1.5, 0, 7, 2.4, 45, 315, c)
    for y = -3, 1.4, 4.4 do rect(-8, y, 9, 1.8, 0.6, c) end
end

-- A file with the three spines of Rookfold Press.
function shapes.files(c)
    rect(-14, -11, 13, 8, 2, c)
    rect(-14, -8, 28, 20, 2.5, c)
    for x = -8, 4, 6 do rect(x, -4, 3.6, 12, 0.8, 0x1e3032) end
end

-- The radio pulse of Fordham.
function shapes.fordham(c)
    local heights = {0, 0, -11, 11, -5, 0, 0}
    for i = 1, #heights - 1 do line(i * 4.4 - 17.6, heights[i], i * 4.4 - 13.2, heights[i + 1], 2.4, c) end
end

-- A folded newspaper in the colours of the Ledger.
function shapes.ledger(c)
    rect(-13, -11, 26, 22, 2, c)
    rect(-10, -8, 20, 4.5, 0.6, 0x462e32)
    rect(-10, -1, 8.5, 9, 0.6, 0x9b7f68)
    for y = -1, 7, 3.6 do rect(1, y, 9, 1.6, 0.6, 0x462e32) end
end

-- The three slanted stripes of Tiefgang 12.
function shapes.tuning(c)
    for i = -1, 1 do
        local x = i * 9
        local color = i == 1 and 0xff5478 or c
        tri(x - 6, 12, x - 0.5, 12, x + 6, -12, color)
        tri(x - 6, 12, x + 0.5, -12, x + 6, -12, color)
    end
end

-- A briefcase.
function shapes.jobs(c)
    arc(0, -7, 6, 2.6, 180, 360, c)
    rect(-14, -7, 28, 19, 3.5, c)
    rect(-14, 1, 28, 1.8, 0, 0x50000000)
    rect(-2.5, -1, 5, 5.6, 1.2, 0x90000000)
end

local function tile(c)
    for x = -12, 2, 14 do
        for y = -12, 2, 14 do rect(x, y, 10, 10, 3, c) end
    end
end

function Icons.draw(name, x, y, size, color)
    overlay.push(x, y, size / 32)
    local draw = shapes[name] or tile
    draw(color)
    overlay.pop()
end

function Icons.round(ui, id, icon, x, y, r, color, ink)
    local hover = ui:area(id, x - r - 2, y - r - 2, r * 2 + 4, r * 2 + 4)
    circle(x, y, r, color)
    if hover then circle(x, y, r, 0x22ffffff) end
    Icons.draw(icon, x, y, r * 1.14, ink or 0xffffff)
end

function Icons.badge(ui, count, x, y)
    if count <= 0 then return end
    circle(x, y, 11.5, 0xe55043)
    ui:text(count > 99 and "99+" or tostring(count), x, y, 15, 0xffffff, 18, "center", "bold")
end

return Icons
