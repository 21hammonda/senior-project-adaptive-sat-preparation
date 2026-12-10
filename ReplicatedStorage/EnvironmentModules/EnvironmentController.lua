-- Client-side lighting controller for the animated day/night switch
-- Kept this in Rojo so the switch never depends on Studio-only modules
local Lighting = game:GetService('Lighting')

local Controller = {}
local started = false
local day
local mode = 'Day'

local properties = {
 'ClockTime', 'Brightness', 'Ambient', 'OutdoorAmbient',
 'ColorShift_Top', 'ColorShift_Bottom', 'ExposureCompensation',
}

local function captureDay()
 day = {}
 for _, property in ipairs(properties) do day[property] = Lighting[property] end
end

local function applyNight()
 Lighting.ClockTime = 0
 Lighting.Brightness = 1.2
 Lighting.Ambient = Color3.fromRGB(43, 54, 82)
 Lighting.OutdoorAmbient = Color3.fromRGB(57, 69, 91)
 Lighting.ColorShift_Top = Color3.fromRGB(20, 35, 63)
 Lighting.ColorShift_Bottom = Color3.fromRGB(14, 22, 43)
 Lighting.ExposureCompensation = -0.2
end

function Controller.Start()
 if started then return end
 started = true
 captureDay()
 Lighting:SetAttribute('LocalEnvironmentMode', mode)
end

function Controller.GetMode()
 Controller.Start()
 return mode
end

function Controller.SetMode(nextMode)
 Controller.Start()
 if nextMode ~= 'Day' and nextMode ~= 'Night' then return false end
 if nextMode == mode then return true end
 mode = nextMode
 if mode == 'Night' then
  applyNight()
 else
  for _, property in ipairs(properties) do Lighting[property] = day[property] end
 end
 Lighting:SetAttribute('LocalEnvironmentMode', mode)
 return true
end

return Controller
