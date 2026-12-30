local Gizmo = require("games.linden.tattoos.gizmo")
local Inbox = require("games.linden.social.inbox")
local Layer = require("games.linden.tattoos.layer")
local Look = require("games.linden.character.look")
local Mouse = require("tests.tattoo_camera")
local Pick = require("games.linden.tattoos.pick")
local Studio = require("games.linden.tattoos.editor")
local Wardrobe = require("games.linden.character.wardrobe")
local ready = require("tests.ink_ready")

-- One scripted input frame. Everything not named is released.
local function with(state, action)
    local original = input
    input = setmetatable({
        position = function() return state.x or 0, state.y or 0 end,
        pressed = function(k) return state.pressed == k end,
        down = function(k) return state.down == k or state.pressed == k or k == key.shift and state.shift == true end,
        clicked = function(b) return state.clicked == b end,
        mouse = function(b) return state.mouse == b end,
        wheel = function() return state.wheel or 0 end,
    }, {__index=original})
    action()
    input = original
end

local function send(studio, state)
    with(state, function() studio:control() end)
    studio.hovered = nil
end

local function tap(studio, code, shift)
    send(studio, {pressed=code, shift=shift})
    send(studio, {})
end

local function anchor(studio, design)
    return assert(Gizmo.project(studio.editor.preview, design or studio.design))
end

