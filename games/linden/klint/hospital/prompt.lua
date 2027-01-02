local Levels = require("games.linden.levels")
local Own = require("games.linden.jobs.own")
local Panel = require("games.linden.ui.panel")
local Site = require("games.linden.klint.hospital.site")
local Townhall = require("games.linden.klint.townhall.site")
local owners = {clinic="Klinikpersonal",townhall="Serverteam"}

local function near(p)
    local floor = p.state.floor
    return floor==Site.top and Site.inside(p.x,p.z) or floor==1 and Townhall.inside(p.x,p.z)
end

local function staff(view,access)
    local inbox = view.inbox
    if access=="townhall" then return inbox and inbox.marks end
    return Own.find(inbox, function(job) return job.base==2 and job.rights.doors end)
end

-- At a staff door of the clinic or the Old Town Hall. The server decides who passes, this only tells what to expect.
return function(view,fonts)
    local p = view.me
    if not p or not view.world or not near(p) then return end
    local door = Levels.view(view.world,p.state.floor):nearDoor(p,1.6)
    if not door or not owners[door.access] or view.world.open[door.id] then return end
    local text = staff(view,door.access) and "E    ·    Öffnen"
        or "Verschlossen   ·   Nur das "..owners[door.access].." kann öffnen"
    local w,h = window.size()
    local width = math.min(w-24,fonts.bold:width(text,15,0)+36)
    overlay.rect((w-width)/2,h-68,width,38,10,0xe0122028)
    Panel.label(fonts.bold,text,w/2,h-49,15,0xf5c777,width-16,"center")
end
