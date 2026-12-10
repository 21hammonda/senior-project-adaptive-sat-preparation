-- Shared server-side seating behavior for the styled furniture
local CollectionService = game:GetService('CollectionService')
local Players = game:GetService('Players')
local Service = {}
local bound = {}
local TAG = 'StudyFurnitureSeat'

function Service.bind(seat)
 if bound[seat] or not seat:IsA('Seat') then return end
 local prompt = seat:FindFirstChild('SitPrompt',true)
 if not prompt then return end
 local connections = {}
 bound[seat] = connections
 local function update()
  prompt.Enabled = seat.Occupant == nil and not seat.Disabled
 end
 table.insert(connections, seat:GetPropertyChangedSignal('Occupant'):Connect(update))
 table.insert(connections, seat:GetPropertyChangedSignal('Disabled'):Connect(update))
 table.insert(connections, prompt.Triggered:Connect(function(player)
  if player.Parent ~= Players or seat.Occupant or seat.Disabled then return end
  local character = player.Character
  local humanoid = character and character:FindFirstChildOfClass('Humanoid')
  local root = character and character:FindFirstChild('HumanoidRootPart')
  if not humanoid or not root or humanoid.Health <= 0 or humanoid.SeatPart then return end
  -- Validate on the server as prompts can be triggered by an altered client
  if (root.Position-seat.Position).Magnitude > prompt.MaxActivationDistance + 1 then return end
  seat:Sit(humanoid)
  update()
 end))
 table.insert(connections, seat.Destroying:Connect(function()
  for _,connection in ipairs(connections) do connection:Disconnect() end
  bound[seat] = nil
 end))
 update()
end

function Service.start()
 if Service.started then return end
 Service.started = true
 CollectionService:GetInstanceAddedSignal(TAG):Connect(Service.bind)
 for _,seat in ipairs(CollectionService:GetTagged(TAG)) do Service.bind(seat) end
end

return Service
