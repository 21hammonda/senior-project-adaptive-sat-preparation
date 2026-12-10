-- Six existing original items checked for this functional demonstration
-- The larger draft spreadsheet is intentionally not imported here
local Bank = require(script.Parent.ItemBank)
local specs = {
	{'M-ALG-01-0001', 'Linear equations',
		'Subtract 5 from both sides: 3x = 15. Divide by 3: x = 5. Check: 3(5) + 5 = 20.',
		'Apply the same operation to both sides.',
		'A: 3 does not satisfy the equation. C: 15 is 3x, not x. D: Adding 5 gives 25, but you must subtract 5.'},
	{'M-ALG-01-0002', 'Linear equations',
		'Divide both sides by 2: x - 4 = 5. Add 4: x = 9. Check: 2(9 - 4) = 10.',
		'Undo the outside operation, then isolate the variable.',
		'Stopping at 5 gives the value of x - 4, not x.'},
	{'RW-II-02-0001', 'Supported inferences',
		'The shoppers with a deadline purchased sooner on average. This supports the limited conclusion that time constraints can influence decision speed.',
		'Choose the conclusion supported by the evidence without adding new claims.',
		'B: The study does not establish that discounts have no effect. C: It does not report dislike of codes. D: It does not compare amounts spent.'},
	{'M-ALG-02-0001', 'Linear equations in two variables',
		'Write y = 3x + b. Substitute (2, 5): 5 = 6 + b, so b = -1. The equation is y = 3x - 1.',
		'Use a known point to find the intercept after identifying the slope.',
		'B, C, and D give y values of 7, 11, and 1 when x = 2. None passes through (2, 5).'},
	{'M-ALG-03-0001', 'Evaluating functions',
		'Substitute 3 for x: f(3) = -2(3) + 7 = -6 + 7 = 1.',
		'Substitute into the whole expression and apply multiplication before addition.',
		'The negative sign belongs to the coefficient -2; multiplying by 3 gives -6.'},
	{'RW-EOI-02-0001', 'Transitions',
		'The failed stress test led the team to revise its design. Consequently signals this cause-and-result relationship.',
		'Identify the relationship between ideas before choosing a transition.',
		'For example introduces an example; In other words restates an idea; Similarly introduces a comparison. None expresses the result here.'},
}
local items = {}
for _, spec in ipairs(specs) do
	local source = assert(Bank.getItemById(spec[1]), 'Missing pilot item')
	local item = {}
	for key, value in pairs(source) do item[key] = value end
	item.skillLabel, item.explanation, item.takeaway, item.errorExplanation = spec[2], spec[3], spec[4], spec[5]
	table.insert(items, item)
end
return items
