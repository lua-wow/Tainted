local _, ns = ...
local E, C, A = ns.E, ns.C, ns.A

-- Lua
local floor = math.floor
local infinity = math.huge

-- Blizzard
local issecretvalue = _G.issecretvalue
local AbbreviateNumbers = _G.AbbreviateNumbers
local CreateAbbreviateConfig = _G.CreateAbbreviateConfig

local round = function(value)
	return floor(value + 0.5)
end

-- b/m/k with one decimal (significandDivisor * fractionDivisor = breakpoint), built once
local SHORT = {
	config = CreateAbbreviateConfig({
		{ breakpoint = 1E9, abbreviation = "b", significandDivisor = 1E8, fractionDivisor = 10, abbreviationIsGlobal = false },
		{ breakpoint = 1E6, abbreviation = "m", significandDivisor = 1E5, fractionDivisor = 10, abbreviationIsGlobal = false },
		{ breakpoint = 1E3, abbreviation = "k", significandDivisor = 1E2, fractionDivisor = 10, abbreviationIsGlobal = false },
	})
}

-- return short value of a number; a secret value (Midnight) returns a secret string, same format
E.ShortValue = function(value)
	return AbbreviateNumbers(value, SHORT)
end

-- format seconds to minutes, hours or days
E.FormatTime = function(value)
	value = tonumber(value)
	if (not value or value == infinity) then return end

	local day, hour, minute = 86400, 3600, 60

	if (value >= day) then
		return format("%dd", ceil(value / day))
	elseif (value >= hour) then
		return format("%dh", ceil(value / hour))
	elseif (value >= minute) then
		return format("%dm", ceil(value / minute))
	elseif (value >= minute / 12) then
		return ceil(value)
	end
	return format("%.1f", value)
end

E.UTF8Sub = function(value, i, dots)
	if not value then return end

	-- secret strings (Midnight) can't be measured or sliced; return them untruncated
	if (issecretvalue and issecretvalue(value)) then
		return value
	end

	local bytes = value:len()
	if (bytes <= i) then
		return value
	else
		local length, position = 0, 1
		while(position <= bytes) do
			length = length + 1
			local c = value:byte(position)
			if (c > 0 and c <= 127) then
				position = position + 1
			elseif (c >= 192 and c <= 223) then
				position = position + 2
			elseif (c >= 224 and c <= 239) then
				position = position + 3
			elseif (c >= 240 and c <= 247) then
				position = position + 4
			else
				-- malformed byte: skip it so the scan keeps advancing
				position = position + 1
			end
			if (length == i) then break end
		end

		if (length == i and position <= bytes) then
			return value:sub(1, position - 1) .. (dots and "..." or "")
		else
			return value
		end
	end
end

--[[ Function: E.CalcSegmentsSizes(num, width, spacing)
    Calculates the sizes of segmented elements with equal spacing.

    * num     - Number of segments to divide the width into.
    * width   - Total width to be divided among segments and spacing.
    * spacing - Spacing between each segment.

    Returns a table of sizes where each segment, separated by spacing,
    sums up to the given width while ensuring each segment size is an integer.
--]]
E.CalcSegmentsSizes = function(num, width, spacing)
    -- Calculate the base size of each segment without spacing
    local baseSize = floor((width - (num - 1) * spacing) / num)
    
    -- Calculate the remainder left after distributing base sizes
    local remainder = floor(width - (baseSize * num) - ((num - 1) * spacing))
    
    -- Initialize the table to store segment sizes
    local sizes = {}
    
    -- Assign base sizes to segments
    for i = 1, num do
        sizes[i] = baseSize
    end
    
    -- Distribute remainder across segments to ensure sum equals width
    for i = 1, remainder do
        sizes[i] = sizes[i] + 1
    end
    
    return sizes
end

--[[ Function: E.CalcSegmentsNumber(width, size, spacing)
    Calculate the number of segmented elements with equal spacing and containted in a element of width.

    * width   - Total width to be divided among segments and spacing.
    * size 	  - Segment size.
    * spacing - Spacing between each segment.

    Returns an integer.
--]]
E.CalcSegmentsNumber = function(width, size, spacing)
	return floor((width + spacing) / (size + spacing))
end

local CLASSIFICATION_SYMBOLS = {
	worldboss = "B",
	rareelite = "R+",
	elite = "+",
	rare = "R",
	minus = "-",
}

--[[ Function: E.GetClassification(value)
    Returns a classification symbol based on unit classification.

    * value   - unit classification from `UnitClassification(unit)`.

    Returns an string.
--]]
E.GetClassification = function(value)
	local color = E.colors.classification[value]
	local symbol = CLASSIFICATION_SYMBOLS[value] or ""
	if (color) then
		return color:WrapTextInColorCode(symbol) .. " "
	end
	return symbol ~= "" and symbol .. " " or ""
end

-- Forever: UnitName returns the surname separately; a secret name can't be joined
E.GetUnitName = function(unit)
	if E.isCamelot and not C_Secrets.ShouldUnitIdentityBeSecret(unit) then
		return NameUtil.GetFullNameWithoutRealm(UnitNameUnmodified(unit))
	end
	return (UnitName(unit))
end

E.Round = round
