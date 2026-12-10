-- Stable stock across servers, with three distinct lineups per department 
local Stock = {}
Stock.interval = 5 * 60
local lineupCount = 3

function Stock.group(item)
 if item.category == 'The Greenhouse' then return 'Plants' end
 if item.category == 'Desk Curios' or item.category == "The Scribe's Tools" or item.category == 'Stationery' then
  return 'Study Supplies'
 end
 return 'Room Decor'
end

function Stock.new(catalog)
 local groups = {['Room Decor'] = {}, ['Study Supplies'] = {}, Plants = {}}
 local lineupForItem = {}
 for id, item in pairs(catalog.items) do
  if item.active and item.acquisition == 'Buy' then
   table.insert(groups[Stock.group(item)], id)
  end
 end
 for _, ids in pairs(groups) do
  table.sort(ids)
  for index, id in ipairs(ids) do
   lineupForItem[id] = (index - 1) % lineupCount + 1
  end
 end

 local rotation = {}
 function rotation.window(now)
  local intervalIndex = math.floor(now / Stock.interval)
  return intervalIndex % lineupCount + 1, (intervalIndex + 1) * Stock.interval
 end
 function rotation.includes(id, lineup)
  return lineupForItem[id] == lineup
 end
 return rotation
end

return Stock
