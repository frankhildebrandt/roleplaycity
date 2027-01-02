-- The sales between players, in memory and in the database. A sale has an id, the plate, the figures and names of the
-- seller and the buyer, and the Unix time.
local History = {}
History.__index = History

-- One statement moves the car, ends all keys and keeps the sale. If it runs again, the sale is already there and nothing
-- happens, so keys that the new owner has lent meanwhile stay.
History.statement = [[WITH sale AS (
        INSERT INTO car_sales (id, plate, seller, buyer, seller_name, buyer_name, at)
        VALUES ($1, $2, $3, $4, $5, $6, to_timestamp($7)) ON CONFLICT DO NOTHING RETURNING plate, buyer
    ), void AS (DELETE FROM car_keys USING sale WHERE car_keys.plate = sale.plate)
    UPDATE cars SET owner = sale.buyer FROM sale WHERE cars.plate = sale.plate]]

function History.new()
    return setmetatable({plates = {}, known = {}, serial = 0}, History)
end

function History:add(sale)
    self.plates[sale.plate] = self.plates[sale.plate] or {}
    table.insert(self.plates[sale.plate], sale)
    self.known[sale.id], self.serial = true, math.max(self.serial, sale.id)
end

function History.load(database)
    local self = History.new()
    for _, row in ipairs(database:read([[SELECT id, plate, seller, buyer, seller_name, buyer_name, extract(epoch FROM at)
            FROM car_sales ORDER BY id]])) do
        self:add({id = tonumber(row[1]), plate = row[2], seller = row[3], buyer = row[4], sellerName = row[5],
                  buyerName = row[6], at = tonumber(row[7])})
    end
    return self
end

-- All sales of a car, the first one first.
function History:of(plate)
    return self.plates[plate] or {}
end

return History
