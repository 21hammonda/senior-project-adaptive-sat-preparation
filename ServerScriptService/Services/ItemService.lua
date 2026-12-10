-- Practice scopes follow the SAT sections, content domains, and taxonomy skills
-- These are untimed practice groups, not the adaptive Module 1/Module 2 test form
local Bank = require(script.Parent.Parent.Data.ImportedItems)
local Taxonomy = require(game:GetService('ReplicatedStorage').Data.SkillTaxonomy)
local byScope = {all={}}
local byId = {}
local positions = {}
local order = {
 {id='RW', name='Reading and Writing', domains={'CS','II','SEC','EOI'}},
 {id='M', name='Math', domains={'ALG','ADV','PSDA','GEO'}},
}
local function append(key, item)
 byScope[key] = byScope[key] or {}
 table.insert(byScope[key], item)
 positions[key] = positions[key] or {}
 positions[key][item.itemId] = #byScope[key]
end
for _,item in ipairs(Bank) do
 local skill = Taxonomy.Skills[item.primarySkillId]
 assert(skill, 'Unknown skill in question bank: '..tostring(item.primarySkillId))
 local subject = item.primarySkillId:sub(1,2) == 'RW' and 'RW' or 'M'
 item.skillLabel = skill.displayName
 byId[item.itemId] = item
 append('all',item)
 append('subject:'..subject,item)
 append('domain:'..skill.domainCode,item)
 append('skill:'..item.primarySkillId,item)
end
local Selector = require(script.Parent.AdaptiveSelector)
local ItemService = {}
function ItemService.isCheckin(scopeId) return scopeId=='adaptive:checkin' end
function ItemService.isAdaptive(scopeId) return type(scopeId)=='string' and scopeId:sub(1,9)=='adaptive:' end
function ItemService.baseScope(scopeId) return ItemService.isAdaptive(scopeId) and scopeId:sub(10) or scopeId end
function ItemService.candidates(scopeId,position)
 if ItemService.isCheckin(scopeId) then return byScope[(position or 1)<=12 and 'subject:M' or 'subject:RW'] end
 return byScope[ItemService.baseScope(scopeId)] or {} end
function ItemService.hasScope(scopeId) return ItemService.isCheckin(scopeId) or byScope[ItemService.baseScope(scopeId)] ~= nil end
function ItemService.getAt(position,scopeId) return (byScope[scopeId or 'all'] or {})[position] end
function ItemService.count(scopeId) if ItemService.isCheckin(scopeId) then return 24 end; if ItemService.isAdaptive(scopeId) then return Selector.SESSION_LENGTH end; return #(byScope[scopeId or 'all'] or {}) end
function ItemService.getById(itemId) return byId[itemId] end
function ItemService.findPosition(scopeId,itemId)
 return positions[scopeId or 'all'] and positions[scopeId or 'all'][itemId]
end
function ItemService.getCatalog()
 local catalog = {}
 for _,subject in ipairs(order) do
  local entry = {id=subject.id,name=subject.name,count=ItemService.count('subject:'..subject.id),domains={}}
  for _,code in ipairs(subject.domains) do
   local domain = Taxonomy.Domains[code]
   local group = {id=code,name=domain.name,count=ItemService.count('domain:'..code),skills={}}
   for _,id in ipairs(Taxonomy.getSkillsInDomain(code)) do
    table.insert(group.skills,{id=id,name=Taxonomy.Skills[id].displayName,count=ItemService.count('skill:'..id)})
   end
   table.insert(entry.domains,group)
  end
  table.insert(catalog,entry)
 end
 return catalog
end
return ItemService
