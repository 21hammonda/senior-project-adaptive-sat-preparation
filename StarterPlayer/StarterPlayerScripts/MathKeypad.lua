local Expression=require(game:GetService('ReplicatedStorage').Modules.MathExpression)
local Keypad={}
function Keypad.new(parent,box,C,scratch)
 local frame=Instance.new('Frame');frame.Name='MathKeypad';frame.BackgroundTransparency=1
 frame.Size=UDim2.new(1,-10,0,scratch and 74 or 74);frame.Parent=parent
 local grid=Instance.new('UIGridLayout');grid.CellSize=UDim2.new(1/6,-5,0,34);grid.CellPadding=UDim2.fromOffset(5,5);grid.SortOrder=Enum.SortOrder.LayoutOrder;grid.Parent=frame
 local cursor,selection=1,-1
 local function remember()
  if box.CursorPosition>0 then cursor=box.CursorPosition;selection=box.SelectionStart end
 end
 box:GetPropertyChangedSignal('CursorPosition'):Connect(remember)
 box:GetPropertyChangedSignal('SelectionStart'):Connect(remember)
 box.Focused:Connect(remember)
 box.FocusLost:Connect(remember)
 box:GetPropertyChangedSignal('Text'):Connect(function() if box.Text=='' then cursor,selection=1,-1 end end)
 local keys={{'a/b','fraction'},{'x²','square'},{'xⁿ','power'},{'√','root'},{'π','literal','pi'},{'( )','parens'},
 {'+','literal','+'},{'−','literal','-'},{'×','literal','*'},{'÷','literal','/'}}
 if scratch then
  keys={{'a/b','fraction'},{'x²','square'},{'xⁿ','power'},{'√','root'},{'π','literal','π'},{'( )','parens'},
   {'x','literal','x'},{'y','literal','y'},{'=','literal','='},{'≤','literal','≤'},{'≥','literal','≥'},{'±','literal','±'}}
 else table.insert(keys,{'←','left'});table.insert(keys,{'→','right'}) end
 for i,key in ipairs(keys) do
  local b=Instance.new('TextButton');b.Name='MathKey'..i;b.Text=key[1];b.LayoutOrder=i;b.BackgroundColor3=C.cream;b.BorderSizePixel=0;b.Font=Enum.Font.BuilderSansMedium;b.TextSize=18;b.TextColor3=C.ink;b.Parent=frame
  local corner=Instance.new('UICorner');corner.CornerRadius=UDim.new(0,5);corner.Parent=b
  b.Activated:Connect(function()
   if not box.TextEditable or not box.Visible then return end
   local text,pos
   if key[2]=='left' or key[2]=='right' then
    text=box.Text
    pos=math.max(1,math.min(#text+1,cursor+(key[2]=='left' and -1 or 1)))
    while pos>1 and pos<=#text and text:byte(pos)>=128 and text:byte(pos)<192 do pos=pos+(key[2]=='left' and -1 or 1) end
   else text,pos=Expression.insert(box.Text,cursor,selection,key[2],key[3]) end
   if not scratch and #text>Expression.MAX_LENGTH then return end
   box.Text=text;cursor,selection=pos,-1
   box:CaptureFocus();box.CursorPosition=pos;box.SelectionStart=-1
  end)
 end
 return frame
end
return Keypad
