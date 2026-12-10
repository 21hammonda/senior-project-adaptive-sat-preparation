-- Keep room HUD controls from overlapping the journal or welcome modal
local pg=game.Players.LocalPlayer:WaitForChild('PlayerGui')
local prior={}
local function update()
 local notebook=pg:FindFirstChild('SATNotebook');local shade=notebook and notebook:FindFirstChild('Backdrop')
 local welcome=pg:FindFirstChild('LearnerWelcome');local page=welcome and welcome:FindFirstChild('WelcomeBackdrop',true)
 local modal=(notebook and notebook.Enabled and shade and shade.Visible) or (welcome and welcome.Enabled and page and page.Visible)
 for _,name in ipairs({'BookshopUI','DayNightSwitch'}) do
  local gui=pg:FindFirstChild(name)
  if gui then
   if modal and not (name=='BookshopUI' and welcome and welcome.Enabled and page and page.Visible) then if prior[gui]==nil then prior[gui]=gui.Enabled end;gui.Enabled=false
   elseif prior[gui]~=nil then gui.Enabled=prior[gui];prior[gui]=nil end
  end
 end
end
local function bind(o)
 if o:IsA('ScreenGui') then o:GetPropertyChangedSignal('Enabled'):Connect(update) end
 if o:IsA('GuiObject') and (o.Name=='Backdrop' or o.Name=='WelcomeBackdrop') then o:GetPropertyChangedSignal('Visible'):Connect(update) end
 task.defer(update)
end
for _,o in ipairs(pg:GetDescendants()) do bind(o) end
pg.DescendantAdded:Connect(bind)
update()

