local Levels = require("games.linden.levels")
local Own = require("games.linden.jobs.own")
local Panel = require("games.linden.ui.panel")
local Site = require("games.linden.klint.hospital.site")

-- At a staff door of the clinic. The server decides who passes, this only tells what to expect.
return function(view,fonts)
    local p = view.me
    if not p or not view.world or p.state.floor~=Site.top or not Site.inside(p.x,p.z) then return end
    local door = Levels.view(view.world,p.state.floor):nearDoor(p,1.6)
    if not door or door.access~="clinic" or view.world.open[door.id] then return end
    local staff = Own.find(view.inbox, function(job) return job.base==2 and job.rights.doors end)
    local text = staff and "E    ·    Öffnen" or "Verschlossen   ·   Nur das Klinikpersonal kann öffnen"
    local w,h = window.size()
    local width = math.min(w-24,fonts.bold:width(text,15,0)+36)
    overlay.rect((w-width)/2,h-68,width,38,10,0xe0122028)
    Panel.label(fonts.bold,text,w/2,h-49,15,0xf5c777,width-16,"center")
end
