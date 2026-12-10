-- Render the 15 authored graphs without requiring uploaded Roblox image assets
local Renderer = {}
local function mark(parent, x, y, color, size)
	local dot = Instance.new('Frame')
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.fromScale(x, y)
	dot.Size = UDim2.fromOffset(size, size)
	dot.BackgroundColor3 = color
	dot.BorderSizePixel = 0
	local corner = Instance.new('UICorner')
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = dot
	dot.Parent = parent
end
local function text(parent, value, x, y, width)
	local label = Instance.new('TextLabel')
	label.Position = UDim2.fromScale(x, y)
	label.Size = UDim2.new(width or 0.15, 0, 0, 22)
	label.BackgroundTransparency = 1
	label.TextSize = 14
	label.Font = Enum.Font.BuilderSans
	label.Text = value
	label.Parent = parent
end
local function plot(parent, x, y, xmin, xmax, ymin, ymax, color, size)
	mark(parent, 0.1 + 0.8 * (x - xmin)/(xmax - xmin),
		0.88 - 0.72 * (y - ymin)/(ymax - ymin), color, size)
end
local blue, brown = Color3.fromRGB(38, 106, 159), Color3.fromRGB(173, 91, 38)
function Renderer.render(parent, id)
	for _, child in ipairs(parent:GetChildren()) do child:Destroy() end
	parent.Visible = id ~= nil
	if not id then return end
	parent.BackgroundColor3 = Color3.fromRGB(255,255,255)
	parent.BorderSizePixel = 1
	local kind, number = id:match('^([NDS])([1-5])$')
	if not kind then return end
	local j = tonumber(number)
	text(parent, 'Figure ' .. id, 0.02, 0.01, 0.3)
	local horizontal = Instance.new('Frame')
	horizontal.Position, horizontal.Size = UDim2.fromScale(0.1, 0.88), UDim2.new(0.8,0,0,1)
	horizontal.BackgroundColor3, horizontal.Parent = Color3.fromRGB(90,90,90), parent
	local vertical = Instance.new('Frame')
	vertical.Position, vertical.Size = UDim2.fromScale(0.1, 0.16), UDim2.new(0,1,0.72,0)
	vertical.BackgroundColor3, vertical.Parent = Color3.fromRGB(90,90,90), parent
	if kind == 'N' then
		local settings = {{0,1},{0,0},{0,-1},{1,2},{-1,-2}}
		local shift, height = settings[j][1], settings[j][2]
		for step=0,160 do
			local x = -4 + step * 0.05
			local y = (x - shift)^2
			if y <= 8 then plot(parent,x,y,-4,4,-3,8,blue,4) end
			plot(parent,x,height,-4,4,-3,8,brown,3)
		end
		text(parent, 'Blue: curve   Brown: horizontal line', 0.15, 0.91, 0.75)
	elseif kind == 'D' then
		local freq = {j+1,2,j+2,3,1}
		for x=0,4 do
			text(parent, tostring(x), 0.08 + 0.2*x, 0.89, 0.05)
			for y=1,freq[x+1] do plot(parent,x,y,0,4,0,8,blue,10) end
		end
		text(parent, 'Books read • one dot per student', 0.25, 0.02, 0.65)
	elseif kind == 'S' then
		local settings = {{2,3},{-1,12},{3,1},{-2,20},{1,6}}
		local noise = {0.5,-0.4,0.3,-0.6,0.4,-0.2}
		local slope, intercept = settings[j][1], settings[j][2]
		for x=1,6 do
			plot(parent,x,slope*x+intercept+noise[x],0,7,0,24,blue,10)
		end
		text(parent, 'Paired observations', 0.25, 0.02, 0.55)
	end
end
return Renderer
