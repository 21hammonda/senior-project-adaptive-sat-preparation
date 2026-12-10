-- Bounded numeric grammar - Never runs user text as Lua/code
local M={MAX_LENGTH=64}
function M.parse(text)
 if type(text)~='string' or #text>M.MAX_LENGTH then return nil end
 text=text:gsub('−','-'):gsub('×','*'):gsub('÷','/'):gsub('π','pi'):gsub('√','sqrt'):gsub('²','^2'):gsub('³','^3')
 local p,depth=1,0
 local function skip() while text:sub(p,p):match('%s') do p=p+1 end end
 local function peek() skip();return text:sub(p,p) end
 local function take(c) if peek()==c then p=p+1;return true end;return false end
 local function checked(v)
  if type(v)~='number' or v~=v or math.abs(v)>1e12 then error('Out of range',0) end
  return v
 end
 local expression,unary,power,atom,term
 atom=function()
  depth=depth+1;if depth>16 then error('Too deeply nested',0) end
  local value
  if take('(') then value=expression();if not take(')') then error('Missing parenthesis',0) end
  else
   skip()
   if text:sub(p,p+3)=='sqrt' then
    p=p+4;if not take('(') then error('Use sqrt(...)',0) end
    local x=expression();if x<0 or not take(')') then error('Invalid square root',0) end
    value=math.sqrt(x)
   elseif text:sub(p,p+1)=='pi' then p=p+2;value=math.pi
   else
    local token=text:sub(p):match('^%d+%.?%d*') or text:sub(p):match('^%.%d+')
    if not token then error('Expected number',0) end
    p=p+#token;value=tonumber(token)
   end
  end
  depth=depth-1;return checked(value)
 end
 power=function()
  local a=atom()
  if take('^') then
   local b=unary();if math.abs(b)>100 then error('Exponent out of range',0) end
   a=checked(a^b)
  end
  return a
 end
 unary=function()
  depth=depth+1;if depth>16 then error('Too deeply nested',0) end
  local v
  if take('+') then v=unary() elseif take('-') then v=-unary() else v=power() end
  depth=depth-1;return v
 end
 term=function()
  local v=unary()
  while true do
   if take('*') then v=checked(v*unary())
   elseif take('/') then local d=unary();if d==0 then error('Division by zero',0) end;v=checked(v/d)
   else
    local c=peek()
    if c=='(' or text:sub(p,p+1)=='pi' or text:sub(p,p+3)=='sqrt' then v=checked(v*unary()) else break end
   end
  end
  return v
 end
 expression=function()
  local v=term()
  while true do
   if take('+') then v=checked(v+term()) elseif take('-') then v=checked(v-term()) else break end
  end
  return v
 end
 local ok,value=pcall(function() local v=expression();skip();if p<=#text then error('Unexpected text',0) end;return checked(v) end)
 return ok and value or nil
end
-- Positions are UTF-8 byte offsets, matching Roblox TextBox
function M.insert(text,cursor,selection,kind,literal)
 local n=#text
 local function boundary(pos)
  pos=math.max(1,math.min(n+1,pos or n+1))
  while pos>1 and pos<=n and text:byte(pos)>=128 and text:byte(pos)<192 do pos=pos-1 end
  return pos
 end
 cursor=boundary(cursor and cursor>0 and cursor or n+1)
 selection=selection and selection>0 and boundary(selection) or cursor
 local a,b=math.min(cursor,selection),math.max(cursor,selection)
 local selected=text:sub(a,b-1)
 local insert,offset=literal or '',nil
 if kind=='fraction' then
  insert='('..selected..')/()';offset=selected~='' and #insert-1 or 1
 elseif kind=='root' then insert='sqrt('..selected..')';offset=selected~='' and #insert or 5
 elseif kind=='power' then insert=(selected~='' and '('..selected..')' or '')..'^()';offset=#insert-1
 elseif kind=='square' then insert=(selected~='' and '('..selected..')' or '')..'^2'
 elseif kind=='parens' then insert='('..selected..')';offset=selected~='' and #insert or 1
 end
 return text:sub(1,a-1)..insert..text:sub(b),a+(offset or #insert)
end
return M
