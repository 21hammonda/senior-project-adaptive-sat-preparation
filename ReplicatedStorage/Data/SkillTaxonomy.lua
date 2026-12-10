-- SkillTaxonomy.lua
-- important: starter data, mirrors SAT_Skill_Taxonomy_and_Item_Metadata.xlsx (Sheet 1: Skill Taxonomy)
-- Source: College Board "What Are Content Domains?" (satsuite.collegeboard.org/practice/content-domains)

local SkillTaxonomy = {}

-- Domains: metadata about each of the 8 official content domains.
SkillTaxonomy.Domains = {
	["ALG"] = {
		section = "Math",
		name = "Algebra",
		approxWeight = "26-30%",
		questionCount = "12-14 questions",
		difficulty = "Medium",
	},
	["ADV"] = {
		section = "Math",
		name = "Advanced Math",
		approxWeight = "26-30%",
		questionCount = "12-14 questions",
		difficulty = "Hard",
	},
	["PSDA"] = {
		section = "Math",
		name = "Problem-Solving and Data Analysis",
		approxWeight = "13-17%",
		questionCount = "12-14 questions",
		difficulty = "Medium",
	},
	["GEO"] = {
		section = "Math",
		name = "Geometry and Trigonometry",
		approxWeight = "13-17%",
		questionCount = "12-14 questions",
		difficulty = "Easy",
	},
	["CS"] = {
		section = "Reading and Writing",
		name = "Craft and Structure",
		approxWeight = "28%",
		questionCount = "12-14 questions",
		difficulty = "Medium",
	},
	["II"] = {
		section = "Reading and Writing",
		name = "Information and Ideas",
		approxWeight = "26%",
		questionCount = "12-19 questions",
		difficulty = "Hard",
	},
	["SEC"] = {
		section = "Reading and Writing",
		name = "Standard English Conventions",
		approxWeight = "26%",
		questionCount = "12-14 questions",
		difficulty = "Medium",
	},
	["EOI"] = {
		section = "Reading and Writing",
		name = "Expression of Ideas",
		approxWeight = "20%",
		questionCount = "6-7 questions",
		difficulty = "Easy",
	},
}

