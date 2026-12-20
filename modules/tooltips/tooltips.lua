local _, ns = ...
local E, C, L, A = ns.E, ns.C, ns.L, ns.A

-- Blizzard
local GetGuildInfo = _G.GetGuildInfo
local GetItemQualityColor = _G.C_Item.GetItemQualityColor
local GetPetHappiness = _G.GetPetHappiness  -- only classic
local GetNumSkillLines = _G.GetNumSkillLines  -- only classic
local GetSkillLineInfo = _G.GetSkillLineInfo  -- only classic
local UnitCanAttack = _G.UnitCanAttack
local UnitClass = _G.UnitClass
local UnitEffectiveLevel = _G.UnitEffectiveLevel
local UnitExists = _G.UnitExists
local UnitHealth = _G.UnitHealth
local UnitHealthMax = _G.UnitHealthMax
local UnitIsAFK = _G.UnitIsAFK
local UnitIsBattlePet = _G.UnitIsBattlePet
local UnitIsConnected = _G.UnitIsConnected
local UnitIsDead = _G.UnitIsDead
local UnitIsDeadOrGhost = _G.UnitIsDeadOrGhost
local UnitIsDND = _G.UnitIsDND
local UnitIsGhost = _G.UnitIsGhost
local UnitIsPlayer = _G.UnitIsPlayer
local UnitLevel = _G.UnitLevel
local UnitName = _G.UnitName
local UnitPlayerControlled = _G.UnitPlayerControlled
local UnitPVPName = _G.UnitPVPName
local UnitRace = _G.UnitRace
local UnitReaction = _G.UnitReaction
local TooltipDataProcessor = _G.TooltipDataProcessor
local GetQuestDifficultyColor = _G.GetQuestDifficultyColor
local FACTION_BAR_COLORS = _G.FACTION_BAR_COLORS
local issecretvalue = _G.issecretvalue
local ShouldUnitIdentityBeSecret = C_Secrets and C_Secrets.ShouldUnitIdentityBeSecret
local C_SkillInfo = _G.C_SkillInfo  -- only forever

--------------------------------------------------
-- Tooltips
--------------------------------------------------
if not C.tooltips.enabled then return end



local IN_BAG = E.colors.yellow:WrapTextInColorCode(L.IN_BAG) .. " %d"
local TARGET = E.colors.yellow:WrapTextInColorCode(_G.TARGET .. ":") .. " %s"
local STATUS = E.colors.gray:WrapTextInColorCode("<%s> ")
local AFK = STATUS:format(_G.AFK or "AFK")
local DND = STATUS:format(_G.DND or "DND")
local DEAD = STATUS:format(_G.DEAD or "Dead")
local GHOST = STATUS:format(L.GHOST or "Ghost")
local OFFLINE = STATUS:format(L.OFFLINE or "Offline")
local NAME_FORMAT = "%s%s"
local PLAYER_LEVEL = "%s %s (" .. _G.PLAYER .. ")"
local BATTLE_PET_LEVEL = "%s %s%s"
local CREATURE_LEVEL = "%s %s"

local function IsSecret(value)
    return issecretvalue and issecretvalue(value)
end

-- name, class, race and GUID are secret together; the token itself can be secret on mainline
local function IsSecretUnit(unit)
    return IsSecret(unit) or (ShouldUnitIdentityBeSecret and ShouldUnitIdentityBeSecret(unit))
end

local function GetTooltipLine(tooltip, offset, pattern)
    for i = offset, tooltip:NumLines() do
        local text = _G["GameTooltipTextLeft" .. i]:GetText()
        if text and not IsSecret(text) and text:match(pattern) then
            return _G["GameTooltipTextLeft" .. i], i + 1
        end
    end
end

-- mainline: tooltip data lines carry their type and the index they were added at
local function GetDataLine(data, lineType)
    for _, line in ipairs(data.lines) do
        if line.type == lineType and line.lineIndex then
            return _G["GameTooltipTextLeft" .. line.lineIndex], line.lineIndex + 1
        end
    end
end

local function GetDifficultyColor(unit, level)
    if C_PlayerInfo and C_PlayerInfo.GetContentDifficultyCreatureForPlayer then
        local difficulty = C_PlayerInfo.GetContentDifficultyCreatureForPlayer(unit) or "none"
        return E.colors.difficulty[difficulty] or E.colors.white
    else
        local a, b = GetQuestDifficultyColor(level)
        return E:CreateColor(a.r, a.g, a.b)
    end
