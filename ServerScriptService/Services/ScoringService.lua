-- Pure scoring functions
-- Uses a bounded numeric parser
local Scoring = {}
local Expression = require(game:GetService('ReplicatedStorage').Modules.MathExpression)
Scoring.parseNumber = Expression.parse
function Scoring.score(item, response)
	if type(response) ~= 'string' or #response > 64 then return nil, 'Enter a valid answer.' end
	if item.choices then
		local index = ({A=1, B=2, C=3, D=4})[response]
		if not index or not item.choices[index] then return nil, 'Select one of the available choices.' end
		return item.choices[index] == item.correctAnswer
	end
	local value = Scoring.parseNumber(response)
	if value == nil then return nil, 'Enter a numeric expression such as 3/2, 2^3, or sqrt(9). Check parentheses and avoid division by zero.' end
	local answers = type(item.correctAnswer) == 'table' and item.correctAnswer or {item.correctAnswer}
	for _, answer in ipairs(answers) do
		local expected = assert(Scoring.parseNumber(tostring(answer)), 'Invalid authored numeric key')
		if math.abs(value - expected) <= (item.numericTolerance or 1e-9) then return true end
	end
	return false
end
return Scoring
