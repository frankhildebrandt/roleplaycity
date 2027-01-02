local Ranks = require("games.linden.duty.ranks")
local Actions = require("games.linden.economy.actions")
local Catalog = require("games.linden.closet.catalog")
local Closet = require("games.linden.closet")
local Commission = require("games.linden.closet.commission")
local Flows = require("games.linden.treasury.flows")
local Sets = require("games.linden.closet.sets")
local venue = require("games.linden.character.venues")
local Purchase = {}

local function labelled(article)
    return {content = article.content, maker = article.maker, name = article.name}
end

-- A set brings only the parts the closet still lacks.
local function outfit(set, closet)
    local missing, price = Sets.quote(set, closet)
    local pieces = {}
    for i, article in ipairs(missing) do pieces[i] = labelled(article) end
    return pieces, price
end

-- Name the pieces on order and their price. The player has to stand where they are sold or sewn.
local function order(service, site, verb, subject, closet)
    if verb == "buy" and service == "shop" then
        local set = Sets.sold(site.id, subject)
        if set then return outfit(set, closet) end
        local article = Catalog.sold(site.id, subject, clock.unix())
        if article then return {labelled(article)}, article.price end
    elseif verb == "sew" and service == "tailor" then
        local piece, price = Commission.read(site.maker, subject)
        return piece and {piece}, price
    end
end

-- Hand over the pieces and the balance in one save. The revision in front of the request makes a repeat harmless,
-- and the quoted price protects the player from paying more than the shop showed.
function Purchase.request(sim, player, action, draft, commit)
    local verb, payment, quote, subject = action:match("^(%a+) (%a+) (%d+) (.+)$")
    if payment ~= "cash" and payment ~= "bank" then return "invalid" end
    if Actions.busy(player) or Ranks.uniform(player.state.duty) then return "busy" end
    local service, site = venue(player)
    if service ~= "shop" and service ~= "tailor" then return "far" end
    local pieces, price = order(service, site, verb, subject, player.closet)
    if not pieces then return "invalid" end
    if #pieces == 0 then return "owned" end
    if quote ~= tostring(price) then return "changed" end
    if #pieces == 1 and Closet.has(player.closet, pieces[1]) then return "owned" end
    if #player.closet + #pieces > Closet.limit then return "full" end
    if draft[payment] < price then return "funds" end
    local before = player.closet
    player.closet = Closet.with(before, unpack(pieces))
    Flows.change(draft, payment, -price, "clothes")
    if commit(sim, player, draft) then return "dressed" end
    player.closet = before
    return "error"
end

-- Groceries are bought by name first. Only clothes quote their price right after the means of payment.
function Purchase.handles(action)
    return action:match("^buy %a+ %d+ ") ~= nil or action:match("^sew ") ~= nil
end

return Purchase
