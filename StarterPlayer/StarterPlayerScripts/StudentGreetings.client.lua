local Players=game:GetService('Players')
local player=Players.LocalPlayer
local residents=require(game:GetService('ReplicatedStorage'):WaitForChild('NPCResidents'))
local byId={};for _,resident in ipairs(residents) do byId[resident.Id]=resident end
local gui=Instance.new('ScreenGui');gui.Name='StudentGreetings';gui.ResetOnSpawn=false;gui.DisplayOrder=25;gui.Enabled=false;gui.Parent=player:WaitForChild('PlayerGui')
local card=Instance.new('Frame');card.AnchorPoint=Vector2.new(.5,1);card.Position=UDim2.fromScale(.5,.91);card.Size=UDim2.new(.88,0,0,180);card.BackgroundColor3=Color3.fromRGB(255,246,222);card.Parent=gui
local limit=Instance.new('UISizeConstraint');limit.MaxSize=Vector2.new(600,180);limit.Parent=card
local corner=Instance.new('UICorner');corner.CornerRadius=UDim.new(0,16);corner.Parent=card
local title=Instance.new('TextLabel');title.Position=UDim2.fromOffset(20,12);title.Size=UDim2.new(1,-140,0,32);title.BackgroundTransparency=1;title.Font=Enum.Font.BuilderSansBold;title.TextSize=21;title.TextXAlignment=Enum.TextXAlignment.Left;title.TextColor3=Color3.fromRGB(30,53,42);title.Parent=card
local body=Instance.new('TextLabel');body.Position=UDim2.fromOffset(20,50);body.Size=UDim2.new(1,-40,1,-65);body.BackgroundTransparency=1;body.Font=Enum.Font.BuilderSans;body.TextSize=18;body.TextWrapped=true;body.TextXAlignment=Enum.TextXAlignment.Left;body.TextYAlignment=Enum.TextYAlignment.Top;body.TextColor3=title.TextColor3;body.Parent=card
local close=Instance.new('TextButton');close.Position=UDim2.new(1,-105,0,12);close.Size=UDim2.fromOffset(85,32);close.Text='See you!';close.Font=Enum.Font.BuilderSansMedium;close.TextSize=15;close.BackgroundColor3=Color3.fromRGB(133,169,155);close.TextColor3=title.TextColor3;close.Parent=card
local round=Instance.new('UICorner');round.CornerRadius=UDim.new(0,8);round.Parent=close
local generation=0
close.Activated:Connect(function() generation+=1;gui.Enabled=false end)
player.CharacterRemoving:Connect(function() generation+=1;gui.Enabled=false end)
game:GetService('ProximityPromptService').PromptTriggered:Connect(function(prompt,who)
 if who and who~=player then return end
 if prompt.Name~='GreetResident' then return end
 local id=prompt:GetAttribute('ResidentNPCId');local c=byId[id]
 local environment=workspace:FindFirstChild('Environment');local folder=environment and environment:FindFirstChild('StudentResidents')
 if not c or not folder or not prompt:IsDescendantOf(folder) then return end
 generation+=1;local token=generation
 title.Text=c.Id..' · Student';body.Text=c.Greeting;gui.Enabled=true
 task.delay(12,function() if token==generation then gui.Enabled=false end end)
end)
