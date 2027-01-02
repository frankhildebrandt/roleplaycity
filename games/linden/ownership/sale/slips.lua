-- Money lives in the profiles and ownership in the database, and a crash can come between the two. A slip next to the
-- profiles names each sale before the money moves, together with the revisions both economies get from it. It stays until
-- the database has the sale. After a crash the revisions in the profiles tell whether the money moved.
local Wire = require("games.linden.records.wire")
local publish = require("engine.publish")
local Slips = {}
Slips.__index = Slips

-- Without lasting profiles or without a database a restart forgets both sides, so there is no need for a file.
function Slips.new(store, database)
    local lasting = database and store and store.directory
    return setmetatable({store = store, path = lasting and store.directory .. "/car-sales.txt", list = {}}, Slips)
end

local function write(self)
    if not self.path then return true end
    if #self.list == 0 and os.remove(self.path) then return true end
    local rows = {}
    for i, slip in ipairs(self.list) do
        local sale = slip.sale
        rows[i] = Wire.row(sale.id, sale.plate, sale.seller, sale.buyer, sale.sellerName, sale.buyerName, sale.at,
            slip.sellerAccount, slip.sellerRevision, slip.buyerAccount, slip.buyerRevision) .. "\n"
    end
    return publish(self.path, table.concat(rows))
end

local function read(line)
    local parts = Wire.split(line, "\t")
    assert(#parts == 11, "Damaged car sale")
    return {
        sale = {id = tonumber(parts[1]), plate = parts[2], seller = parts[3], buyer = parts[4], sellerName = parts[5],
                buyerName = parts[6], at = tonumber(parts[7])},
        sellerAccount = parts[8], sellerRevision = tonumber(parts[9]),
        buyerAccount = parts[10], buyerRevision = tonumber(parts[11]),
    }
end

-- Whether the money of a sale has moved. Each booking raises the revision, and both profiles are written as a pair, so one
-- readable side is enough. Without any the server must not open: later bookings would look like the payment.
local function paid(self, codec, slip)
    local moved
    for _, side in ipairs({"seller", "buyer"}) do
        local data = self.store:read(slip[side .. "Account"])
        local revision = data and codec.revision(data)
        if revision and revision < slip[side .. "Revision"] then return false end
        moved = moved or revision ~= nil
    end
    return assert(moved, "Cannot read either profile of the sale in car-sales.txt")
end

-- Read the slips of the last run before anybody joins. `settle` gets each sale that was paid and returns the job of the
-- database.
function Slips:resume(codec, settle)
    if not self.path then return end
    local file, _, code = io.open(self.path, "rb")
    if not file then return assert(code == 2, "Cannot read the open car sales") end
    local data = file:read("*a")
    file:close()
    for line in data:gmatch("[^\n]+") do
        local slip = read(line)
        if paid(self, codec, slip) then slip.job = settle(slip.sale) end
        self.list[#self.list + 1] = slip
    end
    self.stale = true
    self:update()
    assert(not self.stale, "Cannot write the open car sales")
end

-- Put a slip down before the payment. Without it there is no sale.
function Slips:open(slip)
    self.list[#self.list + 1] = slip
    if write(self) then return true end
    table.remove(self.list)
    return false
end

-- Throw away the slips that are done. One without a job belongs to a sale that failed. Sales are complete within one
-- call, so none is ever seen halfway here.
function Slips:update()
    for i = #self.list, 1, -1 do
        local job = self.list[i].job
        if not job or job.done then
            table.remove(self.list, i)
            self.stale = true
        end
    end
    if self.stale then self.stale = not write(self) end
end

return Slips