end

local tooltip_proto = {}

do
    local statusbar_proto = {}

    function statusbar_proto:OnValueChanged()
        local _, unit = self:GetParent():GetUnit()
        -- a secret token can't be passed to unit APIs by addon code; health is secret on mainline,
        -- so it's only formatted, never tested or concatenated
        if not unit or IsSecret(unit) or not self.Text then return end

        if UnitIsDeadOrGhost(unit) then
            self.Text:SetText(DEAD)
        else
            self.Text:SetFormattedText("%s / %s", E.ShortValue(UnitHealth(unit)), E.ShortValue(UnitHealthMax(unit)))
        end
        self.Text:Show()
    end

    function tooltip_proto:UpdateStatusBar()
        local element = Mixin(_G.GameTooltipStatusBar, statusbar_proto)
        element:ClearAllPoints()
        element:SetPoint("BOTTOMLEFT", element:GetParent(), "TOPLEFT", 0, 3)
        element:SetPoint("BOTTOMRIGHT", element:GetParent(), "TOPRIGHT", 0, 3)
        element:SetHeight(5)
        element:SetStatusBarTexture(C.tooltips.texture)
        element:CreateBackdrop()
        element:SetScript("OnValueChanged", element.OnValueChanged)

        if not element.Text then
            local fontObject = E.GetFont(C.tooltips.font)

            local text = element:CreateFontString(nil, "OVERLAY")
            text:SetFontObject(fontObject)
            text:SetPoint("CENTER", element, "CENTER", 0, 6)
            element.Text = text
        end
    end
end

local function SetUnitColor(color)
    local GameTooltip = _G.GameTooltip
    if GameTooltip.Backdrop then
        GameTooltip.Backdrop:SetBackdropBorderColor(color.r, color.g, color.b)
    end

    local GameTooltipStatusBar = _G.GameTooltipStatusBar
    GameTooltipStatusBar:SetStatusBarColor(color.r, color.g, color.b)
    if GameTooltipStatusBar.Backdrop then
        GameTooltipStatusBar.Backdrop:SetBackdropBorderColor(color.r, color.g, color.b)
    end
end

local GameTooltip_UnitColor = function(unit)
    -- a secret token can only be passed to unit APIs by untainted code: keep the default border
    if IsSecret(unit) then return end

    local color = E.colors.white

    if UnitPlayerControlled(unit) then
        if UnitCanAttack(unit, "player") and UnitCanAttack("player", unit) then
            -- hostile players are red
            color = E.colors.reaction[2]
        elseif UnitCanAttack("player", unit) then
            -- players we can attack but which are not hostile are yellow
            color = E.colors.reaction[4]
        elseif not IsSecretUnit(unit) then
            local _, class = UnitClass(unit)
            if class then
                color = E.colors.class[class]
            end
        end
    else
        local reaction = UnitReaction(unit, "player");
        if reaction then
            color = E.colors.reaction[reaction]
        else
            color = C.general.border.color
        end
    end

    SetUnitColor(color)

    return color.r, color.g, color.b;
end

-- secret token: Blizzard's GameTooltip_UnitColor ran untainted and left a FACTION_BAR_COLORS
-- entry (or white, no reaction) on the name line; map it back to our reaction colors
local function GetSecretUnitColor(data)
    for _, line in ipairs(data.lines) do
        if line.type == Enum.TooltipDataLineType.UnitName then
            local color = line.leftColor
            if not color then return end

            -- usually the color itself is secret: it can't be mapped, only passed to the color setters
            if IsSecret(color.r) then return color end

            for reaction, factionColor in ipairs(FACTION_BAR_COLORS) do
                if color:IsRGBEqualTo(factionColor) then
                    return E.colors.reaction[reaction]
                end
            end
            -- white: no reaction, keep the cleared colors
            return
        end
    end
end

