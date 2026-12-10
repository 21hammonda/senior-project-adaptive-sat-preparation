local Players=game:GetService('Players')
local ReplicatedStorage=game:GetService('ReplicatedStorage')
local playerGui=Players.LocalPlayer:WaitForChild('PlayerGui')
if playerGui:FindFirstChild('LearnerWelcome') then return end
local gui=Instance.new('ScreenGui') gui.Name='LearnerWelcome' gui.ResetOnSpawn=false gui.DisplayOrder=100 gui.IgnoreGuiInset=true gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling gui.Parent=playerGui
local open=Instance.new('BindableEvent') open.Name='OpenWelcome' open.Parent=gui
local remote=ReplicatedStorage:WaitForChild('Remotes'):WaitForChild('Onboarding')
local function request(payload) return remote:InvokeServer(payload) end
local function navigate(recommendation)
 local target=recommendation.kind=='map' and 'CampusMap' or 'SATNotebook'
 local name=recommendation.kind=='map' and 'OpenCampusMap' or 'WelcomeNavigate'
 local layer=playerGui:WaitForChild(target,10)
 local event=layer and layer:WaitForChild(name,10)
 if event then event:Fire(recommendation) end
end
local function startPlacement()
 local assessment=playerGui:WaitForChild('AssessmentUI',8)
 local launcher=assessment and assessment:WaitForChild('StartPlacement',8)
 if not launcher then return false,'The exam room is still loading. Please try again.' end
 return launcher:Invoke()
end
local view=require(script.Parent.WelcomeView).new(gui,request,navigate,startPlacement)
local opening=false
local function show(manual)
 local assessment=playerGui:FindFirstChild('AssessmentUI')
 if assessment and assessment.Enabled then return false end
 if opening then return false end opening=true
 local ok,result=pcall(request,{action='get'})
 opening=false
 if ok and type(result)=='table' and result.status=='ok' then
  local row=result.onboarding
  local assessmentNow=playerGui:FindFirstChild('AssessmentUI')
  if assessmentNow and assessmentNow.Enabled then return false end
  if manual or row.state=='new' or row.state=='in_progress' then view.open(row,manual) end
  return true
 end
 return false
end
open.Event:Connect(function() show(true) end)
-- Defer rather than overlap a timed test or show before profile loading finishes
task.spawn(function()
 while gui.Parent do
  if show(false) then break end
  task.wait(3)
 end
end)
-- An exam may be opened from a world prompt while the guide is visible
local function watch(child)
 if child.Name=='AssessmentUI' and child:IsA('ScreenGui') then
  child:GetPropertyChangedSignal('Enabled'):Connect(function() if child.Enabled then view.close() end end)
 end
end
playerGui.ChildAdded:Connect(watch)
for _,child in ipairs(playerGui:GetChildren()) do watch(child) end

