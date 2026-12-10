-- Rojo entry point and geometry templates live in ServerStorage
local Style=require(script.Parent.Services.FurnitureStyle)
local Seating=require(script.Parent.Services.FurnitureSeating)
local templates=game:GetService('ServerStorage'):WaitForChild('StyledFurnitureTemplates')
local environment=workspace:WaitForChild('Environment')
Seating.start()
Style.applyAll(environment,templates)