local OnTooltipCleared = function(tooltip)
    local borderColor = C.general.border.color
    local statusbarColor = E:CreateColor(0, 1, 0)

    if tooltip.Backdrop then
        tooltip.Backdrop:SetBackdropBorderColor(borderColor.r, borderColor.g, borderColor.b)
    end

    -- the health bar belongs to GameTooltip only
    local GameTooltipStatusBar = _G.GameTooltipStatusBar
    if tooltip == _G.GameTooltip and GameTooltipStatusBar then
        GameTooltipStatusBar:SetStatusBarColor(statusbarColor.r, statusbarColor.g, statusbarColor.b)
        
        if GameTooltipStatusBar.Text then
            GameTooltipStatusBar.Text:Hide()
        end

        if GameTooltipStatusBar.Backdrop then
            GameTooltipStatusBar.Backdrop:SetBackdropBorderColor(borderColor.r, borderColor.g, borderColor.b)
        end
    end
end

local GetTooltipItemLink = function(tooltip)
    if tooltip.GetItem then
        local name, link, id = tooltip:GetItem()
        return id, link, nil
    elseif tooltip.GetTooltipData then
        local data = tooltip:GetTooltipData()
        if data then
            return data.id, C_Item.GetItemLinkByGUID(data.guid), data.guid
        end
    end
    return nil, nil, nil
end

local SetItemBorderColor = function(tooltip, quality)
    if not tooltip.Backdrop then return end

    if quality then
        local r, g, b = GetItemQualityColor(quality)
        tooltip.Backdrop:SetBackdropBorderColor(r, g, b)
    else
        local color = C.general.backdrop.color
        tooltip.Backdrop:SetBackdropBorderColor(color.r, color.g, color.b)
    end
end

local SetItemTooltipBorderColorByQuality = function(tooltip)
    if not tooltip then return end

    local itemID, itemLink, itemGUID = GetTooltipItemLink(tooltip)

    if itemLink then
        local _, _, quality, itemLevel, _, itemType, itemSubtype, _, _, _, _, _, _, _, _, _, isCraftingReagent = C_Item.GetItemInfo(itemLink)
        SetItemBorderColor(tooltip, quality)
    end
end

local SetQuantityInBag = function(tooltip, id)
    local count = C_Item.GetItemCount(id)
    if count and count > 0 then
        tooltip:AddLine(" ")
        tooltip:AddLine(IN_BAG:format(count), 1.0, 1.0, 1.0)
    end
end

-- weapon skills exist on Forever (skill IDs) and Era (skill names only); not on Cata+ clients
local GetWeaponSkillInfo

if E.isCamelot and C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID then
    -- Blizzard's WEAPON_SUBCLASS_TO_SKILL_ID (Camelot/PaperDollFrameStats.lua) is file-local
    local SKILL_IDS = {
        [Enum.ItemWeaponSubclass.Sword1H] = 43,
        [Enum.ItemWeaponSubclass.Axe1H] = 44,
        [Enum.ItemWeaponSubclass.Bows] = 45,
        [Enum.ItemWeaponSubclass.Guns] = 46,
        [Enum.ItemWeaponSubclass.Mace1H] = 54,
        [Enum.ItemWeaponSubclass.Sword2H] = 55,
        [Enum.ItemWeaponSubclass.Staff] = 136,
        [Enum.ItemWeaponSubclass.Mace2H] = 160,
        [Enum.ItemWeaponSubclass.Axe2H] = 172,
        [Enum.ItemWeaponSubclass.Dagger] = 173,
        [Enum.ItemWeaponSubclass.Thrown] = 176,
        [Enum.ItemWeaponSubclass.Crossbow] = 226,
        [Enum.ItemWeaponSubclass.Wand] = 228,
        [Enum.ItemWeaponSubclass.Polearm] = 229,
        [Enum.ItemWeaponSubclass.Unarmed] = 162,
    }

    GetWeaponSkillInfo = function(subclassID)
        local id = SKILL_IDS[subclassID]
        local info = id and C_SkillInfo.GetSkillLineInfoByID(id)
        if info then
            return info.name, info.rank, info.modifier, info.maxRank
        end
    end
