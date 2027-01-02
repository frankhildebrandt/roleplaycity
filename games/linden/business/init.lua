local Accounts = require("games.linden.accounts")
local City = require("games.linden.treasury.city")
local Record = require("games.linden.accounts.record")
local Shift = require("games.linden.jobs.shift")
local Shops = require("games.linden.business.shops")
local Tax = require("games.linden.treasury.tax")
-- Jobs that run as a business. Everything such a job owns lies in its account, so each booking is one write: money, pieces
-- in the store, open bills and the wages it owes.
local Companies = {}
Companies.__index = Companies

-- The number of a job can come back after its database got lost. Then its old account must not fall to a new one.
function Companies.new(accounts, sim)
    local self = setmetatable({accounts = accounts, sim = sim, jobs = sim.world.jobs, booked = {}}, Companies)
    self.jobs.claimed = function(id) return self:of({id = id}) ~= nil end
    return self
end

-- Whether the account of a job can be read. Until then nobody knows what the job owns.
function Companies:readable(job)
    return self.accounts:open(Accounts.key(job)) ~= nil
end

-- The account of a job, if it runs as a business.
function Companies:of(job)
    local account = self.accounts:open(Accounts.key(job))
    return account and account.company and account or nil
end

-- Change the account of a business, with a player together with the draft of the own economy. See Accounts:book.
function Companies:book(job, change, player, draft)
    local reason = self.accounts:book(Accounts.key(job), change, player, draft)
    if not reason then self.booked[job.id] = true end
    return reason
end

-- Book what a customer pays from a draft, together with the share of the city. `change` does the rest of the deal in the
-- account, and `sale` has cents, by and purpose. Fractions of a cent stay with the business. Returns why it failed.
function Companies:sell(job, sale, change, player, draft)
    local tax = math.floor(sale.cents * Tax.sales / 100)
    local changes = {{Accounts.key(job), function(account)
        return change(account) or Record.post(account, sale.cents, sale.by, sale.purpose)
            or tax > 0 and Record.post(account, -tax, sale.by, ("Abgabe an die Stadt: %d %%"):format(Tax.sales)) or nil
    end}}
    if tax > 0 then
        changes[2] = {City.key, function(account)
            return Record.post(account, tax, {figure = sale.by.figure, name = job.name}, "Abgabe auf einen Verkauf")
        end}
    end
    local reason = self.accounts:combine(changes, player, draft)
    if not reason then self.booked[job.id] = true end
    return reason
end

-- Strike what a business still owes somebody, see Accounts:forfeit.
function Companies:forfeit(job, owner, by, purpose)
    self.accounts:forfeit(Accounts.key(job), owner, by, purpose)
    self.booked[job.id] = true
end

-- Move money from one business to another.
function Companies:transfer(from, out, to, into)
    local reason = self.accounts:combine({{Accounts.key(from), out}, {Accounts.key(to), into}})
    if not reason then self.booked[from.id], self.booked[to.id] = true, true end
    return reason
end

-- Who runs the shop with this counter. Without a business it sells like before.
function Companies:at(id)
    local shop = Shops.at(id)
    for _, job in pairs(shop and self.jobs.list or {}) do
        local account = self:of(job)
        if account and account.shops[shop.id] then return job, account, shop end
    end
end

-- Who sells to a customer: the nearest person on duty in this business. Nobody sells while unconscious.
function Companies:seller(job, customer)
    local seller, nearest
    for _, player in pairs(self.sim.players) do
        if Shift.works(player, job) and player.economy.rest == 0 then
            local distance = (player.x - customer.x)^2 + (player.z - customer.z)^2
            if not nearest or distance < nearest then seller, nearest = player, distance end
        end
    end
    return seller
end

-- The businesses with a change since the last call, for everybody who looks at one of them.
function Companies:changed()
    local booked = self.booked
    self.booked = {}
    return booked
end

-- How a business names the owner of a phone: only with the number. A device looks the name up in its own contacts.
function Companies.person(phone)
    return {figure = phone.figure, name = phone.number}
end

return Companies
