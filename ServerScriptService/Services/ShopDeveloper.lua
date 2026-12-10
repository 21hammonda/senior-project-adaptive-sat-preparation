-- Server-authoritative, self-only currency tools for purchase testing
-- Studio profiles are already separated from live profiles by PlayerDataService
local Players=game:GetService('Players')
local RunService=game:GetService('RunService')
local TextChatService=game:GetService('TextChatService')
local D={MAX_GRANT=100000,MAX_BALANCE=10000000,DEFAULT_GRANT=5000}
function D.canUse(userId,isStudio,creatorType,creatorId)
 return isStudio==true or (creatorType==Enum.CreatorType.User and userId==creatorId)
end
function D.isAuthorized(player)
 return D.canUse(player.UserId,RunService:IsStudio(),game.CreatorType,game.CreatorId)
end
function D.grant(player,profile,amount)
 if not D.isAuthorized(player) then return false,'Developer credits are unavailable for this account.' end
 amount=amount==nil and D.DEFAULT_GRANT or amount
 if type(amount)~='number' or amount~=amount or amount<1 or amount>D.MAX_GRANT or amount~=math.floor(amount) then
  return false,'Use /credits followed by a whole number from 1 to '..D.MAX_GRANT..'.'
 end
 if type(profile.shop)~='table' or type(profile.shop.quills)~='number' then return false,'Your shop profile is not ready.' end
 local before=profile.shop.quills
 profile.shop.quills=math.min(D.MAX_BALANCE,before+amount)
 local added=profile.shop.quills-before
 player:SetAttribute('Quills',profile.shop.quills)
 return true,'Developer: added '..added..' LC. Balance: '..profile.shop.quills..' LC.'
end
function D.start(profiles,onGranted)
 local existing=TextChatService:FindFirstChild('LearnerCreditCommand')
 if existing then existing:Destroy() end
 local command=Instance.new('TextChatCommand');command.Name='LearnerCreditCommand';command.PrimaryAlias='/credits';command.SecondaryAlias='/lc';command.Parent=TextChatService
 command.Triggered:Connect(function(source,text)
  local player=source and Players:GetPlayerByUserId(source.UserId)
  if not player or not D.isAuthorized(player) then return end
  if not profiles.isReady(player) then player:SetAttribute('DeveloperCreditNotice','Your profile is still loading.');return end
  local alias,argument=text:match('^%s*(%S+)%s*(.-)%s*$')
  if alias~='/credits' and alias~='/lc' then return end
  local amount=argument=='' and D.DEFAULT_GRANT or tonumber(argument)
  if argument~='' and amount==nil then player:SetAttribute('DeveloperCreditNotice','Use /credits 5000 (whole numbers only).');return end
  local ok,message=D.grant(player,profiles.get(player),amount)
  -- Clear first so an identical repeated message still notifies the developer.
  player:SetAttribute('DeveloperCreditNotice','');player:SetAttribute('DeveloperCreditNotice',message)
  if ok then profiles.requestSave(player);if onGranted then onGranted(player) end end
 end)
 return command
end
return D