elseif E.isVanilla and GetSkillLineInfo then
    -- one-handed subclass names differ from their skill names; the others match (enUS; other locales unverified)
    local SKILL_NAMES = {
        [Enum.ItemWeaponSubclass.Sword1H] = L.WEAPON_SKILL_SWORDS,
        [Enum.ItemWeaponSubclass.Axe1H] = L.WEAPON_SKILL_AXES,
        [Enum.ItemWeaponSubclass.Mace1H] = L.WEAPON_SKILL_MACES,
    }

    -- skill name -> skill line index; rebuilt on the next hover after the skill lines change
    local skills

    local frame = CreateFrame("Frame")
    frame:RegisterEvent("SKILL_LINES_CHANGED")
    frame:SetScript("OnEvent", function()
        skills = nil
    end)

    GetWeaponSkillInfo = function(subclassID)
        if not skills then
            skills = {}
            for index = 1, GetNumSkillLines() do
                local name, isHeader = GetSkillLineInfo(index)
                if name and not isHeader then
                    skills[name] = index
                end
            end
        end

        local name = SKILL_NAMES[subclassID] or C_Item.GetItemSubClassInfo(Enum.ItemClass.Weapon, subclassID)
        local index = name and skills[name]
        if index then
            -- collapsing a header shifts the indexes, maybe without SKILL_LINES_CHANGED (unverified)
            local skillName, _, _, rank, _, modifier, maxRank = GetSkillLineInfo(index)
            if skillName == name then
                return name, rank, modifier, maxRank
            end
            skills = nil
        end
    end
end

local SetWeaponSkill = function(tooltip, link)
    local _, _, _, _, _, classID, subclassID = C_Item.GetItemInfoInstant(link)
    if classID ~= Enum.ItemClass.Weapon then return end

    local name, rank, modifier, maxRank = GetWeaponSkillInfo(subclassID)
    if not name then return end

    if modifier and modifier ~= 0 then
        rank = ("%d (%+d)"):format(rank, modifier)
    end
    tooltip:AddLine(" ")
    tooltip:AddDoubleLine(E.colors.yellow:WrapTextInColorCode(name), rank .. "/" .. maxRank, nil, nil, nil, 1.0, 1.0, 1.0)
end

-- mainline: the Item post-call fires for every tooltip, ShoppingTooltips included
local UpdateItemTooltip = function(tooltip, data)
    local link
    if data then
        -- C_Item APIs reject secret arguments from tainted code
        if IsSecret(data.hyperlink) or IsSecret(data.guid) then return end
        link = data.hyperlink or (data.guid and C_Item.GetItemLinkByGUID(data.guid))
    else
        _, link = tooltip:GetItem()
    end
    if not link then return end

    local _, _, quality, _, _, _, _, stackCount = C_Item.GetItemInfo(link)

    SetItemBorderColor(tooltip, quality)

    -- isCraftingReagent is unreliable on Classic (false for herbs and cloth): use stackable instead
    if tooltip == _G.GameTooltip or tooltip == _G.ItemRefTooltip then
        if stackCount and stackCount > 1 then
            SetQuantityInBag(tooltip, link)
        end
    end

    if GetWeaponSkillInfo then
        SetWeaponSkill(tooltip, link)
    end
end

-- classic: comparison tooltips, whose border the GameTooltip_ShowCompareItem hook already colors
local UpdateShoppingTooltip = function(tooltip)
    local _, link = tooltip:GetItem()
    if link then
        SetWeaponSkill(tooltip, link)
    end
end

