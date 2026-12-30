local _, ns = ...
local E, C, A, L = ns.E, ns.C, ns.A, ns.L

-- Blizzard
local GameLimitedMode_GetLevelLimit = _G.GameLimitedMode_GetLevelLimit
local GameLimitedMode_IsBankedXPActive = _G.GameLimitedMode_IsBankedXPActive
local GetMaxLevelForPlayerExpansion = _G.GetMaxLevelForPlayerExpansion
local GetMaxPlayerLevel = _G.GetMaxPlayerLevel
local GetTime = _G.GetTime
local GetRestState = _G.GetRestState
local GetXPExhaustion = _G.GetXPExhaustion
local UnitHonor = _G.UnitHonor
local UnitHonorLevel = _G.UnitHonorLevel
local UnitHonorMax = _G.UnitHonorMax
local UnitLevel = _G.UnitLevel
local UnitTrialBankedLevels = _G.UnitTrialBankedLevels
local UnitTrialXP = _G.UnitTrialXP
local UnitXP = _G.UnitXP
local UnitXPMax = _G.UnitXPMax
local GetWatchedFactionInfo = _G.GetWatchedFactionInfo
local GetPetExperience = _G.GetPetExperience
local HasArtifactEquipped = _G.HasArtifactEquipped
local C_Housing = _G.C_Housing

-- Mine
local bars = {}

-- only hunter pets gain experience
local HAS_PET_XP = GetPetExperience ~= nil and E.class == "HUNTER"
local HAS_HONOR = UnitHonorMax ~= nil
-- C_ArtifactUI is documented on every client, Blizzard's artifact bar helper only loads on mainline
local HAS_ARTIFACT = _G.ArtifactBarGetNumArtifactTraitsPurchasableFromXP ~= nil
local HAS_AZERITE = _G.C_AzeriteItem ~= nil and _G.AzeriteUtil ~= nil
local HAS_ANIMA = _G.C_CovenantSanctumUI ~= nil
local HAS_MAJOR_FACTIONS = _G.C_MajorFactions ~= nil
-- C_Housing is documented on every client, only Retail has houses
local HAS_HOUSING = C_Housing ~= nil and C_Housing.GetTrackedHouseGuid ~= nil

local EXP_PATTERN = "%d / %d (%.1f%%)"
local RESTED_PATTERN = "+%d (%.1f%%)"
local REMAINING_PATTERN = "%s (%.1f%%)"

local EXPERIENCE = _G.COMBAT_XP_GAIN or "Experience"
local REPUTATION = _G.REPUTATION or "Reputation"
local HONOR = _G.HONOR or "Honor"
local RANK = _G.RANK or "Rank"
local ARTIFACT = "Artifact"
local AZERITE = "Azerite"
local ANIMA = _G.POWER_TYPE_ANIMA or "Anima"
local RENOWN = _G.COVENANT_SANCTUM_TAB_RENOWN or "Renown"
local RESTED = _G.TUTORIAL_TITLE26 or "Rested"
local PET_EXPERIENCE = L.PET_EXPERIENCE
local REMAINING = L.EXP_REMAINING
local XP_PER_HOUR = L.EXP_PER_HOUR
local TIME_TO_LEVEL = L.EXP_TIME_TO_LEVEL
local HOUSE_FAVOR = _G.HOUSING_DASHBOARD_NEIGHBORHOOD_FAVOR_LABEL or "House Favor"
local HOUSE_LEVEL = _G.HOUSING_DASHBOARD_HOUSE_LEVEL or "Level %d"
local HOUSE_FAVOR_PATTERN = _G.HOUSING_DASHBOARD_NEIGHBORHOOD_FAVOR or "%d / %d"
local HOUSE_FAVOR_MAX_PATTERN = _G.HOUSING_HOUSE_EXPERIENCE_FORMAT or "%d"

local BarsEnum = {
    Experience = 1,
	Reputation = 2,
	Honor = 3,
	Artifact = 4,
	Azerite = 5,
	Anima = 6,
	PetExperience = 7,
    -- others
	None = -1,
	Rested = 0,
    Renown = 8,
	HouseFavor = 9,
}

local BarColors = {
    [BarsEnum.Experience] = E:CreateColor(0.00, 0.50, 1.00),
    [BarsEnum.Rested] = E:CreateColor(0.40, 0.20, 0.80),
    [BarsEnum.Honor] = E:CreateColor(0.87, 0.09, 0.09),
    [BarsEnum.Azerite] = E:CreateColor(0.90, 0.80, 0.50),
    [BarsEnum.Artifact] = E:CreateColor(0.90, 0.80, 0.50),
    [BarsEnum.Anima] = E:CreateColor(0.60, 0.80, 1.00),
    [BarsEnum.PetExperience] = E:CreateColor(1.00, 1.00, 0.41),
    [BarsEnum.Renown] = E:CreateColor(0.36, 0.68, 0.87),
    -- Blizzard fills it with the artifact power atlas
    [BarsEnum.HouseFavor] = E:CreateColor(0.90, 0.80, 0.50),
}

