-- Bounded expression parser
local G={}
local functions={sin=math.sin,cos=math.cos,tan=math.tan,sqrt=math.sqrt,abs=math.abs,ln=math.log,log=function(x) return math.log(x)/math.log(10) end,exp=math.exp}
local function finite(v) return type(v)=='number' and v==v and math.abs(v)<1e10 end
function G.compile(input)
 if type(input)~='string' or #input>160 then return nil,'Use an expression of at most 160 characters.' end
 local text=input:lower():gsub('−','-'):gsub('×','*'):gsub('÷','/'):gsub('π','pi'):gsub('²','^2'):gsub('³','^3'):gsub('√','sqrt')
 local kind='function'
 if text:match('^%s*x%s*=') then kind='vertical';text=text:gsub('^%s*x%s*=%s*','')
 else text=text:gsub('^%s*y%s*=%s*',''):gsub('^%s*f%s*%(%s*x%s*%)%s*=%s*','') end
 local tokens={};local p=1
 while p<=#text do
  local tail=text:sub(p);local c=tail:sub(1,1)
  if c:match('%s') then p=p+1
  else
   local number=tail:match('^%d+%.?%d*') or tail:match('^%.%d+')
   local name=not number and tail:match('^[a-z]+')
   if number then table.insert(tokens,{kind='number',value=tonumber(number)});p=p+#number
   elseif name then
    -- Split implicit products such as 2x and pi*x; function names require ().
    if name~='x' and name~='pi' and name~='e' and not functions[name] then return nil,'Unknown name: '..name end
    table.insert(tokens,{kind=name});p=p+#name
   elseif c:match('[%+%-%*/%^%(%) ]') then table.insert(tokens,{kind=c});p=p+1
   else return nil,'Use y=f(x), x=constant, numbers, + - * / ^ and supported functions.' end
   if #tokens>100 then return nil,'The expression is too long.' end
  end
 end
 table.insert(tokens,{kind='end'})
 local index,depth,nodes=1,0,0
 local expression,term,unary,power,atom
 local function peek() return tokens[index].kind end
 local function take(k) if peek()==k then index=index+1;return true end return false end
 local function node(op,a,b)
  nodes=nodes+1;if nodes>120 then error('Expression is too complex.',0) end
  return {op=op,a=a,b=b}
 end
 local function nested(fn)
  depth=depth+1;if depth>18 then error('Too many nested operations.',0) end
  local value=fn();depth=depth-1;return value
 end
 atom=function() return nested(function()
  local t=tokens[index]
  if take('number') then return node('number',t.value) end
  if take('x') then if kind=='vertical' then error('A vertical line needs a constant, such as x=3.',0) end return node('x') end
  if take('pi') then return node('number',math.pi) end
  if take('e') then return node('number',math.exp(1)) end
  if take('(') then local a=expression();if not take(')') then error('Close the parenthesis.',0) end;return a end
  if functions[t.kind] then
   index=index+1;if not take('(') then error('Use '..t.kind..'(...)',0) end
   local a=expression();if not take(')') then error('Close the function parenthesis.',0) end
   return node(t.kind,a)
  end
  error('Expected a number, x, or a function.',0)
 end) end
 power=function() local a=atom();if take('^') then a=node('^',a,nested(unary)) end;return a end
 unary=function() return nested(function() if take('+') then return unary() elseif take('-') then return node('neg',unary()) end return power() end) end
 term=function()
  local a=unary()
  while true do
   if take('*') then a=node('*',a,unary()) elseif take('/') then a=node('/',a,unary())
   elseif peek()=='x' or peek()=='pi' or peek()=='e' or peek()=='(' or functions[peek()] then a=node('*',a,unary()) else break end
  end
  return a
 end
 expression=function() local a=term();while true do if take('+') then a=node('+',a,term()) elseif take('-') then a=node('-',a,term()) else break end end;return a end
 local ok,tree=pcall(function() local a=expression();if peek()~='end' then error('Unexpected text at the end.',0) end return a end)
 if not ok then return nil,tostring(tree) end
 local function evaluate(n,x)
  if n.op=='number' then return n.a end;if n.op=='x' then return x end
  local a=evaluate(n.a,x);local b=n.b and evaluate(n.b,x)
  local v
  if n.op=='neg' then v=-a elseif n.op=='+' then v=a+b elseif n.op=='-' then v=a-b elseif n.op=='*' then v=a*b
  elseif n.op=='/' then if b==0 then error('undefined',0) end;v=a/b
  elseif n.op=='^' then if math.abs(b)>100 then error('exponent',0) end;v=a^b
  else v=functions[n.op](a) end
  if not finite(v) then error('undefined',0) end;return v
 end
 return {kind=kind,value=function(x) local success,v=pcall(evaluate,tree,x or 0);return success and finite(v) and v or nil end}