local UpdateUnitTooltip = function(tooltip, data)
    -- this writes GameTooltip's font strings; post-calls fire for every tooltip with unit data
    if tooltip ~= _G.GameTooltip then return end
    if C_PetBattles.IsInBattle() then return end
    
    local name, unit, guid = tooltip:GetUnit()
    if not unit then return end

    -- classic: Blizzard only colors the "mouseover" unit; unit frames set others (e.g. "target")
    if not data and not tooltip:IsUnit("mouseover") then
        GameTooltip_UnitColor(unit)
    end

    -- SetUnit cleared the tooltip (hiding the text); an unchanged health value won't fire OnValueChanged
    _G.GameTooltipStatusBar:OnValueChanged()

    if IsSecret(unit) and data then
        -- the plain mouseover token stays readable while the tooltip's token is secret (checked in a
        -- Retail dungeon), so world tooltips get our own colors; else fall back to Blizzard's
        if UnitExists("mouseover") then
            local r, g, b = GameTooltip_UnitColor("mouseover")
            -- Blizzard colored the name from its own (sometimes white) result
            local line = GetDataLine(data, Enum.TooltipDataLineType.UnitName)
            if line then
                line:SetTextColor(r, g, b)
            end
        else
            local color = GetSecretUnitColor(data)
            if color then
                SetUnitColor(color)
            end
        end
    end

    -- restricted identity: keep Blizzard's text
    if IsSecretUnit(unit) then return end

    guid = guid or UnitGUID(unit)
    local _, realm = UnitName(unit)
    local classText, class = UnitClass(unit)
    local level = UnitIsBattlePet(unit) and UnitBattlePetLevel(unit) or UnitLevel(unit)
    local scaledLevel = UnitIsBattlePet(unit) and UnitBattlePetLevel(unit) or UnitEffectiveLevel(unit)
    local creatureType = UnitCreatureType(unit)
    local classification = UnitClassification(unit)

    -- name (UnitName has its own restriction, separate from unit identity)
    if not IsSecret(name) and not IsSecret(realm) then
        local line = _G.GameTooltipTextLeft1

        if UnitIsPlayer(unit) then
            local color = E.colors.class[class] or E.colors.white
            local pvpName = UnitPVPName(unit)
            
            local text = name
            if pvpName and pvpName ~= "" then
                text = pvpName
            end

            text = color:WrapTextInColorCode(text)

            -- Forever: UnitName's second return is the surname, already in the name
            if not E.isCamelot and realm and realm ~= "" then
                text = NAME_FORMAT:format(text, " - " .. realm)
                -- if isShiftKeyDown then
                --     name = NAME_FORMAT:format(name, "-" .. realm)
                -- elseif UnitRealmRelationship(unit) ~= LE_REALM_RELATION_VIRTUAL then
                --     name = NAME_FORMAT:format(name, _G.FOREIGN_SERVER_LABEL)
                -- end
            end

            -- secret during chat messaging lockdown
            local isAFK, isDND = UnitIsAFK(unit), UnitIsDND(unit)

            local status = ""
            if not UnitIsConnected(unit) then
                status = OFFLINE
            elseif UnitIsGhost(unit) then
                status = GHOST
            elseif UnitIsDead(unit) then
                status = DEAD
            elseif not IsSecret(isAFK) and isAFK then
                status = AFK
            elseif not IsSecret(isDND) and isDND then
                status = DND
            end
            
            line:SetText(status .. text)
            line:SetTextColor(color.r, color.g, color.b)
        elseif not UnitIsBattlePet(unit) then
            local color = E.GetUnitColor(unit)
            line:SetText(name or "Unknown")
            line:SetTextColor(color.r, color.g, color.b)
        end
    end

    do
        local line = _G.GameTooltipTextRight1
        line:SetText(nil)
        line:Hide()
    end

    local offset = 2

    -- guild
    do
        -- GetGuildInfo is undocumented on mainline: secret status unverified
        local guildName, _, _, guildRealm = GetGuildInfo(unit)
        if guildName and not IsSecret(guildName) and not IsSecret(guildRealm) then
            local line, _offset = GetTooltipLine(tooltip, offset, guildName) -- offset = 3
            if line then
                offset = _offset

                local guildText = guildName
                -- Forever: guild name only
                if not E.isCamelot and guildRealm and guildRealm ~= "" and guildRealm ~= realm then
                    guildText = guildName .. " - " .. guildRealm
                end

                line:SetText(E.colors.lawngreen:WrapTextInColorCode(guildText))
                line:SetTextColor(1, 1, 1)
            end
        end
    end

    -- level
    do
        local line, _offset
        if data then
            line, _offset = GetDataLine(data, Enum.TooltipDataLineType.UnitLevel)
        else
            line, _offset = GetTooltipLine(tooltip, offset, (scaledLevel > 0) and scaledLevel or "%?%?")
        end
        offset = _offset

        if line then
            local levelText = (level > 0) and level or "??"

            local difficultyColor = GetDifficultyColor(unit, level)

            if UnitIsPlayer(unit) then
                local color = E.colors.class[class] or E.colors.white
                local race = UnitRace(unit)

                line:SetText(PLAYER_LEVEL:format(difficultyColor:WrapTextInColorCode(levelText), race or "", classText or ""))

                -- specialization
                local specLine = _G["GameTooltipTextLeft" .. offset]
                local specText = specLine and specLine:GetText()
                if specText and not IsSecret(specText) then
                    specText = string.trim(specText)
                    if specText ~= "" then
                        specLine:SetTextColor(color.r, color.g, color.b)
                    end
                end
            elseif UnitIsBattlePet(unit) then
                local petType = UnitBattlePetType(unit)
                
                local teamLevel = C_PetJournal.GetPetTeamAverageLevel() or 0
                if teamLevel then
                    difficultyColor = E.GetRelativeDifficultyColor(teamLevel, scaledLevel)
                end

                line:SetText(BATTLE_PET_LEVEL:format(difficultyColor:WrapTextInColorCode(levelText), (creatureType or ""), " (" .. _G["BATTLE_PET_NAME_" .. petType] .. ")"))
            else
                local classificationText = E.GetClassification(classification) or ""
                line:SetText(CREATURE_LEVEL:format(difficultyColor:WrapTextInColorCode(levelText) .. classificationText, creatureType or ""))
            end

            line:SetTextColor(1, 1, 1)
        end
    end

    -- target
    do
        local target = unit .. "target"
        if UnitExists(target) and not IsSecretUnit(target) then
            local targetName = E.GetUnitName(target)
            if not IsSecret(targetName) then
                local color = E.GetUnitColor(target)
                tooltip:AddLine(TARGET:format(color:WrapTextInColorCode(targetName)), 1, 1, 1)
            end
        end
    end

    -- hunter
    if E.isVanilla and E.class == "HUNTER" and unit == "pet" and GetPetHappiness then
        local happiness, damagePercentage, loyaltyRate = GetPetHappiness()
        if happiness then
            local color = E.colors.happiness[happiness]
            local happy = L.PET_HAPPINESS_STATES[happiness]
            local loyalty = (loyaltyRate > 0) and L.PET_LOYALTY_GAINING or L.PET_LOYALTY_LOSING

            tooltip:AddLine(" ")
            tooltip:AddLine(L.PET_HAPINESS:format(color:WrapTextInColorCode(happy)), 1, 1, 1)
            tooltip:AddLine(L.PET_DAMAGE:format(color:WrapTextInColorCode(damagePercentage .. "%")), 1, 1, 1)
            tooltip:AddLine(L.PET_LOYALTY:format(color:WrapTextInColorCode(loyalty)), 1, 1, 1)
        end
    end
    
    if guid and not IsSecret(guid) then
        local guidType, _, _, _, _, guidID, _ = string.split("-", guid)
        if IsShiftKeyDown() and guidType == "Creature" then
            tooltip:AddDoubleLine("NPC ID", guidID, nil, nil, nil, 1.0, 1.0, 1.0)
        end
    end