local FACTION_STANDING = {
    [0] = _G.UNKNOWN,
    [1] = _G.FACTION_STANDING_LABEL1,
    [2] = _G.FACTION_STANDING_LABEL2,
    [3] = _G.FACTION_STANDING_LABEL3,
    [4] = _G.FACTION_STANDING_LABEL4,
    [5] = _G.FACTION_STANDING_LABEL5,
    [6] = _G.FACTION_STANDING_LABEL6,
    [7] = _G.FACTION_STANDING_LABEL7,
    [8] = _G.FACTION_STANDING_LABEL8
}

-- bar each event updates
local BarEvents = {
    ENABLE_XP_GAIN = BarsEnum.Experience,
    DISABLE_XP_GAIN = BarsEnum.Experience,
    UPDATE_EXPANSION_LEVEL = BarsEnum.Experience,
    PLAYER_XP_UPDATE = BarsEnum.Experience,
    UNIT_LEVEL = BarsEnum.Experience,
    UPDATE_FACTION = BarsEnum.Reputation,
    MAJOR_FACTION_RENOWN_LEVEL_CHANGED = BarsEnum.Reputation,
    HONOR_XP_UPDATE = BarsEnum.Honor,
    ZONE_CHANGED = BarsEnum.Honor,
    ZONE_CHANGED_NEW_AREA = BarsEnum.Honor,
    ARTIFACT_XP_UPDATE = BarsEnum.Artifact,
    UNIT_INVENTORY_CHANGED = BarsEnum.Artifact,
    UPDATE_EXTRA_ACTIONBAR = BarsEnum.Artifact,
    AZERITE_ITEM_EXPERIENCE_CHANGED = BarsEnum.Azerite,
    PLAYER_EQUIPMENT_CHANGED = BarsEnum.Azerite,
    UNIT_PET = BarsEnum.PetExperience,
    UNIT_PET_EXPERIENCE = BarsEnum.PetExperience,
}

local BarOrders = {}
table.insert(BarOrders, { label = EXPERIENCE, value = BarsEnum.Experience, enabled = true })
table.insert(BarOrders, { label = REPUTATION, value = BarsEnum.Reputation, enabled = true })
table.insert(BarOrders, { label = HONOR, value = BarsEnum.Honor, enabled = HAS_HONOR })
table.insert(BarOrders, { label = AZERITE, value = BarsEnum.Azerite, enabled = HAS_AZERITE })
table.insert(BarOrders, { label = ARTIFACT, value = BarsEnum.Artifact, enabled = HAS_ARTIFACT })
table.insert(BarOrders, { label = ANIMA, value = BarsEnum.Anima, enabled = HAS_ANIMA })
table.insert(BarOrders, { label = PET_EXPERIENCE, value = BarsEnum.PetExperience, enabled = HAS_PET_XP })
table.insert(BarOrders, { label = HOUSE_FAVOR, value = BarsEnum.HouseFavor, enabled = HAS_HOUSING })

local element_proto = {
    min = 0
}

function element_proto:OnEnter()
    local tooltip = GameTooltip
    tooltip:SetOwner(self, "ANCHOR_TOPLEFT", -1, 5)
    self:SetTooltip(tooltip)
    tooltip:Show()
end

function element_proto:OnLeave()
    if GameTooltip:IsForbidden() then return end
    GameTooltip:Hide()
end

function element_proto:UpdateStatusBar(current, min, max, rested)
    if self.Exp then
        self.Exp:SetMinMaxValues(min or 0, max or 1)
        self.Exp:SetValue(current or 0)
    end

    if self.Rested then
        self.Rested:SetMinMaxValues(min or 0, max or 1)
        self.Rested:SetValue(current + rested)
    end
end

function element_proto:UpdateColor(color)
    if not color then return end
    
    local exp = self.Exp
    if exp then
        exp:SetStatusBarColor(color.r, color.g, color.b, color.a or 1)
    end
        
    local bg = self.bg
    if bg then
        local mu = bg.multiplier or 1
        bg:SetVertexColor(mu * color.r, mu * color.g, mu * color.b, color.a or 1)
    end
end

