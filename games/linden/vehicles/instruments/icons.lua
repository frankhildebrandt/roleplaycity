local Icons = {}
local ink = 0x11232a

function Icons.pump(c)
    overlay.rect(-9, -10, 13, 19, 2, c)
    overlay.rect(-7, -8, 9, 6, 1, ink)
    overlay.rect(-11, 8, 17, 2, 1, c)
    overlay.line(3, 0, 6, 0, 2, c)
    overlay.line(6, 0, 6, 5, 2, c)
    overlay.arc(8, 5, 3, 2, 0, 180, c)
    overlay.line(10, -5, 10, 5, 2, c)
    overlay.line(6, -9, 10, -5, 2, c)
    overlay.circle(9, -5, 2, c)
end

function Icons.battery(c)
    overlay.rect(-11, -7, 20, 14, 2, c)
    overlay.rect(10, -3, 2, 6, 1, c)
    overlay.triangle(1, -6, -6, 1, -1, 1, ink)
    overlay.triangle(-3, 6, 4, -1, -1, -1, ink)
end

function Icons.wrench(c)
    overlay.line(-7, 7, 4, -4, 5, c)
    overlay.circle(-6.5, 6.5, 3.5, c)
    overlay.circle(-6.5, 6.5, 1.3, ink)
    overlay.arc(4, -4, 6, 3, -10, 280, c)
end

function Icons.warning(c)
    overlay.triangle(-10, 8, 0, -10, 10, 8, c)
    overlay.rect(-1.2, -4, 2.4, 6, 1, ink)
    overlay.circle(0, 5, 1.3, ink)
end

return Icons