return function(editor, capture, body)
    local original, saved = editor.studio, editor.draft
    local figure = Look.neutral()
    figure.body, figure.skin, figure.hair = body, body == 1 and 2 or 5, 9
    figure.outfit, figure.trousers, figure.shoes = 8, 8, 4
    figure.bra, figure.briefs, figure.socks = 4, 5, 4
    editor.draft = figure
    local studio = Studio.new(editor, body, {base="", count=0})
    local view = editor.preview
    editor.studio, view.player.ink = studio, studio.original
    local function render(tag) capture("schablonen-" .. tag) end
    -- Show handles and highlights as the player sees them with the pointer at x, y.
    local function hover(tag, x, y, down)
        with({x=x, y=y, mouse=down}, function()
            studio:control()
            render(tag)
        end)
        studio.hovered = nil
    end
    local function drag(x, y, tx, ty, tag)
        send(studio, {x=x, y=y, clicked=0, mouse=0})
        for i = 1, 4 do send(studio, {x=x+(tx-x)*i/4, y=y+(ty-y)*i/4, mouse=0}) end
        if tag then hover(tag, tx, ty, 0) end
        send(studio, {x=tx, y=ty})
        render("frame")
    end
    local function handle(kind)
        local at = anchor(studio)
        local _, list = with, {}
        send(studio, {x=at.x, y=at.y, clicked=0, mouse=0})
        assert(studio.grip and studio.grip.kind == "move")
        send(studio, {x=at.x, y=at.y})
        for _, item in ipairs(Gizmo.handles(studio).list) do list[item.kind] = item end
        return list[kind], at
    end

    window.resize(1200, 790)
    studio:focus(25)
    studio:wear(true)
    render("leer")

    -- Visible anchors project back to the pixel which picked them. Only folded texture on the torso may differ.
    local worst, hits, folds = 0, 0, 0
    for x = 120, 600, 24 do
        for y = 130, 640, 24 do
            local face, u, v = Pick.at(view, x, y)
            if face then
                local at = assert(Pick.project(view, face, u, v))
                local off = math.max(math.abs(at.x-x), math.abs(at.y-y))
                hits, worst = hits+1, math.max(worst, off)
                if off > 1.5 then folds = folds+1 end
            end
        end
    end
    print(("roundtrip %d anchors, %d in folds, worst %.1f px"):format(hits, folds, worst))
    assert(hits > 100 and folds <= hits*0.04 and worst < 20)

    -- Build a sleeve of three with a click, a shift click and the new stencil key.
    studio:edit("motif", 321)
    studio:edit("size", 190)
    Mouse.click(studio, 360, 380)
    local face = studio.design
    assert(#studio.stencils == 1 and studio:placed() == 1)
    tap(studio, string.byte("N"))
    tap(studio, string.byte("N"))
    assert(#studio.stencils == 2 and studio:placed() == 1 and not studio.layer and studio.data == Layer.encode(face))
    studio:edit("motif", 341)
    studio:edit("wrap", true)
    render("frame")
    Mouse.click(studio, 360, 545)
    assert(studio:placed() == 2 and studio.stencils[1] == face and studio.design.wrap)
    render("frame")
    send(studio, {x=372, y=240, clicked=0, mouse=0, shift=true})
    send(studio, {x=372, y=240, shift=true})
    assert(#studio.stencils == 3 and studio:placed() == 3)
    studio:edit("motif", 370)
    studio:edit("dye", 5)
    render("drei")
    assert(studio.data == Layer.encode(studio.stencils[1])..Layer.encode(studio.stencils[2])..Layer.encode(studio.stencils[3]))

    -- A numbered pin selects its stencil. The centre handle then drags it, one undo step per drag.
    local pin = anchor(studio, face)
    hover("griffe-stift", pin.x, pin.y)
    send(studio, {x=pin.x, y=pin.y, clicked=0, mouse=0})
    send(studio, {x=pin.x, y=pin.y})
    assert(studio.design == studio.stencils[1] and not studio.grip)
    render("frame")
    local before, steps = studio.data, #studio.history
    local centre = anchor(studio)
    drag(centre.x, centre.y, centre.x+22, centre.y+26, "griffe-schieben")
    local moved = anchor(studio)
    assert(math.abs(moved.x-centre.x-22) < 3 and math.abs(moved.y-centre.y-26) < 3 and #studio.history == steps+1)
    local item = handle("x")
    drag(item.x, item.y, item.x-20, item.y+60)
    local level = anchor(studio)
    assert(math.abs(level.y-moved.y) < 3 and math.abs(level.x-moved.x+20) < 3)
    item = handle("y")
    drag(item.x, item.y, item.x+50, item.y-24)
    assert(math.abs(anchor(studio).x-level.x) < 3 and math.abs(anchor(studio).y-level.y+24) < 3)
    item, centre = handle("angle")
    local radius = centre.y-item.y
    drag(item.x, item.y, centre.x+radius*math.sin(math.rad(30)), centre.y-radius*math.cos(math.rad(30)), "griffe-drehen")
    assert(math.abs(studio.design.angle-30) <= 1, studio.design.angle)
    item, centre = handle("size")
    local size = studio.design.size
    drag(item.x, item.y, centre.x+(item.x-centre.x)*1.2, centre.y+(item.y-centre.y)*1.2, "griffe-groesse")
    assert(math.abs(studio.design.size-size*1.2) <= 2 and #studio.history == steps+5)
    for i = 1, 5 do studio:undo() end
    assert(studio.data == before and #studio.history == steps and studio.active == 1)

    -- Fine steps with the keys, then walk around the arm. The figure turns to keep the stencil in front.
    render("frame")
    centre = anchor(studio)
    tap(studio, string.byte("W"))
    assert(#studio.history == steps+1 and studio.data ~= before)
    assert(math.abs(anchor(studio).y-centre.y+centre.scale) < 0.6)
    studio:undo()
    tap(studio, string.byte("R"))
    assert(studio.design.angle == 1)
    tap(studio, string.byte("R"), true)
    assert(studio.design.angle == 0)
    local yaw = view.player.yaw
    render("frame")
    for i = 1, 45 do
        tap(studio, string.byte("D"), true)
        render("frame")
        local at = anchor(studio)
        assert(at.x > 80 and at.x < studio:layout().stage-80 and at.facing > 0.1, i)
    end
    assert(math.abs(view.player.yaw-yaw) > 0.8 and anchor(studio).facing > 0.3)
    hover("griffe-herum", 200, 200)
    while #studio.history > steps do studio:undo() end
    assert(studio.data == before)

    -- Reorder and balance in the list. The first row is the top layer.
    studio:focus(25)
    render("frame")
    tap(studio, string.byte("L"))
    assert(studio.listing)
    local l = studio:layout()
    assert(#l.stencils == 3 and l.stencils[1].index == 3 and not l.browse)
    Mouse.press(studio, l.stencils[3].up)
    assert(studio.active == 2 and studio.design.motif == 321 and studio.stencils[1].motif == 341)
    tap(studio, key.up, true)
    assert(studio.active == 3)
    render("ebenen")
    for i, share in ipairs({1, 11/19, 5/19}) do
        local bar = l.stencils[i].bar
        send(studio, {x=bar.x+bar.w*share-0.01, y=bar.cy, clicked=0, mouse=0})
        send(studio, {})
    end
    Mouse.press(studio, l.colors[2])
    assert(studio.active == 1 and studio.stencils[1].dye == 2 and studio.stencils[2].dye == 5)
    local strengths = {}
    for i, design in ipairs(studio.stencils) do strengths[i] = design.strength end
    assert(strengths[3] == 100 and strengths[2] == 60 and strengths[1] == 30)
    render("staerken")
    steps = #studio.history
    local bar = l.balance.bar
    send(studio, {x=bar.x+bar.w-0.01, y=bar.cy, clicked=0, mouse=0})
    send(studio, {x=bar.x+bar.w*0.8, y=bar.cy, mouse=0})
    send(studio, {x=bar.x+bar.w*0.79, y=bar.cy, mouse=0})
    send(studio, {})
    for i, design in ipairs(studio.stencils) do assert(design.strength == strengths[i]-20 or design.strength == 5, i) end
    assert(#studio.history == steps+1)
    studio:undo()
    for i, design in ipairs(studio.stencils) do assert(design.strength == strengths[i]) end
    -- Drag the lowest row to the top.
    send(studio, {x=l.stencils[3].area.x+60, y=l.stencils[3].area.cy, clicked=0, mouse=0})
    send(studio, {x=l.stencils[2].area.x+60, y=l.stencils[2].area.cy, mouse=0})
    send(studio, {x=l.stencils[1].area.x+60, y=l.stencils[1].area.cy, mouse=0})
    send(studio, {})
    assert(studio.active == 3 and studio.design.motif == 341 and #studio.history == steps+1)
    studio:undo()
    window.resize(560, 420)
    hover("ebenen-klein", 110, 200)
    window.resize(1200, 790)

    -- A stored copy looks like the pending stack, and nothing is sent before confirmation.
    render("entwurf")
    local pending, inbox = view.player.ink, Inbox.new()
    inbox:receive(("inkp 1 1 0 %d %08x  %s"):format(studio:placed(), Layer.check(Layer.initial, studio.data), studio.data))
    view.player.ink = ready(inbox, 1)
    render("gespeichert")
    view.player.ink = pending
    tap(studio, key.delete)
    assert(#studio.stencils == 2 and studio:placed() == 2)
    studio:undo()

    -- Fill the visit, then measure a drag with every other stencil below it.
    render("frame")
    while #studio.stencils < Studio.limit do
        local n = #studio.stencils
        studio:select(n)
        send(studio, {pressed=string.byte("N")})
        studio:edit("motif", 321+n*2)
        studio:edit("size", 90)
        assert(studio:place(330+n%5*14, 250+n*13), n)
    end
    tap(studio, string.byte("N"))
    assert(#studio.stencils == 24 and editor.error)
    editor.error = nil
    hover("voll", 200, 200)
    local at, total, slowest = anchor(studio), 0, 0
    for i = 1, 30 do
        local start = clock.now()
        assert(studio:place(at.x+i%7, at.y-i, true))
        local spent = clock.now()-start
        total, slowest = total+spent, math.max(slowest, spent)
    end
    -- Rebuild the skin textures as the next frame does after each step of a drag.
    render("frame")
    local start
    local skin = 0
    for i = 1, 10 do
        studio:place(at.x-i, at.y, true)
        start = clock.now()
        Wardrobe.fit(view.avatar.look, view.player.ink)
        skin = skin+clock.now()-start
    end
    print(("24 stencils: move %.1f ms, slowest %.1f ms, new skin textures %.1f ms per frame"):format(
        total/30*1000, slowest*1000, skin*100))
    assert(total/30 < 0.02 and skin/10 < 0.06)
    studio.hovered = true
    with({x=300, y=300}, function()
        start = clock.now()
        for i = 1, 100 do Gizmo.draw(studio, editor.fonts, 0xffffff, function() end) end
    end)
    print(("24 stencils: handles %.2f ms per frame"):format((clock.now()-start)*10))
    studio.hovered = nil

    -- Leaving asks once while more than one stencil is pending.
    tap(studio, key.escape)
    assert(editor.studio == studio and editor.error and studio:placed() == 24)
    studio:save()
    assert(editor.pending and studio.send and #studio.data == 24*Layer.bytes and Layer.page(studio.data, body))
    editor.pending, studio.send = nil, nil
    editor.studio, editor.draft = original, saved
    view.player.ink = original.original
    original:focus(11)
    print("PASS stencils | placed, moved, turned, scaled, reordered and balanced on body", body)
end