-- Skills: one entry per official Level-3 skill, keyed by stable Skill ID.
-- displayName is the student-facing label (use this in UI, never the officialName).
SkillTaxonomy.Skills = {
	["M-ALG-01"] = {
		domainCode = "ALG",
		officialName = "Linear equations in 1 variable",
		displayName = "Solving One-Variable Linear Equations",
	},
	["M-ALG-02"] = {
		domainCode = "ALG",
		officialName = "Linear equations in 2 variables",
		displayName = "Writing & Reading Linear Equations",
	},
	["M-ALG-03"] = {
		domainCode = "ALG",
		officialName = "Linear functions",
		displayName = "Linear Functions & Their Graphs",
	},
	["M-ALG-04"] = {
		domainCode = "ALG",
		officialName = "Systems of 2 linear equations in 2 variables",
		displayName = "Solving Systems of Equations",
	},
	["M-ALG-05"] = {
		domainCode = "ALG",
		officialName = "Linear inequalities in 1 or 2 variables",
		displayName = "Solving & Graphing Inequalities",
	},
	["M-ADV-01"] = {
		domainCode = "ADV",
		officialName = "Equivalent expressions",
		displayName = "Rewriting & Simplifying Expressions",
	},
	["M-ADV-02"] = {
		domainCode = "ADV",
		officialName = "Nonlinear equations in 1 variable",
		displayName = "Solving Nonlinear Equations (One Variable)",
	},
	["M-ADV-03"] = {
		domainCode = "ADV",
		officialName = "Systems of equations in 2 variables",
		displayName = "Solving Nonlinear Systems of Equations",
	},
	["M-ADV-04"] = {
		domainCode = "ADV",
		officialName = "Nonlinear functions",
		displayName = "Nonlinear Functions & Their Graphs",
	},
	["M-PSDA-01"] = {
		domainCode = "PSDA",
		officialName = "Ratios, rates, proportional relationships, and units",
		displayName = "Ratios, Rates & Unit Conversion",
	},
	["M-PSDA-02"] = {
		domainCode = "PSDA",
		officialName = "Percentages",
		displayName = "Percent Problems",
	},
	["M-PSDA-03"] = {
		domainCode = "PSDA",
		officialName = "One-variable data: distributions and measures of center and spread",
		displayName = "Describing One-Variable Data",
	},
	["M-PSDA-04"] = {
		domainCode = "PSDA",
		officialName = "Two-variable data: models and scatterplots",
		displayName = "Reading Scatterplots & Trend Lines",
	},
	["M-PSDA-05"] = {
		domainCode = "PSDA",
		officialName = "Probability and conditional probability",
		displayName = "Probability",
	},
	["M-PSDA-06"] = {
		domainCode = "PSDA",
		officialName = "Inference from sample statistics and margin of error",
		displayName = "Making Inferences from Samples",
	},
	["M-PSDA-07"] = {
		domainCode = "PSDA",
		officialName = "Evaluating statistical claims: observational studies and experiments",
		displayName = "Evaluating Study Design & Claims",
	},
	["M-GEO-01"] = {
		domainCode = "GEO",
		officialName = "Area and volume",
		displayName = "Area & Volume",
	},
	["M-GEO-02"] = {
		domainCode = "GEO",
		officialName = "Lines, angles, and triangles",
		displayName = "Lines, Angles & Triangles",
	},
	["M-GEO-03"] = {
		domainCode = "GEO",
		officialName = "Right triangles and trigonometry",
		displayName = "Right-Triangle Trigonometry",
	},
	["M-GEO-04"] = {
		domainCode = "GEO",
		officialName = "Circles",
		displayName = "Circles",
	},
	["RW-CS-01"] = {
		domainCode = "CS",
		officialName = "Words in Context",
		displayName = "Figuring Out Word Meaning from Context",
	},
	["RW-CS-02"] = {
		domainCode = "CS",
		officialName = "Text Structure and Purpose",
		displayName = "Understanding How a Passage Is Built",
	},
	["RW-CS-03"] = {
		domainCode = "CS",
		officialName = "Cross-Text Connections",
		displayName = "Comparing Two Passages",
	},
	["RW-II-01"] = {
		domainCode = "II",
		officialName = "Central Ideas and Details",
		displayName = "Finding the Main Idea & Key Details",
	},
	["RW-II-02"] = {
		domainCode = "II",
		officialName = "Inferences",
		displayName = "Drawing Logical Inferences",
	},
	["RW-II-03"] = {
		domainCode = "II",
		officialName = "Command of Evidence",
		displayName = "Choosing Evidence to Support a Claim",
	},
	["RW-SEC-01"] = {
		domainCode = "SEC",
		officialName = "Boundaries",
		displayName = "Fixing Run-ons, Fragments & Punctuation",
	},
	["RW-SEC-02"] = {
		domainCode = "SEC",
		officialName = "Form, Structure, and Sense",
		displayName = "Grammar Rules (Verbs, Pronouns, Modifiers)",
	},
	["RW-EOI-01"] = {
		domainCode = "EOI",
		officialName = "Rhetorical Synthesis",
		displayName = "Combining Notes into One Sentence",
	},
	["RW-EOI-02"] = {
		domainCode = "EOI",
		officialName = "Transitions",
		displayName = "Choosing the Right Transition Word",
	},
}

-- Convenience: list of all skill IDs in one domain, in official order.
function SkillTaxonomy.getSkillsInDomain(domainCode)
	local ids = {}
	for id, skill in pairs(SkillTaxonomy.Skills) do
		if skill.domainCode == domainCode then
			table.insert(ids, id)
		end
	end
	table.sort(ids)
	return ids
end

return SkillTaxonomy