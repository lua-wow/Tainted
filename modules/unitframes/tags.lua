local _, ns = ...
local oUF = ns.oUF or _G.oUF
assert(oUF, "JasjeUI was unable to locate oUF install.")

local E, L = ns.E, ns.L

-- Blizzard
local DEAD = _G.DEAD or "Dead"

local UnitReaction = _G.UnitReaction
local UnitIsPlayer = _G.UnitIsPlayer
local UnitEffectiveLevel = _G.UnitEffectiveLevel
local UnitName = _G.UnitName
local UnitHealth = _G.UnitHealth
local UnitPower = _G.UnitPower
local GetDifficultyColor = _G.GetDifficultyColor
local GetQuestDifficultyColor = _G.GetQuestDifficultyColor
local UnitIsGroupLeader = _G.UnitIsGroupLeader
local UnitIsGroupAssistant = _G.UnitIsGroupAssistant
local UnitIsRaidOfficer = _G.UnitIsRaidOfficer
local UnitClassification = _G.UnitClassification
local issecretvalue = _G.issecretvalue

-- secret booleans (Midnight) can't be tested; treat them as false
local function IsTrue(value)
    return not (issecretvalue and issecretvalue(value)) and value
end

-- Constants
local GHOST = L.GHOST or "Ghost"

--------------------------------------------------
-- Tags
--------------------------------------------------
local events = {
    -- health
    ["curhp"]           = "UNIT_HEALTH UNIT_MAXHEALTH",
    -- ["maxhp"]           = "UNIT_MAXHEALTH",
    -- power
    ["curpp"]           = "UNIT_POWER_UPDATE UNIT_MAXPOWER",
    -- ["maxpp"]           = "UNIT_MAXPOWER",
    -- names
    ["name"]            = "UNIT_NAME_UPDATE",
    ["nameshort"]       = "UNIT_NAME_UPDATE PARTY_LEADER_CHANGED GROUP_ROSTER_UPDATE",
    ["namemedium"]      = "UNIT_NAME_UPDATE",
    ["namelong"]        = "UNIT_NAME_UPDATE",
    -- colors
    ["healthcolor"]     = "UNIT_HEALTH UNIT_MAXHEALTH",
    ["namecolor"]       = "UNIT_POWER_UPDATE",
    ["hostility"]       = "UNIT_POWER_UPDATE",
    ["difficulty"]      = "UNIT_FACTION UNIT_LEVEL PLAYER_LEVEL_UP",
    -- others
    ["classification"]  = "UNIT_CLASSIFICATION_CHANGED",
    ["dead"]            = "UNIT_HEALTH",
    -- ["afk"]             = "PLAYER_FLAGS_CHANGED",
}

local tags = {
    -- health
    ["curhp"] = function(unit)
        return E.ShortValue(UnitHealth(unit))
    end,
    -- ["maxhp"] = function(unit)
    --     local value = UnitHealthMax(unit)
    --     return E.ShortValue(value)
    -- end,
    -- power
    ["curpp"] = function(unit)
        return E.ShortValue(UnitPower(unit))
    end,
    -- ["maxpp"] = function(unit)
    --     local value = UnitPowerMax(unit)
    --     return E.ShortValue(value)
    -- end,
    -- names
    ["name"] = function(unit, r)
        local name = E.GetUnitName(unit or r) or "???"
        return name
    end,
    ["nameshort"] = function(unit)
        local name = UnitName(unit) or "???"
        local isLeader = IsTrue(UnitIsGroupLeader(unit))
        local isAssistant = IsTrue(UnitIsGroupAssistant(unit)) or IsTrue(UnitIsRaidOfficer(unit))
        local assist = isAssistant and "[A] " or ""
        local lead = isLeader and "[L] " or ""
        -- secret names can't be concatenated or truncated
        if (issecretvalue and issecretvalue(name)) then
            return C_StringUtil.WrapString(name, lead .. assist)
        end
        return E.UTF8Sub(lead .. assist .. name, 10, false)
    end,
    ["namemedium"] = function(unit)
        local value = E.GetUnitName(unit) or "???"
        return E.UTF8Sub(value, 20, true)
    end,
    ["namelong"] = function(unit)
        local value = E.GetUnitName(unit) or "???"
        return E.UTF8Sub(value, 25, true)
    end,
    -- colors
    ["healthcolor"] = function(unit)
        local color = oUF.colors.health
        -- return "|c" .. color.hex
        return color:GenerateHexColorMarkup()
    end,
    ["namecolor"] = function(unit)
        local reaction = UnitReaction(unit, "player")
        if (UnitIsPlayer(unit)) then
            return _TAGS["raidcolor"](unit)
        elseif (reaction) then
            local color = oUF.colors.reaction[reaction]
            -- return "|c" .. color.hex
            return color:GenerateHexColorMarkup()
        else
            -- return "|c" .. E.colors.white.hex
            return E.colors.white:GenerateHexColorMarkup()
        end
    end,
    ["hostility"] = function(unit)
        local reaction = UnitReaction(unit, "player")
        local color = oUF.colors.reaction[reaction] or E.colors.white
        return color:GenerateHexColorMarkup()
    end,
    ["difficulty"] = function(unit)
        local level = UnitEffectiveLevel(unit)
        local color
        if E.isStandard and level > 0 then
            color = GetDifficultyColor(C_PlayerInfo.GetContentDifficultyCreatureForPlayer(unit))
        else
            -- "??" units have level -1
            level = (level > 0) and level or 999
            color = E.isCamelot and E.GetRelativeDifficultyColor(UnitEffectiveLevel("player"), level)
                or GetQuestDifficultyColor(level)
        end
        return ("|cff%.2x%.2x%.2x"):format(color.r * 255, color.g * 255, color.b * 255)
    end,
    -- others
    ["classification"] = function(unit)
        local classification = UnitClassification(unit)
        return E.GetClassification(classification) or ""
    end,
    ["dead"] = function(unit)
        if UnitIsDead(unit) then
			return DEAD
		elseif UnitIsGhost(unit) then
			return GHOST
		end
    end,
    -- ["afk"] = function(unit)
    --     if UnitIsAFK(unit) then
    --         return CHAT_FLAG_AFK
    --     end
    -- end
}

-- stable for edit addons (#11): call before PLAYER_LOGIN, frames compile their tags when built
function E:AddTag(name, method, events)
    oUF.Tags.Events[name] = events
    oUF.Tags.Methods[name] = method
end

for tag, method in next, tags do
    E:AddTag(tag, method, events[tag])
end
