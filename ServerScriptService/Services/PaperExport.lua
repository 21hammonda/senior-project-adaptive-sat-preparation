local function escape(value)
 return (value:gsub('&','&amp;'):gsub('<','&lt;'):gsub('>','&gt;'))
end

-- Literal runs store up to 128 bytes
-- Back-references store length and distance
local function worksheetAddress(html)
 local bytes,last={},{}
 local pos,run=1,1
 local function literals(stop)
  while run<stop do
   local size=math.min(128,stop-run)
   table.insert(bytes,string.char(size-1)..html:sub(run,run+size-1))
   run=run+size
  end
 end
 while pos<=#html do
  local key=html:sub(pos,pos+3)
  local prev=last[key]
  last[key]=pos
  local length=0
  if prev and pos-prev<=65535 then
   while length<131 and pos+length<=#html and html:byte(prev+length)==html:byte(pos+length) do
    length=length+1
   end
  end
  if length>=4 then
   literals(pos)
   local distance=pos-prev
   table.insert(bytes,string.char(128+length-4,math.floor(distance/256),distance%256))
   pos=pos+length
   run=pos
  else
   pos=pos+1
  end
 end
 literals(#html+1)
 local packed=table.concat(bytes)
 local alphabet='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
 local function digit(n)
  local i=n%64+1
  return alphabet:sub(i,i)
 end
 local encoded={}
 for i=1,#packed,3 do
  local a,b,c=packed:byte(i,i+2)
  local n=a*65536+(b or 0)*256+(c or 0)
  table.insert(encoded,digit(math.floor(n/262144))..digit(math.floor(n/4096))..(b and digit(math.floor(n/64)) or '=')..(c and digit(n) or '='))
 end
 local decoder=[[<meta charset=utf-8><script>const s=atob('PAYLOAD'),out=[];for(let i=0;i<s.length;){let t=s.charCodeAt(i++);if(t<128){for(let j=0;j<=t;j++)out.push(s.charCodeAt(i++))}else{let d=s.charCodeAt(i++)*256+s.charCodeAt(i++);for(let j=0;j<t-124;j++)out.push(out[out.length-d])}}document.open();document.write(new TextDecoder().decode(new Uint8Array(out)));document.close()</script>]]
 local wrapper=decoder:gsub('PAYLOAD',table.concat(encoded))
 return 'data:text/html;charset=utf-8,'..(wrapper:gsub('[^%w%-%._~%+/=]',function(c) return string.format('%%%02X',string.byte(c)) end))
end

return function(plan,mode)
 local parts={[[<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Practice booklet</title><style>
@page{margin:.52in}*{box-sizing:border-box}body{max-width:8in;margin:1.2rem auto;padding:0 14px;color:#151515;font:11pt/1.32 Georgia,serif}button{padding:.55em 1em;margin-bottom:1em}
.banner{display:flex;align-items:center;justify-content:space-between;border-inline:10px solid #111;background:#e7e7e7;padding:3px 18px;font:700 34px Arial,sans-serif}.badge{display:grid;place-content:center;text-align:center;border-radius:50%;background:white;width:50px;height:50px;font:700 11px Arial,sans-serif}.badge strong{font-size:23px}
h1,h2,h3,.count,.directions{font-family:Arial,sans-serif}h1{margin:1.4em 0 .12em 12%;font-size:26pt}.count{margin:0 0 1.6em 12%;font-weight:bold;letter-spacing:.13em}.directions{border-block:1px solid;padding:14px 4% 14px 12%;margin-bottom:24px}.directions b,.num span{background:#161616;color:white;padding:2px 7px}.directions b{font-size:9pt;letter-spacing:.08em}.directions p{margin:.55em 0 0}.questions{column-count:2;column-gap:26px;column-rule:1px dotted #888}article{break-inside:avoid;padding-bottom:12px;overflow-wrap:anywhere}article p{white-space:pre-line;margin:.45em 0}p:empty{display:none}.num{background:#ddd;font-size:11pt;margin:0 0 .7em}.num span{display:inline-block}.sheet+.sheet,.key{break-before:page}.sheet+.sheet,.key{margin-top:2em}.key h2{border-block:2px solid;padding:.5em 0}.key h3{border-bottom:1px solid;padding-bottom:.3em;break-after:avoid}
@media screen and (max-width:600px){.questions{column-count:1}h1,.count{margin-left:0}.directions{padding-left:0}}@media print{*{-webkit-print-color-adjust:exact;print-color-adjust:exact}body{margin:0;padding:0;max-width:none}button{display:none}.sheet+.sheet,.key{margin-top:0}}</style><body><button onclick="window.print()">Print / Save PDF</button>]]}
 local sectionNumber=0
 local answers,ids={},{}
 local function sheet(section,items,first,last,moduleNumber)
   local rw=section=='RW'
   local title=rw and 'Reading and Writing' or 'Math'
   if moduleNumber then title=title..' — Practice Module '..moduleNumber end
   local size=last-first+1
   sectionNumber+=1
   local directions=rw and 'Read the passage and question carefully. Choose the answer best supported by the text.' or 'Solve each problem. For multiple-choice questions, select one answer. For written responses, record your answer on the line provided.'
   table.insert(parts,string.format([[<section class="sheet"><header><div class="banner"><span aria-hidden="true">%d</span><span class="badge">Section<strong>%d</strong></span><span aria-hidden="true">%d</span></div><h1>%s</h1><p class="count">%d QUESTIONS</p><div class="directions"><b>DIRECTIONS</b><p>%s</p></div></header><div class="questions">]],sectionNumber,sectionNumber,sectionNumber,title,size,directions))
   table.insert(answers,'<h3>'..title..'</h3>')
   for i=1,size do
    local item=items[first+i-1]
    table.insert(ids,item.itemId)
    table.insert(parts,'<article><h3 class="num" aria-label="Question '..i..'"><span>'..i..'</span></h3><p>'..escape(item.stimulusText or '')..'</p><p>'..escape(item.stemText)..'</p>')
    local answer=item.correctAnswer
    if item.choices then
     for j,choice in ipairs(item.choices) do
      local labeled=string.char(64+j)..'. '..escape(choice)
      table.insert(parts,'<p>'..labeled..'</p>')
      if choice==item.correctAnswer then answer=labeled end
     end
    else
     answer=escape(type(answer)=='table' and table.concat(answer,' or ') or answer)
     table.insert(parts,'<p>Answer ____________________</p>')
    end
    table.insert(parts,'</article>')
    table.insert(answers,'<article><b>'..i..'. '..answer..'</b>')
    if mode=='Explained' then
     table.insert(answers,'<p>'..escape(item.explanation or '')..'</p>')
     if item.choices then table.insert(answers,'<p>'..escape(item.errorExplanation or '')..'</p>') end
    end
    table.insert(answers,'</article>')
   end
   table.insert(parts,'</div></section>')
 end
 for _,section in ipairs(plan) do
  local size=#section.items
  if section.modules then
   local midpoint=math.ceil(size/2)
   sheet(section.id,section.items,1,midpoint,1)
   sheet(section.id,section.items,midpoint+1,size,2)
  else
   sheet(section.id,section.items,1,size)
  end
 end
 if mode~='Omit' then table.insert(parts,'<section class="key"><h2>Answer key</h2>'..table.concat(answers)..'</section>') end
 table.insert(parts,'</body></html>')
 return worksheetAddress(table.concat(parts)),ids
end