end

-- tooltip -> true once the client added its own sell price (Era/TBC only do it at a merchant, for the stack)
local hasSellPrice = {}

local OnTooltipAddMoney = function(tooltip)
    hasSellPrice[tooltip] = true
end

local OnSellPriceCleared = function(tooltip)
    hasSellPrice[tooltip] = nil
end

-- Era/TBC: elsewhere the client adds no sell price; draw Blizzard's line, as the client does on MoP
local AddSellPrice = function(tooltip)
    if hasSellPrice[tooltip] then return end

    local _, link = tooltip:GetItem()
    local sellPrice = link and select(11, C_Item.GetItemInfo(link))
    if sellPrice and sellPrice > 0 then
        GameTooltip_OnTooltipAddMoney(tooltip, sellPrice)
    end
end

local GameTooltip_ShowCompareItem = function(tooltip, anchorFrame)
    -- Blizzard falls back to GameTooltip when called without one (e.g. the Classic AH)
    tooltip = tooltip or _G.GameTooltip
    for index, element in next, (tooltip.shoppingTooltips or {}) do
        SetItemTooltipBorderColorByQuality(element or _G["ShoppingTooltip" .. index])
    end
end

function tooltip_proto:SetupHooks(owner)
    hooksecurefunc("GameTooltip_SetDefaultAnchor", function(tooltip, parent)
        tooltip:ClearAllPoints()
        tooltip:SetPoint("BOTTOMRIGHT", owner, "BOTTOMRIGHT", 0, 0)
    end)

    -- update tooltip colors
    hooksecurefunc("GameTooltip_UnitColor", GameTooltip_UnitColor)

    -- tooltip data post-calls only fire where GameTooltip uses TooltipDataHandlerMixin (mainline)
    if GameTooltip.ProcessInfo then
        -- color tooltip border by item quality
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, UpdateItemTooltip)

        -- unit tooltip customization
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, UpdateUnitTooltip)
    else
        -- hooked first: the sell price stays right under the item text, above In Bag and ItemID
        if E.isVanilla or E.isTBC then
            for _, name in ipairs({ "GameTooltip", "ItemRefTooltip", "ShoppingTooltip1", "ShoppingTooltip2", "ItemRefShoppingTooltip1", "ItemRefShoppingTooltip2" }) do
                local tooltip = _G[name]
                if tooltip then
                    -- the client's line comes before OnTooltipSetItem
                    tooltip:HookScript("OnTooltipAddMoney", OnTooltipAddMoney)
                    tooltip:HookScript("OnTooltipCleared", OnSellPriceCleared)
                    tooltip:HookScript("OnTooltipSetItem", AddSellPrice)
                end
            end
        end

        -- after the sell price hooks, so the skill stays below the sell price
        if GetWeaponSkillInfo then
            for _, name in ipairs({ "ShoppingTooltip1", "ShoppingTooltip2", "ItemRefShoppingTooltip1", "ItemRefShoppingTooltip2" }) do
                local tooltip = _G[name]
                if tooltip then
                    tooltip:HookScript("OnTooltipSetItem", UpdateShoppingTooltip)
                end
            end
        end

        hooksecurefunc("GameTooltip_ShowCompareItem", GameTooltip_ShowCompareItem)
		GameTooltip:HookScript("OnTooltipSetItem", UpdateItemTooltip)
        GameTooltip:HookScript("OnTooltipSetUnit", UpdateUnitTooltip)
        ItemRefTooltip:HookScript("OnTooltipSetItem", UpdateItemTooltip)
    end