-- whether the bar has something to show (Blizzard's StatusTrackingManagerMixin:CanShowBar)
function element_proto:HasData()
    return true
end

function element_proto:CalculatePercentage(value, max)
    if not max or max == 0 then
        return 0
    end
    return ((value or 0) / max) * 100
end

local EnableBar = function(enum)
    for index, bar in next, bars do
        if index == enum then
            if not bar:IsShown() then
                bar:Show()
            end
            E:SetExperienceBarIndex(enum)
        else
            if bar:IsShown() then
                bar:Hide()
            end
        end
    end
end

function element_proto:OnMouseUp(...)
    if MenuUtil then
        MenuUtil.CreateContextMenu(self, function(owner, rootDescription)
            for index, row in next, BarOrders do
                local bar = bars[row.value]
                if bar and bar:HasData() then
                    rootDescription:CreateButton(row.label, function()
                        EnableBar(row.value)
                    end)
                end
            end
            
            -- rootDescription:CreateButton(REPUTATION, function() EnableBar(BarsEnum.Reputation) end)
            -- rootDescription:CreateButton(HONOR, function() EnableBar(BarsEnum.Honor) end)
            -- rootDescription:CreateButton(ARTIFACT, function() EnableBar(BarsEnum.Artifact) end)
            -- rootDescription:CreateButton(AZERITE, function() EnableBar(BarsEnum.Azerite) end)
            -- rootDescription:CreateButton(ANIMA, function() EnableBar(BarsEnum.Anima) end)
        end)
    end
end

--------------------------------------------------
-- Experience
--------------------------------------------------
local experience_proto = Mixin({ unit = "player" }, element_proto)

do
    if E.isMainline then
        function experience_proto:GetMaxLevel()
            return GetMaxLevelForPlayerExpansion()
        end
    else
        function experience_proto:GetMaxLevel()
            return GetMaxPlayerLevel()
        end
    end

    function experience_proto:IsCapped()
        if GameLimitedMode_IsBankedXPActive() then
            local restrictedLevel = GameLimitedMode_GetLevelLimit()
            return UnitLevel(self.unit) >= restrictedLevel
        end

        return false;
    end

    function experience_proto:IsMaxLevel()
        local level = UnitLevel(self.unit)
        return level == self:GetMaxLevel()
    end

    function experience_proto:GetLevelData()
        local currXP = self:IsCapped() and UnitTrialXP(self.unit) or UnitXP(self.unit)
        local nextXP = UnitXPMax(self.unit)
        local level = UnitLevel(self.unit)
        local bankedLevels, xpIntoCurrentLevel, xpForNextLevel = UnitTrialBankedLevels(self.unit)

        return currXP, nextXP, level, bankedLevels;
    end

    -- session XP gained; the baseline only moves when XP changes, so repeated Updates (UNIT_LEVEL,
    -- PLAYER_ENTERING_WORLD) count nothing and keep the previous level's max until UnitXP wraps
    function experience_proto:TrackGain(currXP, nextXP)
        local lastXP = self.lastXP
        if not lastXP then
            self.sessionStart = GetTime()
            self.gainedXP = 0
        elseif currXP == lastXP then
            return
        elseif currXP > lastXP then
            self.gainedXP = self.gainedXP + (currXP - lastXP)
        else
            -- level up: UnitXP wrapped
            self.gainedXP = self.gainedXP + (self.lastNextXP - lastXP) + currXP
        end
        self.lastXP, self.lastNextXP = currXP, nextXP
    end

    function experience_proto:Update()
        local exhaustionID, name, factor = GetRestState()
        local exhaustion = GetXPExhaustion()
        local currXP, nextXP, level, bankedLevels = self:GetLevelData()

        self.currXP = currXP or 0
        self.nextXP = nextXP or 0
        self.level = level or -1
        self.bankedLevels = bankedLevels
        self.restedXP = exhaustion or 0
        self.isRested = (exhaustionID == 1)
        self.percentage = self:CalculatePercentage(self.currXP, self.nextXP)

        if not self:IsCapped() and not self:IsMaxLevel() then
            self:TrackGain(self.currXP, self.nextXP)
        end

        self:UpdateStatusBar(self.currXP, 0, self.nextXP, self.restedXP)
    end

    function experience_proto:SetTooltip(tooltip)
        local color = BarColors[BarsEnum.Experience]

        tooltip:AddDoubleLine(LEVEL, self.level)
        
        if not self:IsCapped() then
            tooltip:AddDoubleLine(color:WrapTextInColorCode(XP .. ":"), EXP_PATTERN:format(self.currXP, self.nextXP, self.percentage))

            if not self:IsMaxLevel() then
                local remaining = self.nextXP - self.currXP
                tooltip:AddDoubleLine(color:WrapTextInColorCode(REMAINING .. ":"), REMAINING_PATTERN:format(E.ShortValue(remaining), 100 - self.percentage))

                local elapsed = self.gainedXP and GetTime() - self.sessionStart
                if elapsed and elapsed > 0 and self.gainedXP > 0 then
                    local rate = self.gainedXP / elapsed * 3600
                    tooltip:AddDoubleLine(color:WrapTextInColorCode(XP_PER_HOUR .. ":"), E.ShortValue(rate))
                    tooltip:AddDoubleLine(color:WrapTextInColorCode(TIME_TO_LEVEL .. ":"), E.FormatTime(remaining / rate * 3600))
                end
            end

            if (self.isRested and self.restedXP > 0) then
                local restedColor = BarColors[BarsEnum.Rested]
                local restedPercentage = self:CalculatePercentage(self.restedXP, self.nextXP)
                tooltip:AddDoubleLine(restedColor:WrapTextInColorCode(RESTED .. ":"), RESTED_PATTERN:format(self.restedXP, restedPercentage))
            end
        end
    end
end

--------------------------------------------------
-- Reputation
--------------------------------------------------
local reputation_proto = Mixin({}, element_proto)

do
    if HAS_MAJOR_FACTIONS then
        function reputation_proto:Update()
            local watchedFactionData = C_Reputation.GetWatchedFactionData()
            if watchedFactionData and watchedFactionData.factionID ~= 0 then
                self.factionID = watchedFactionData.factionID
                self.name = watchedFactionData.name
                self.level = watchedFactionData.reaction
                self.minBar = watchedFactionData.currentReactionThreshold
                self.maxBar = watchedFactionData.nextReactionThreshold
                self.value = watchedFactionData.currentStanding
    
                local reputationInfo = C_GossipInfo.GetFriendshipReputation(self.factionID)
                self.friendshipID = reputationInfo and reputationInfo.friendshipFactionID
    
                -- IsFactionParagon is also true for factions whose paragon track isn't reached yet
                if C_Reputation.IsFactionParagonForCurrentPlayer(self.factionID) then
                    local currentValue, threshold, _, hasRewardPending = C_Reputation.GetFactionParagonInfo(self.factionID)
                    self.minBar = 0
                    self.maxBar = threshold
                    self.value = currentValue % threshold
                    self.maxLevel = nil
                    -- self.level = self.maxLevel
                    if hasRewardPending then
                        self.value = self.value + threshold
                    end
                    
                    if C_Reputation.IsMajorFaction(self.factionID) then
                        -- overrideUseBlueBarAtlases = true
                        self.level = C_MajorFactions.GetMajorFactionData(self.factionID).renownLevel
                        self.color = BarColors[BarsEnum.Renown]
                        self.standing = MAJOR_FACTION_RENOWN_LEVEL_TOAST:format(self.level)
                    else
                        self.color = E.colors.reaction[self.level]
                        self.standing = FACTION_STANDING[self.level]
                    end
                elseif C_Reputation.IsMajorFaction(self.factionID) then
                    -- same values as the reputation frame (currentStanding isn't the renown progress)
                    local majorFactionData = C_MajorFactions.GetMajorFactionData(self.factionID)
                    self.minBar = 0
                    if C_MajorFactions.HasMaximumRenown(self.factionID) then
                        self.maxBar = 1
                        self.value = 1
                    else
                        self.maxBar = majorFactionData.renownLevelThreshold
                        self.value = majorFactionData.renownReputationEarned
                    end
                    self.level = majorFactionData.renownLevel
                    self.color = BarColors[BarsEnum.Renown]
                    self.standing = MAJOR_FACTION_RENOWN_LEVEL_TOAST:format(self.level)
                elseif (self.friendshipID > 0) then
                    local reputationRankInfo = C_GossipInfo.GetFriendshipReputationRanks(self.factionID)
                    self.level = reputationRankInfo.currentLevel
                    if reputationInfo.nextThreshold then
                        self.minBar = reputationInfo.reactionThreshold
                        self.maxBar = reputationInfo.nextThreshold
                        self.value = reputationInfo.standing;
                    else
                        -- max rank, make it look like a full bar
                        self.minBar = 0
                        self.maxBar = 1
                        self.value = 1
                    end
    
                    -- friendships have their own rank names and are always green (Blizzard's reputation frame)
                    self.color = E.colors.reaction[5]
                    if reputationRankInfo.maxLevel > 0 then
                        self.standing = ("%s (%d/%d)"):format(reputationInfo.reaction, self.level, reputationRankInfo.maxLevel)
                    else
                        self.standing = reputationInfo.reaction
                    end
                else
                    self.level = watchedFactionData.reaction
                    self.color = E.colors.reaction[self.level]
                    self.standing = FACTION_STANDING[self.level]
                end
            else
                self.factionID = nil
                self.name = nil
                self.level = 5
                self.minBar = 0
                self.maxBar = 1
                self.value = 0
                self.color = E.colors.reaction[self.level]
                self.standing = FACTION_STANDING[self.level]
            end
            
            self.isCapped = (self.level and self.maxLevel) and (self.level >= self.maxLevel) or false
            self.maxBar = self.maxBar - self.minBar
            self.value = self.value - self.minBar
            if self.isCapped and self.maxBar == 0 then
                self.maxBar = 1
                self.value = 1
            end
            self.minBar = 0
    
            self.percentage = self:CalculatePercentage(self.value, self.maxBar)
            
            self:UpdateColor(self.color)
            self:UpdateStatusBar(self.value, self.minBar, self.maxBar)
        end
    else
        function reputation_proto:Update()
            local name, reaction, min, max, value, factionID
            if C_Reputation and C_Reputation.GetWatchedFactionData then
                local data = C_Reputation.GetWatchedFactionData()
                if data then
                    name, reaction, factionID = data.name, data.reaction, data.factionID
                    min, max, value = data.currentReactionThreshold, data.nextReactionThreshold, data.currentStanding
                end
            else
                name, reaction, min, max, value, factionID = GetWatchedFactionInfo()
            end

            self.name = name
            self.minBar = 0
            self.maxBar = (max or 1) - (min or 0)
            self.value = (value or 0) - (min or 0)
            self.factionID = factionID
            self.level = reaction
            self.isCapped = false

            self.color = E.colors.reaction[self.level] or E.colors.reaction[1]
            self.standing = FACTION_STANDING[self.level]
    
            self.percentage = self:CalculatePercentage(self.value, self.maxBar)
            
            self:UpdateColor(self.color)
            self:UpdateStatusBar(self.value, self.minBar, self.maxBar)
        end
    end

    -- left-click opens the reputation tab (to pick a watched faction), right-click the bar menu
    function reputation_proto:OnMouseUp(button)
        if button == "LeftButton" then
            ToggleCharacter("ReputationFrame")
        else
            element_proto.OnMouseUp(self, button)
        end
    end

    function reputation_proto:SetTooltip(tooltip)
        if not self.name or not self.factionID then
            GameTooltip:AddLine(REPUTATION)
        else
            local left = self.color:WrapTextInColorCode(self.standing)
            local right = EXP_PATTERN:format(self.value, self.maxBar, self.percentage)
            GameTooltip:AddLine(self.name)
            GameTooltip:AddDoubleLine(left, right)
        end
    end
end

--------------------------------------------------
-- Honor
--------------------------------------------------
local honor_proto = Mixin({ unit = "player" }, element_proto)

do
    function honor_proto:Update()
        -- classic
        if not UnitHonor then return end

        self.value = UnitHonor(self.unit)
        self.maxBar = UnitHonorMax(self.unit)
        self.level = UnitHonorLevel(self.unit)
        self.percentage = self:CalculatePercentage(self.value, self.maxBar)
        self:UpdateStatusBar(self.value, 0, self.maxBar)
    end

    function honor_proto:SetTooltip(tooltip)
        local color = BarColors[BarsEnum.Honor]
        if self.maxBar == 0 then
            tooltip:AddLine(HONOR)
        else
            tooltip:AddDoubleLine(color:WrapTextInColorCode(HONOR .. ":"), EXP_PATTERN:format(self.value, self.maxBar, self.percentage))
            tooltip:AddDoubleLine(color:WrapTextInColorCode(RANK .. ":"), self.level)
        end
    end
end

--------------------------------------------------
-- Azerite
--------------------------------------------------
local azerite_proto = Mixin({}, element_proto)

function azerite_proto:HasData()
    local azeriteItemLocation = C_AzeriteItem.FindActiveAzeriteItem()
    return azeriteItemLocation ~= nil and azeriteItemLocation:IsEquipmentSlot()
        and C_AzeriteItem.IsAzeriteItemEnabled(azeriteItemLocation)
        and not C_AzeriteItem.IsAzeriteItemAtMaxLevel()
end

function azerite_proto:Update()
    if not self:HasData() then
        self.name = nil
        self.level = -1
        self.value = 0
        self.maxBar = 0
    else
        local azeriteItemLocation = C_AzeriteItem.FindActiveAzeriteItem()
        local xp, totalXP = C_AzeriteItem.GetAzeriteItemXPInfo(azeriteItemLocation)
        if C_AzeriteItem.IsUnlimitedLevelingUnlocked() then
            self.level = C_AzeriteItem.GetUnlimitedPowerLevel(azeriteItemLocation)
        else
            self.level = C_AzeriteItem.GetPowerLevel(azeriteItemLocation)
        end
        self.value = xp
        self.maxBar = totalXP

        local azeriteItem = Item:CreateFromItemLocation(azeriteItemLocation);
        local azeriteItemName = azeriteItem:GetItemName();
        self.name = azeriteItemName
    end

    self.percentage = self:CalculatePercentage(self.value, self.maxBar)
    self:UpdateStatusBar(self.value, 0, self.maxBar)
end

function azerite_proto:SetTooltip(tooltip)
    if not self.name then
        tooltip:AddLine(AZERITE)
    else
        tooltip:AddDoubleLine(("%s (%d)"):format(self.name, self.level), ISLANDS_QUEUE_WEEKLY_QUEST_PROGRESS:format(self.value, self.maxBar), 0.90, 0.80, 0.50)
        tooltip:AddLine(AZERITE_POWER_TOOLTIP_BODY:format(self.name))
    end
end

--------------------------------------------------
-- Artifact
--------------------------------------------------
local artifact_proto = Mixin({}, element_proto)

do
    function artifact_proto:HasData()
        return HasArtifactEquipped() and not C_ArtifactUI.IsEquippedArtifactMaxed() and not C_ArtifactUI.IsEquippedArtifactDisabled()
    end

    function artifact_proto:Update()
        local element = self

        local artifactItemID = self:HasData() and C_ArtifactUI.GetEquippedArtifactItemID();
        if artifactItemID then
            local item = Item:CreateFromItemID(artifactItemID);

            item:ContinueOnItemLoad(function()
                local _, _, name, _, artifactTotalXP, artifactPointsSpent, _, _, _, _, _, _, artifactTier = C_ArtifactUI.GetEquippedArtifactInfo()
                local numPointsAvailableToSpend, xp, xpForNextPoint = ArtifactBarGetNumArtifactTraitsPurchasableFromXP(artifactPointsSpent, artifactTotalXP, artifactTier)

                element.name = name
                element.value = xp;
                element.totalXP = artifactTotalXP;
                element.maxBar = xpForNextPoint;
                element.level = numPointsAvailableToSpend + artifactPointsSpent
                element.percentage = element:CalculatePercentage(element.value, element.maxBar)
                element:UpdateStatusBar(element.value, 0, element.maxBar)
            end);
        else
            self.name = nil
            self.value = 0
            self.maxBar = 0
            self.totalXP = 0
            self.level = 0
            self.percentage = 0
            self:UpdateStatusBar(self.value, 0, self.maxBar)
        end
    end

    function artifact_proto:SetTooltip(tooltip)
        if not self.name or self.maxBar == 0 then
            tooltip:AddLine(ARTIFACT)
        else
            tooltip:AddLine(self.name .. " (" .. self.level .. ")")
            tooltip:AddLine(ARTIFACT_POWER_BAR:format(self.value, self.maxBar))
        end
    end
end
--------------------------------------------------
-- Anima
--------------------------------------------------
local anima_proto = Mixin({}, element_proto)

do
    function anima_proto:GetCurrencyInfo()
        local currencyID = C_CovenantSanctumUI.GetAnimaInfo()
        return C_CurrencyInfo.GetCurrencyInfo(currencyID)
    end

    function anima_proto:HasData()
        return self:GetCurrencyInfo() ~= nil
    end

    function anima_proto:Update()
        local currencyInfo = self:GetCurrencyInfo()
        if currencyInfo then
            self.value = currencyInfo.quantity
            self.maxBar = currencyInfo.maxQuantity
        else
            self.value = 0
            self.maxBar = 0
        end

        self.level = C_CovenantSanctumUI.GetRenownLevel()
        self.percentage = self:CalculatePercentage(self.value, self.maxBar)

        self:UpdateStatusBar(self.value, 0, self.maxBar)
    end

    function anima_proto:SetTooltip(tooltip)
        if self.maxBar == 0 then
            tooltip:AddLine(ANIMA)
        else
            tooltip:AddDoubleLine("|cffFF3333" .. RENOWN .. " " .. LEVEL .. ": ", self.level)
            tooltip:AddDoubleLine("|cff99CCFF" .. ANIMA_DIVERSION_CURRENCY_TOOLTIP_TITLE .. ": ", EXP_PATTERN:format(self.value, self.maxBar, self.percentage))
        end
    end
end

--------------------------------------------------
-- Pet Experience
--------------------------------------------------
local pet_experience_proto = Mixin({ unit = "pet" }, element_proto)

do
    function pet_experience_proto:Update()
        local value, max = GetPetExperience()
        self.value = value or 0
        self.max = max or 0
        self.percentage = self:CalculatePercentage(self.value, self.max)
        self:UpdateStatusBar(self.value, 0, self.max)
    end

    function pet_experience_proto:SetTooltip(tooltip)
        if self.max == 0 then
            tooltip:AddLine(PET_EXPERIENCE)
        else
            local left = "|cff0090FF" .. PET .. " " .. XP .. ":|r"
            local right = EXP_PATTERN:format(self.value, self.max, self.percentage)
            tooltip:AddDoubleLine(left, right)
        end
    end
end

--------------------------------------------------
-- House Favor
--------------------------------------------------
local house_favor_proto = Mixin({}, element_proto)

do
    function house_favor_proto:HasData()
        return C_Housing.GetTrackedHouseGuid() ~= nil
    end

    -- the answer is HOUSE_LEVEL_FAVOR_UPDATED (Blizzard's HouseFavorBar requests it on show)
    function house_favor_proto:OnShow()
        local guid = C_Housing.GetTrackedHouseGuid()
        if guid then
            C_Housing.GetCurrentHouseLevelFavor(guid)
        end
    end

    function house_favor_proto:SetFavor(info)
        self.info = info
        self:Update()
    end

    -- renders the last HOUSE_LEVEL_FAVOR_UPDATED payload only, requesting here would loop
    function house_favor_proto:Update()
        local info = self.info
        if info then
            self.level = info.houseLevel
            self.value = info.houseFavor
            self.minBar = C_Housing.GetHouseLevelFavorForLevel(self.level)
            self.maxBar = C_Housing.GetHouseLevelFavorForLevel(self.level + 1)
            self.isMaxLevel = self.level >= C_Housing.GetMaxHouseLevel() or self.maxBar == 0
        else
            self.level = 0
            self.value = 0
            self.minBar = 0
            self.maxBar = 0
            self.isMaxLevel = false
        end

        if self.isMaxLevel then
            self:UpdateStatusBar(1, 0, 1)
        else
            self:UpdateStatusBar(self.value, self.minBar, self.maxBar)
        end
    end

    function house_favor_proto:SetTooltip(tooltip)
        if not self.info then
            tooltip:AddLine(HOUSE_FAVOR)
        else
            local color = BarColors[BarsEnum.HouseFavor]
            tooltip:AddLine(color:WrapTextInColorCode(HOUSE_LEVEL:format(self.level)))
            if self.isMaxLevel then
                tooltip:AddLine(HOUSE_FAVOR_MAX_PATTERN:format(self.value), 1, 1, 1)
            else
                tooltip:AddLine(HOUSE_FAVOR_PATTERN:format(self.value, self.maxBar), 1, 1, 1)
            end
        end
    end
end

--------------------------------------------------
-- Manager
--------------------------------------------------
local frame = CreateFrame("Frame", "TaintedExperienceBar", UIParent)
frame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 10, 220)
frame:RegisterEvent("PLAYER_LOGIN")
frame:CreateBackdrop()

function frame:OnEvent(event, ...)
    if event == "PLAYER_LOGIN" then
        -- read at login, so edit addons can change it (#11)
        self:SetSize(C.chat.width, 8)

        self:CreateBar("Experience", experience_proto)
        self:CreateBar("Reputation", reputation_proto)

        if HAS_HONOR then
            self:CreateBar("Honor", honor_proto)
        end

        if HAS_ARTIFACT then
            self:CreateBar("Artifact", artifact_proto)
        end

        if HAS_AZERITE then
            self:CreateBar("Azerite", azerite_proto)
        end

        if HAS_ANIMA then
            self:CreateBar("Anima", anima_proto)
        end

        if HAS_PET_XP then
            self:CreateBar("PetExperience", pet_experience_proto)
        end

        if HAS_HOUSING then
            self:CreateBar("HouseFavor", house_favor_proto)
        end

        local index = E:GetExperienceBarIndex() or BarsEnum.Experience
        if not bars[index] or not bars[index]:HasData() then
            index = BarsEnum.Experience
        end
        local bar = bars[index]
        if index == BarsEnum.Experience and bar and bar:IsMaxLevel() then
            EnableBar(BarsEnum.Reputation)
        else
            EnableBar(index)
        end

        self:RegisterEvent("PLAYER_ENTERING_WORLD")

        -- Experience
        self:RegisterEvent("ENABLE_XP_GAIN")
        self:RegisterEvent("DISABLE_XP_GAIN")
        self:RegisterEvent("UPDATE_EXPANSION_LEVEL")
        self:RegisterEvent("PLAYER_XP_UPDATE")
        self:RegisterUnitEvent("UNIT_LEVEL", "player")

        -- Reputation
        self:RegisterEvent("UPDATE_FACTION")
        if HAS_MAJOR_FACTIONS then
            self:RegisterEvent("MAJOR_FACTION_RENOWN_LEVEL_CHANGED")
        end

        if HAS_HONOR then
            self:RegisterEvent("HONOR_XP_UPDATE")
            self:RegisterEvent("ZONE_CHANGED")
            self:RegisterEvent("ZONE_CHANGED_NEW_AREA")
        end

        if HAS_ARTIFACT then
            self:RegisterEvent("ARTIFACT_XP_UPDATE")
            self:RegisterUnitEvent("UNIT_INVENTORY_CHANGED", "player")
            self:RegisterEvent("UPDATE_EXTRA_ACTIONBAR")
        end

        if HAS_AZERITE then
            self:RegisterEvent("AZERITE_ITEM_EXPERIENCE_CHANGED")
            -- only an equipped azerite item shows data, so BAG_UPDATE isn't needed
            self:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
        end

        -- Pet Experience
        if HAS_PET_XP then
            self:RegisterUnitEvent("UNIT_PET", "player")
            self:RegisterEvent("UNIT_PET_EXPERIENCE")
            -- the pet's max XP changes on its level up (MoP: when the player levels)
            self:RegisterUnitEvent("UNIT_LEVEL", "player", "pet")
        end

        if HAS_HOUSING then
            self:RegisterEvent("HOUSE_LEVEL_FAVOR_UPDATED")
            self:RegisterEvent("TRACKED_HOUSE_CHANGED")
        end

        self:UnregisterEvent(event)
    elseif event == "PLAYER_ENTERING_WORLD" then
        for _, bar in next, bars do
            bar:Update()
        end
    elseif event == "HOUSE_LEVEL_FAVOR_UPDATED" then
        local info = ...
        if info.houseGUID == C_Housing.GetTrackedHouseGuid() then
            bars[BarsEnum.HouseFavor]:SetFavor(info)
        end
    elseif event == "TRACKED_HOUSE_CHANGED" then
        local bar = bars[BarsEnum.HouseFavor]
        bar:SetFavor(nil)
        if ... and bar:IsShown() then
            bar:OnShow()
        end
    elseif event == "UNIT_LEVEL" and ... == "pet" then
        bars[BarsEnum.PetExperience]:Update()
    else
        if (event == "UNIT_LEVEL") then
            local bar = bars[BarsEnum.Experience]
            if bar and bar:IsMaxLevel() then
                EnableBar(BarsEnum.Reputation)
            end
        end

        local bar = bars[BarEvents[event]]
        if bar then
            bar:Update()
        end
    end
end

function frame:CreateBar(name, proto)
    local index = BarsEnum[name]
    if not index then return end

    local texture = A.textures.blank
    local color = BarColors[index]

    local element = Mixin(CreateFrame("Frame", "Tainted" .. name, self), proto)
    element:SetAllPoints()
    element:SetScript("OnEnter", element.OnEnter)
    element:SetScript("OnLeave", element.OnLeave)
    element:SetScript("OnMouseUp", element.OnMouseUp)
    element:SetScript("OnShow", element.OnShow)
    element.index = index

    local bg = element:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(element)
    bg:SetDrawLayer("BACKGROUND", 0)
    bg:SetTexture(texture)
    bg.multiplier = C.general.background.multiplier or 0.15
    element.bg = bg

    local exp = CreateFrame("StatusBar", element:GetName() .. "Exp", element)
    exp:SetAllPoints(element)
    exp:SetStatusBarTexture(texture)
    exp:SetFrameStrata("MEDIUM")
    exp:SetFrameLevel(element:GetFrameLevel() + 4)
    exp:SetOrientation("HORIZONTAL")
    exp:SetMinMaxValues(0, 1)
    exp:SetValue(0)
    exp:EnableMouse()
    element.Exp = exp

    if index == BarsEnum.Experience then
        local restedColor = BarColors[BarsEnum.Rested]

        local rested = CreateFrame("StatusBar", element:GetName() .. "Rested", exp)
        rested:SetAllPoints(exp)
        rested:SetStatusBarTexture(texture)
        rested:SetStatusBarColor(restedColor:GetRGB())
        rested:SetFrameStrata("MEDIUM")
        rested:SetFrameLevel(exp:GetFrameLevel() - 1)
        rested:SetOrientation("HORIZONTAL")
        rested:SetMinMaxValues(0, 1)
        rested:SetValue(0)
        rested:SetReverseFill(false)
        rested:SetClipsChildren(true)
        rested:SetAlpha(0.50)
        element.Rested = rested
    end

    element:UpdateColor(color)

    element:Hide()

    bars[index] = element
end

frame:SetScript("OnEvent", frame.OnEvent)