end
-- Screen-normalized line segments; omitting undefined points and suspected asymptotes
function G.segments(f,xmin,xmax,ymin,ymax,steps)
 local result={};steps=math.min(300,math.max(40,steps or 240))
 if f.kind=='vertical' then local x=f.value(0);if x and x>=xmin and x<=xmax then result[1]={(x-xmin)/(xmax-xmin),0,(x-xmin)/(xmax-xmin),1} end;return result end
 local previous
 for i=0,steps do
  local x=xmin+(xmax-xmin)*i/steps;local y=f.value(x)
  if y and previous then
   local px,py=previous[1],previous[2];local mid=f.value((px+x)/2)
   if mid and math.abs(mid-(py+y)/2)<(ymax-ymin)*.12 and not ((py<ymin and y<ymin) or (py>ymax and y>ymax)) then
    local ax,ay,bx,by=px,py,x,y
    if ay<ymin or ay>ymax then local edge=ay<ymin and ymin or ymax;ax=px+(x-px)*(edge-py)/(y-py);ay=edge end
    if by<ymin or by>ymax then local edge=by<ymin and ymin or ymax;bx=px+(x-px)*(edge-py)/(y-py);by=edge end
    table.insert(result,{(ax-xmin)/(xmax-xmin),1-(ay-ymin)/(ymax-ymin),(bx-xmin)/(xmax-xmin),1-(by-ymin)/(ymax-ymin)})
   end
  end
  previous=y and {x,y} or nil
 end
 return result
end
function G.crossings(a,b,xmin,xmax)
 local result={}
 if a.kind=='vertical' or (b and b.kind=='vertical') then
  if not b then return result end
  local vertical=a.kind=='vertical' and a or b;local other=a.kind=='vertical' and b or a
  if other.kind~='vertical' then local x=vertical.value(0);local y=x and other.value(x);if y and x>=xmin and x<=xmax then result[1]={x=x,y=y} end end
  return result
 end
 local function value(x) local y=a.value(x);local z=b and b.value(x) or 0;if y and z then return y-z end end
 local function add(x) local y=a.value(x);if y and (#result==0 or math.abs(result[#result].x-x)>1e-4) and #result<12 then table.insert(result,{x=x,y=y}) end end
 local px,py=xmin,value(xmin)
 for i=1,240 do
  local x=xmin+(xmax-xmin)*i/240;local y=value(x)
  if py and math.abs(py)<1e-8 then add(px) end
  if y and py and y*py<0 then
   local lo,hi,left=px,x,py;local valid=true
   for _=1,35 do local mid=(lo+hi)/2;local v=value(mid);if not v then valid=false;break end;if left*v<=0 then hi=mid else lo=mid;left=v end end
   local root=(lo+hi)/2;local residual=value(root)
   if valid and residual and math.abs(residual)<1e-5 then add(root) end
  end
  px,py=x,y
 end
 if py and math.abs(py)<1e-8 then add(px) end
 return result
end
return G