end


function tooltip_proto:CreateAnchor()
    local element = CreateFrame("Frame", "TaintedTooltipAnchor", UIParent)
    element:SetPoint("BOTTOMRIGHT", _G.TaintedChatRight, "TOPRIGHT", 0, C.chat.margin)
    element:SetSize(200, 20)
    element:SetFrameStrata("TOOLTIP")
	element:SetFrameLevel(20)
    element:SetClampedToScreen(true)
    element:SetMovable(false)
    return element
end

function tooltip_proto:Update(element)
    if element:IsForbidden() then return end

    if not element.isSkinned then
        element:StripTextures()
        element:CreateBackdrop("transparent")

		if element.NineSlice then
			element.NineSlice:SetAlpha(0)
		end

        -- EmbeddedItemTooltip is a plain frame without this script
        if element:HasScript("OnTooltipCleared") then
            element:HookScript("OnTooltipCleared", OnTooltipCleared)
        end

        element.isSkinned = true
    end

    if element.CloseButton then
        element.CloseButton:SkinCloseButton()
    end
end

-- AuraContainer buttons (mainline) use their own forbidden tooltip; this is the only way to style it
function tooltip_proto:UpdateAuraTooltip()
    local AuraContainerInbound = _G.AuraContainerInbound
    if not AuraContainerInbound then return end

    -- same as CreateBackdrop("transparent")
    local inset = E.Scale(C.general.border.size or 1)
    local backdrop = C.general.backdrop.color
    AuraContainerInbound.SetTooltipBackdrop({
        backdropInfo = {
            bgFile = C.general.backdrop.texture,
            edgeFile = A.textures.blank,
            edgeSize = inset,
            insets = { left = inset, right = inset, top = inset, bottom = inset }
        },
        borderColor = C.general.border.color,
        centerColor = CreateColor(backdrop.r, backdrop.g, backdrop.b, 0.70),
        anchorOffsets = { left = -inset, right = inset, top = inset, bottom = -inset }
    })
end

function tooltip_proto:Init()
    self.Anchor = self:CreateAnchor()
    self:Update(_G.GameTooltip)
    self:Update(_G.ItemRefTooltip)
    self:Update(_G.EmbeddedItemTooltip)
    self:Update(_G.ShoppingTooltip1)
    self:Update(_G.ShoppingTooltip2)
    self:UpdateAuraTooltip()
    self:UpdateStatusBar()
    self:SetupHooks(self.Anchor)
    self:AddMetadata()
end

E:CreateModule("Tooltips", tooltip_proto)
