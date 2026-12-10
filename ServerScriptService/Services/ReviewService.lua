-- Private review annotations and editable flashcard decks
-- No learner-model updates
local HttpService = game:GetService('HttpService')
local TextService = game:GetService('TextService')
local PlayerData = require(script.Parent.PlayerDataService)
local Items = require(script.Parent.ItemService)
local Support = require(script.Parent.PracticeSupport)
local Review = {}
local allowedReasons = {guessed=true, missed=true, tricky=true, remember=true, similar=true}
local function failure(message) return {status='invalid_input',message=message} end
local function findDeck(profile,id)
 for index,deck in ipairs(profile.flashcardDecks) do if deck.id==id then return deck,index end end
end
local function filterText(player,value,limit)
 if type(value)~='string' or #value>limit then return nil end
 value=value:match('^%s*(.-)%s*$')
 if value=='' then return '' end
 local ok,result=pcall(function()
  return TextService:FilterStringAsync(value,player.UserId):GetNonChatStringForUserAsync(player.UserId)
 end)
 if ok then return result:sub(1,limit) end
 return nil
end
local function copyReasons(value)
 if type(value)~='table' then return nil end
 local reasons,seen={},{}
 for _,reason in ipairs(value) do
  if not allowedReasons[reason] then return nil end
  if not seen[reason] then table.insert(reasons,reason); seen[reason]=true end
  if #reasons>5 then return nil end
 end
 return reasons
end
function Review.snapshot(player)
 local profile=PlayerData.get(player)
 local saved={}
 for itemId,row in pairs(profile.reviewItems) do
  local item=Items.getById(itemId)
  if item then
   table.insert(saved,{itemId=itemId,skillId=item.primarySkillId,skillLabel=item.skillLabel,
    stemText=item.stemText,reasons=row.reasons,note=row.note,savedAt=row.savedAt,
    attempted=(profile.itemExposure[itemId] or 0)>0})
  end
 end
 table.sort(saved,function(a,b) return a.savedAt>b.savedAt end)
 local decks={}
 for _,deck in ipairs(profile.flashcardDecks) do
  local cards={}
  for _,card in ipairs(deck.cards) do
   table.insert(cards,{id=card.id,sourceItemId=card.sourceItemId,front=card.front,back=card.back})
  end
  table.insert(decks,{id=deck.id,name=deck.name,cards=cards})
 end
 return {status='ok',persistent=PlayerData.isPersistent(player),profileKind=PlayerData.profileKind(),
  persistenceMessage=PlayerData.persistenceMessage(player),saved=saved,decks=decks}
end
function Review.mutate(player,payload,isCurrentItem)
 if type(payload)~='table' or type(payload.action)~='string' then return failure('Invalid review action.') end
 if not PlayerData.isPersistent(player) then
  return {status='unavailable',message=PlayerData.persistenceMessage(player) or 'Review saving is unavailable in this session. Rejoin and try again.'}
 end
 local profile=PlayerData.get(player)
 local action=payload.action
 if action=='save' then
  local itemId=payload.itemId
  local item=type(itemId)=='string' and Items.getById(itemId)
  if not item or ((profile.itemExposure[itemId] or 0)==0 and not isCurrentItem(player,itemId)) then
   return failure('Open this question before saving it.')
  end
  local reasons=copyReasons(payload.reasons or {})
  if not reasons then return failure('Choose valid review reasons.') end
  local note=filterText(player,payload.note or '',300)
  if note==nil then return {status='unavailable',message='Could not save that note. Please retry.'} end
  local old=profile.reviewItems[itemId]
  if not old then
   local count=0 for _ in pairs(profile.reviewItems) do count=count+1 end
   if count>=200 then return failure('Review inbox is full. Remove a question before saving another.') end
  end
  profile.reviewItems[itemId]={itemId=itemId,reasons=reasons,note=note,savedAt=old and old.savedAt or os.time()}
 elseif action=='remove' then
  if type(payload.itemId)~='string' then return failure('Invalid question.') end
  profile.reviewItems[payload.itemId]=nil
 elseif action=='createDeck' then
  if #profile.flashcardDecks>=20 then return failure('You have reached the 20-deck limit.') end
  local name=filterText(player,payload.name,50)
  if not name or name=='' then return failure('Enter a deck name (up to 50 characters).') end
  table.insert(profile.flashcardDecks,{id=HttpService:GenerateGUID(false),name=name,cards={}})
 elseif action=='renameDeck' then
  local deck=findDeck(profile,payload.deckId)
  if not deck then return failure('Deck not found.') end
  local name=filterText(player,payload.name,50)
  if not name or name=='' then return failure('Enter a deck name (up to 50 characters).') end
  deck.name=name
 elseif action=='deleteDeck' then
  local _,index=findDeck(profile,payload.deckId)
  if not index then return failure('Deck not found.') end
  table.remove(profile.flashcardDecks,index)
 elseif action=='addDefinition' or action=='createCard' then
  local deck=findDeck(profile,payload.deckId)
  if not deck or #deck.cards>=100 then return failure('Choose a deck with room for another card.') end
  local front,back,sourceItemId
  if action=='addDefinition' then
   local item=type(payload.itemId)=='string' and Items.getById(payload.itemId)
   if not item or (not isCurrentItem(player,payload.itemId) and (profile.itemExposure[payload.itemId] or 0)==0) then return failure('Open the source question first.') end
   local concept=Support.glossary(item)
   if not concept then return failure('No definition is available for this question.') end
   front,back,sourceItemId=concept.term,concept.definition..'\n\n'..concept.example,item.itemId
   for _,card in ipairs(deck.cards) do
    if card.front==front and card.back==back then return Review.snapshot(player) end
   end
  else
   front,back=filterText(player,payload.front,300),filterText(player,payload.back,500)
   if not front or front=='' or not back or back=='' then return failure('Write the front and back of your card.') end
  end
  table.insert(deck.cards,{id=HttpService:GenerateGUID(false),sourceItemId=sourceItemId,front=front,back=back})
 elseif action=='addCard' then
  local deck=findDeck(profile,payload.deckId)
  local item=type(payload.itemId)=='string' and Items.getById(payload.itemId)
  if not deck or not item or not profile.reviewItems[payload.itemId] or (profile.itemExposure[payload.itemId] or 0)==0 then
   return failure('Save and answer the source question before making a card.')
  end
  if #deck.cards>=100 then return failure('This deck is full.') end
  local front=payload.front==nil and item.stemText:sub(1,300) or filterText(player,payload.front,300)
  local back=payload.back==nil and (item.takeaway or item.explanation):sub(1,500) or filterText(player,payload.back,500)
  if not front or front=='' or not back or back=='' then return failure('Card front and back are required.') end
  table.insert(deck.cards,{id=HttpService:GenerateGUID(false),sourceItemId=item.itemId,front=front,back=back})
 elseif action=='editCard' or action=='removeCard' then
  local deck=findDeck(profile,payload.deckId)
  if not deck then return failure('Deck not found.') end
  local index
  for i,card in ipairs(deck.cards) do if card.id==payload.cardId then index=i break end end
  if not index then return failure('Card not found.') end
  if action=='removeCard' then table.remove(deck.cards,index)
  else
   local front=filterText(player,payload.front,300)
   local back=filterText(player,payload.back,500)
   if not front or front=='' or not back or back=='' then return failure('Card front and back are required.') end
   deck.cards[index].front,deck.cards[index].back=front,back
  end
 else return failure('Unknown review action.') end
 PlayerData.requestSave(player)
 return Review.snapshot(player)
end
return Review


