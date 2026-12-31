-- Pages that lie on top of each other, for apps that work with answers of the server. An app keeps a context:
--   pages, page     the stack and its top          store    the part of the inbox with `answers` and `reply`
--   hud             where messages are sent to      prefix   the word before every message of the app
local Stack = {}

-- Show a page with fresh answers, since others may have changed something meanwhile.
local function turn(c)
    c.hud.scroll, c.page, c.store.answers = 0, c.pages[#c.pages], {}
end

function Stack.go(c, page)
    c.pages[#c.pages + 1] = page
    turn(c)
end

-- Begin again with one page.
function Stack.open(c, page)
    c.pages = {page}
    turn(c)
end

-- Returns false on the first page.
function Stack.back(c)
    if #c.pages < 2 then return false end
    table.remove(c.pages)
    turn(c)
    return true
end

-- Ask once and keep the answer until a change makes it old. Meanwhile the page shows the old one. An answer that got
-- lost is asked for again.
function Stack.fetch(c, place)
    local answers, now = c.store.answers, clock.now()
    c.page.kept, c.asked = c.page.kept or {}, c.asked or {}
    if answers[place] then c.page.kept[place] = answers[place]
    else
        local last = c.asked[place]
        if now - (c.askedAt or -9) >= 0.2 and (not last or last.answers ~= answers or now - last.at >= 3) then
            c.asked[place], c.askedAt = {answers = answers, at = now}, now
            c.hud:send(c.prefix .. " " .. place)
        end
    end
    return c.page.kept[place]
end

-- A short answer of the server, in the free part of the header.
function Stack.toast(ui, c, done, colors)
    local reply = c.store.reply
    if not reply or clock.now() - reply.at > 4 then return end
    local text = reply.reason or done
    local w = math.min(ui.w - 270, ui.fonts.bold:width(text, 16, 0) + 32)
    overlay.rect(ui.w - 64 - w, 40, w, 34, 11, colors.color)
    ui:text(text, ui.w - 64 - w / 2, 57, 16, reply.reason and 0xff9aae or colors.ink, w - 20, "center", "bold")
end

return Stack
