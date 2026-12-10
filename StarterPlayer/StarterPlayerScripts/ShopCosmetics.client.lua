-- Purchased designs affect presentation only; journal and review tools stay available
local player=game:GetService('Players').LocalPlayer
local gui=player:WaitForChild('PlayerGui')
local original=setmetatable({},{__mode='k'})
local function paint(o)
 if not o:IsA('GuiObject') then return end
 local color
 if o.Name=='Cover' and o.Parent and (o.Parent.Name=='RWNotebook' or o.Parent.Name=='MNotebook') then
  color=player:GetAttribute('NotebookCover')=='SC01' and Color3.fromRGB(104,72,51) or nil
 elseif o.Name=='CardBack' and o:IsA('TextBox') then
  color=player:GetAttribute('FlashcardBack')=='SC19' and Color3.fromRGB(221,197,160) or nil
 end
 if color then if not original[o] then original[o]=o.BackgroundColor3 end;o.BackgroundColor3=color
 elseif original[o] then o.BackgroundColor3=original[o];original[o]=nil end
end
local function refresh() local notebook=gui:FindFirstChild('SATNotebook');if notebook then for _,o in ipairs(notebook:GetDescendants()) do paint(o) end end end
gui.DescendantAdded:Connect(function(o) if o.Name=='Cover' or o.Name=='CardBack' then task.defer(paint,o) end end)
player:GetAttributeChangedSignal('NotebookCover'):Connect(refresh)
player:GetAttributeChangedSignal('FlashcardBack'):Connect(refresh)
refresh()
