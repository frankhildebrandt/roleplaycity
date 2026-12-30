local Actions = require("games.linden.economy.actions")
local Catalog = require("games.linden.closet.catalog")
local Closet = require("games.linden.closet")
local Commission = require("games.linden.closet.commission")
local venue = require("games.linden.character.venues")
local Purchase = {}

-- Name the piece on order and its price. The player has to stand where it is sold or sewn.
local function order(service, site, verb, subject)
    if verb == "buy" and service == "shop" then
        local article = Catalog.sold(site.id, subject, clock.unix())
        if article then return {content = article.content, maker = article.maker, name = article.name}, article.price end
    elseif verb == "sew" and service == "tailor" then
        return Commission.read(site.maker, subject)
    end
end

-- Hand over the piece and the balance in one save. The revision in front of the request makes a repeat harmless,
-- and the quoted price protects the player from paying more than the shop showed.
function Purchase.request(sim, player, action, draft, commit)
    local verb, payment, quote, subject = action:match("^(%a+) (%a+) (%d+) (.+)$")
    if payment ~= "cash" and payment ~= "bank" then return "invalid" end
    if Actions.busy(player) or player.state.duty then return "busy" end
    local service, site = venue(player)
    if service ~= "shop" and service ~= "tailor" then return "far" end
    local piece, price = order(service, site, verb, subject)
    if not piece then return "invalid" end
    if quote ~= tostring(price) then return "changed" end
    if Closet.has(player.closet, piece) then return "owned" end
    if #player.closet >= Closet.limit then return "full" end
    if draft[payment] < price then return "funds" end
    local before = player.closet
    draft[payment], player.closet = draft[payment] - price, Closet.with(before, piece)
    if commit(sim, player, draft) then return "dressed" end
    player.closet = before
    return "error"
end

-- Groceries are bought by name first. Only clothes quote their price right after the means of payment.
function Purchase.handles(action)
    return action:match("^buy %a+ %d+ ") ~= nil or action:match("^sew ") ~= nil
end

return Purchase
