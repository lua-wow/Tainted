local _, ns = ...
local E, L = ns.E, ns.L
local MODULE = E:GetModule("DataTexts")
local KeyStone = E:GetModule("KeyStone")

-- Blizzard
local INVSLOT_FIRST_EQUIPPED = _G.INVSLOT_FIRST_EQUIPPED or 1
local INVSLOT_LAST_EQUIPPED = _G.INVSLOT_LAST_EQUIPPED or 19

local MAX_SPELL_SCHOOLS = _G.MAX_SPELL_SCHOOLS or 7

local CR_DODGE = _G.CR_DODGE or 3
local CR_PARRY = _G.CR_PARRY or 4
local CR_HIT_SPELL = _G.CR_HIT_SPELL or 8
local CR_CRIT_MELEE = _G.CR_CRIT_MELEE or 9
local CR_CRIT_RANGED = _G.CR_CRIT_RANGED or 10
local CR_CRIT_SPELL = _G.CR_CRIT_SPELL or 11
local CR_SPEED = _G.CR_SPEED or 14
local CR_LIFESTEAL = _G.CR_LIFESTEAL or 17
local CR_HASTE_MELEE = _G.CR_HASTE_MELEE or 18
local CR_AVOIDANCE = _G.CR_AVOIDANCE or 21
local CR_MASTERY = _G.CR_MASTERY or 26
local CR_VERSATILITY_DAMAGE_DONE = _G.CR_VERSATILITY_DAMAGE_DONE or 29
local CR_VERSATILITY_DAMAGE_TAKEN = _G.CR_VERSATILITY_DAMAGE_TAKEN or 31

local GetAverageItemLevel = _G.GetAverageItemLevel
local GetAvoidance = _G.GetAvoidance
local GetBlockChance = _G.GetBlockChance
local GetCombatRating = _G.GetCombatRating
local GetCombatRatingBonus = _G.GetCombatRatingBonus
local GetCritChance = _G.GetCritChance
local GetDodgeChance = _G.GetDodgeChance
local GetHaste = _G.GetHaste
local GetInventoryItemDurability = _G.GetInventoryItemDurability
local GetInventoryItemID = _G.GetInventoryItemID
local GetLifesteal = _G.GetLifesteal
local GetMasteryEffect = _G.GetMasteryEffect
local GetParryChance = _G.GetParryChance
local GetPowerRegen = _G.GetPowerRegen
local GetRangedCritChance = _G.GetRangedCritChance
local GetShieldBlock = _G.GetShieldBlock
local GetSpeed = _G.GetSpeed
local GetSpellBonusDamage = _G.GetSpellBonusDamage
local GetSpellBonusHealing = _G.GetSpellBonusHealing
local GetSpellCritChance = _G.GetSpellCritChance
local GetSpellHitModifier = _G.GetSpellHitModifier
local IsShiftKeyDown = _G.IsShiftKeyDown
local UnitClass = _G.UnitClass
local UnitLevel = _G.UnitLevel
local UnitStat = _G.UnitStat
local UnitAttackPower = _G.UnitAttackPower
local UnitDefense = _G.UnitDefense

-- Mine
local DATATEXT_STRING = "%s %s"
local PERCENTAGE_STRING = "(%.0f%%)"

local DURABILITY = _G.DURABILITY or "Durability"
local ITEM_LEVEL = _G.ITEM_UPGRADE_STAT_AVERAGE_ITEM_LEVEL or "Item Level"
local LEVEL = _G.LEVEL or "Level"
local STATS = _G.PET_BATTLE_STATS_LABEL or "Stats"
local STAT_STRENGTH = _G.SPELL_STAT1_NAME or "Strength"
local STAT_AGILITY = _G.SPELL_STAT2_NAME or "Agility"
local STAT_STAMINA = _G.SPELL_STAT3_NAME or "Stamina"
local STAT_INTELLECT = _G.SPELL_STAT4_NAME or "Intellect"
local STAT_SPIRIT = _G.SPELL_STAT5_NAME or "Spirit"
local STAT_ARMOR = _G.STAT_ARMOR or "Armor"
local STAT_CRITICAL_STRIKE = _G.STAT_CRITICAL_STRIKE or "Critical Strike"
local STAT_HASTE = _G.STAT_HASTE or "Haste"
local STAT_MASTERY = _G.STAT_MASTERY or "Mastery"
local STAT_VERSATILITY = _G.STAT_VERSATILITY or "Versatility"
local STAT_AVOIDANCE = _G.STAT_AVOIDANCE or "Avoidance"
local STAT_LIFESTEAL = _G.STAT_LIFESTEAL or "Leech"
local STAT_SPEED = _G.STAT_SPEED or "Speed"
local STAT_BLOCK = _G.STAT_BLOCK or "Block"
local STAT_DODGE = _G.STAT_DODGE or "Dodge"
local STAT_PARRY = _G.STAT_PARRY or "Parry"

local PRIMARY_STATS = _G.PRIMARY_STATS or "Primary Stats"
local SECONDARY_STATS = _G.SECONDARY_STATS or "Secondary Stats"
local CURRENCY = _G.CURRENCY or "Currency"
local KEY_STONES = L.KEY_STONES or "Key Stones"
local TOGGLE_CHARACTER_TEXT = L.TOGGLE_CHARACTER_TEXT
local HIT_CHANCE = L.HIT_CHANCE or "Hit Chance"
local MANA_REGEN = L.MANA_REGEN or "Mana Regen"
local MANA_PER_SEC = L.MANA_PER_SEC
local HEALING_BONUS = L.HEALING_BONUS or "Healing Bonus"
local ATTACK_POWER = _G.STAT_ATTACK_POWER or "Attack Power"
local SPELL_POWER = _G.STAT_SPELLPOWER or "Spell Power"
local DEFENSE = _G.DEFENSE or "Defense"
local DUNGEON_SCORE = _G.DUNGEON_SCORE or "Mythic+ Rating"

local CURRENCIES = {
    { currencyID = 3028, enabled = E.isStandard },  -- Restored Coffer Key
    -- Midnight crests
    { currencyID = 3442, enabled = E.isStandard },  -- Adventurer
    { currencyID = 3443, enabled = E.isStandard },  -- Veteran
    { currencyID = 3444, enabled = E.isStandard },  -- Champion
    { currencyID = 3445, enabled = E.isStandard },  -- Hero
    { currencyID = 3446, enabled = E.isStandard },  -- Myth
}


local slots = {}

local character_proto = {
    threshold = 10
}

local SortKeyStone = function(a, b)
    if not a or not b then return false end
    if a.realm ~= b.realm then
        if a.realm == E.realm then
            return true
        end
        return a.realm < b.realm
    end
    if a.level ~= b.level then
        return a.level > b.level
    end
    return a.name < b.name
end

function character_proto:UpdateKeyStones()
    self.keystones = table.wipe(self.keystones or {})

    for realm, realmData in next, TaintedDatabase do
        if type(realmData) == "table" then
            for name, charData in next, realmData do
                if KeyStone and type(charData) == "table" and charData.keystone then
                    local vault = charData.vault
                    local info = KeyStone:IsCurrentWeek(charData.keystone) and KeyStone:Parse(charData.keystone) or nil
                    if info then
                        local row = {
                            realm = realm,
                            name = name,
                            keystone = charData.keystone,
                            level = info.level,
                            vault = {
                                level = vault and vault.level or nil,
                                progress = vault and vault.progress or nil,
                                threshold = vault and vault.threshold or nil,
                            }
                        }
                        table.insert(self.keystones, row)
                    end
                end
            end
        end
	end

    table.sort(self.keystones, SortKeyStone)
end

function character_proto:CreateTooltip(tooltip)
    local isShiftKeyDown = IsShiftKeyDown()

    -- on mainline it re-lays out Blizzard's stats pane from addon code; the stat APIs below do not need it
    if E.isClassic then
        PaperDollFrame_UpdateStats()
    end

    -- mainline: stat APIs return secrets while stats are restricted (SecretWhenUnitStatsRestricted)
    local secretStats = C_Secrets and C_Secrets.ShouldUnitStatsBeSecret()

    self:UpdateKeyStones()

    -- player info
    local name = E.name
    local level = UnitLevel(self.unit)
    local class = select(2, UnitClass(self.unit))
    local classColor = E.colors.class[class]
    tooltip:AddDoubleLine(name, E.realm, classColor.r, classColor.g, classColor.b, 1.0, 1.0, 1.0)
    tooltip:AddLine(" ")

    tooltip:AddLine(STATS)
    tooltip:AddDoubleLine(LEVEL, level, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
    
    local averageItemLevel = GetAverageItemLevel()
    tooltip:AddDoubleLine(ITEM_LEVEL, ("%.2f"):format(averageItemLevel), 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
    
    tooltip:AddLine(" ")
    
    -- primary stats
    if not secretStats then
        tooltip:AddLine(PRIMARY_STATS)

        local strength = UnitStat(self.unit, _G.LE_UNIT_STAT_STRENGTH or 1)
        tooltip:AddDoubleLine(STAT_STRENGTH, strength, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)

        local agility = UnitStat(self.unit, _G.LE_UNIT_STAT_AGILITY or 2)
        tooltip:AddDoubleLine(STAT_AGILITY, agility, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)

        local intellect = UnitStat(self.unit, _G.LE_UNIT_STAT_INTELLECT or 4)
        tooltip:AddDoubleLine(STAT_INTELLECT, intellect, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)

        if LE_UNIT_STAT_SPIRIT then
            local spirit = UnitStat(self.unit, _G.LE_UNIT_STAT_SPIRIT or 5)
            tooltip:AddDoubleLine(STAT_SPIRIT, spirit, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
        end

        local stamina = UnitStat(self.unit, _G.LE_UNIT_STAT_STAMINA or 3)
        tooltip:AddDoubleLine(STAT_STAMINA, stamina, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
        
        do
            local baselineArmor, effectiveArmor, armor, bonusArmor = UnitArmor(self.unit)
            tooltip:AddDoubleLine(STAT_ARMOR, armor, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
        end
        
        tooltip:AddLine(" ")
    end
    
    -- secondary stats
    if not secretStats then
        tooltip:AddLine(SECONDARY_STATS)

        -- critical strike
        local criticalStrike, criticalStrikeRating, criticalStrikeRatingBonus = self:GetCriticalStrike()
        local criticalStrikeText = E.isVanilla and ("%0.2f%%"):format(criticalStrike) or ("%d (%0.2f%%)"):format(criticalStrikeRating, criticalStrike)
        tooltip:AddDoubleLine(STAT_CRITICAL_STRIKE, criticalStrikeText, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
        
        -- haste
        local haste, hasteRating, hasteRatingBonus = self:GetHaste()
        if haste then
            tooltip:AddDoubleLine(STAT_HASTE, ("%d (%0.2f%%)"):format(hasteRating, haste), 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
        end
        
        -- mastery
        local mastery, masteryRating, masteryBonus = self:GetMastery()
        if mastery then
            tooltip:AddDoubleLine(STAT_MASTERY, ("%d (%0.2f%%)"):format(masteryRating, mastery), 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
        end
        
        -- versatility
        local versatility, versatilityDamageBonus, versatilityDamageTakenReduction = self:GetVersatility()
        if versatility then
            tooltip:AddDoubleLine(STAT_VERSATILITY, ("%d (%0.2f%% / %0.2f%%)"):format(versatility, versatilityDamageBonus, versatilityDamageTakenReduction), 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
        end
        
        -- avoidance
        local avoidance, avoidanceRating, avoidanceRatingBonus = self:GetAvoidance()
        if avoidance and avoidanceRating ~= 0 then
            tooltip:AddDoubleLine(STAT_AVOIDANCE, ("%d (%0.2f%%)"):format(avoidanceRating, avoidance), 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
        end

        -- leech
        local lifesteal, lifestealRating, lifestealRatingBonus = self:GetLeech()
        if lifesteal and lifestealRating ~= 0 then
            tooltip:AddDoubleLine(STAT_LIFESTEAL, ("%d (%0.2f%%)"):format(lifestealRating, lifesteal), 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
        end

        -- speed
        local speed, speedRating, speedRatingBonus = self:GetSpeed()
        if speed and speedRating ~= 0 then
            tooltip:AddDoubleLine(STAT_SPEED, ("%d (%0.2f%%)"):format(speedRating, speed), 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
        end

        -- block
        local block, shieldBlock = self:GetBlock()
        if block and block ~= 0 then
            tooltip:AddDoubleLine(STAT_BLOCK, ("%0.2f%%"):format(block), 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
        end

        -- dodge
        local dodge, dodgeRating, dodgeRatingBonus = self:GetDodge()
        if dodge and dodgeRating ~= 0 then
            tooltip:AddDoubleLine(STAT_DODGE, ("%d (%0.2f%%)"):format(dodgeRating, dodge), 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
        end

        -- parry
        local parry, parryRating, parryRatingBonus = self:GetParry()
        if parry and parryRating ~= 0 then
            tooltip:AddDoubleLine(STAT_PARRY, ("%d (%0.2f%%)"):format(parryRating, parry), 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
        end

        -- hit change
        local hitMod = self:GetSpellHitModifier()
        if hitMod and hitMod > 0 then
            tooltip:AddDoubleLine(HIT_CHANCE, ("%0.2f%%"):format(hitMod), 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
        end

        -- mana regen
        local regen = self:GetManaRegen()
        if regen then
            tooltip:AddDoubleLine(MANA_REGEN, MANA_PER_SEC:format(regen), 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
        end

        -- healing bonus
        local bonusHealing = self:GetSpellBonusHealing()
        if bonusHealing then
            tooltip:AddDoubleLine(HEALING_BONUS, ("%d"):format(bonusHealing), 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
        end

        -- attack power
        local attackPower = self:GetAttackPower()
        if attackPower and attackPower > 0 then
            tooltip:AddDoubleLine(ATTACK_POWER, ("%d"):format(attackPower), 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
        end

        -- spell power
        local spellPower = GetSpellBonusDamage and self:GetSpellBonusDamage()
        if spellPower and spellPower > 0 then
            tooltip:AddDoubleLine(SPELL_POWER, ("%d"):format(spellPower), 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
        end

        -- defense
        local defense = self:GetDefense()
        if defense and defense > 0 then
            tooltip:AddDoubleLine(DEFENSE, ("%d"):format(defense), 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
        end

        tooltip:AddLine(" ")
    end
    
    tooltip:AddLine(DURABILITY)
    
    local b = 0
    for k, row in next, slots do
        local g = math.max(row.percentage * 2, 1)
        local r = (1 - g) + 0.5
        tooltip:AddDoubleLine(row.slotName, ("%.0f%%"):format(row.percentage * 100), 1.0, 1.0, 1.0, r, g, b)
    end
    
    local hasCurrency = false
    for _, row in next, CURRENCIES do
        if row.enabled then
            local currency = C_CurrencyInfo.GetCurrencyInfo(row.currencyID)
            if currency then
                if not hasCurrency then
                    tooltip:AddLine(" ")
                    tooltip:AddLine(CURRENCY)
                    hasCurrency = true
                end
                local icon = "|T" .. currency.iconFileID .. ":16:16:0:0:64:64:4:60:4:60|t "
                local quantityText = currency.quantity
                if currency.maxQuantity > 0 then
                    quantityText = quantityText .. " / " .. currency.maxQuantity
                end
                if currency.canEarnPerWeek == true then
                    quantityText = quantityText .. (" (%d/%d Weekly)"):format(currency.quantityEarnedThisWeek, currency.maxWeeklyQuantity)
                end
                tooltip:AddDoubleLine(icon .. currency.name, quantityText, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
            end
        end
    end
    
    local score = self:GetDungeonScore()
    local length = #self.keystones
    if score or length > 0 then
        tooltip:AddLine(" ")
        tooltip:AddLine(KEY_STONES)

        if score then
            local color = C_ChallengeMode.GetDungeonScoreRarityColor(score) or HIGHLIGHT_FONT_COLOR
            tooltip:AddDoubleLine(DUNGEON_SCORE, score, 1.0, 1.0, 1.0, color.r, color.g, color.b)
        end

        for index, row in next, self.keystones do
            if isShiftKeyDown or index <= self.threshold then
                local color = (row.name == E.name and row.realm == E.realm) and E.colors.class[E.class] or E.colors.white
                local left = (row.realm == "") and row.name or ("%s - %s"):format(row.name, row.realm)
                local right = row.keystone
                if row.vault and row.vault.progress and row.vault.threshold then
                    right = row.vault.progress .. "/" .. row.vault.threshold .. " - " .. right
                end
                tooltip:AddDoubleLine(left, right, color.r, color.g, color.b, 1.0, 1.0, 1.0)
            end
        end

        if (length > self.threshold) and (not isShiftKeyDown) then
            tooltip:AddLine(L.HOLD_SHIFT_TO_SHOW_ALL_CHARACTERS, 0.70, 0.70, 0.70)
        end
    end

    tooltip:AddLine(" ")
    tooltip:AddLine(TOGGLE_CHARACTER_TEXT)
end

function character_proto:GetCriticalStrike()
    local holySchool = 2 -- start at 2 to skip physical damage
    local minCrit = GetSpellCritChance(holySchool)
    
    self.spellCrit = table.wipe(self.spellCrit or {})
    self.spellCrit[holySchool] = minCrit
    for school = (holySchool+1), MAX_SPELL_SCHOOLS do
        local spellCrit = GetSpellCritChance(school)
        minCrit = min(minCrit, spellCrit)
        self.spellCrit[school] = spellCrit
    end
    
    local spellCrit = minCrit
    local rangedCrit = GetRangedCritChance()
    local meleeCrit = GetCritChance()
    
    local rating, critChance
    if (spellCrit >= rangedCrit and spellCrit >= meleeCrit) then
        critChance = spellCrit;
        rating = CR_CRIT_SPELL;
    elseif (rangedCrit >= meleeCrit) then
        critChance = rangedCrit;
        rating = CR_CRIT_RANGED;
    else
        critChance = meleeCrit;
        rating = CR_CRIT_MELEE;
    end
    
    local critChanceRating = GetCombatRating(rating)
    local critChanceRatingBonus = GetCombatRatingBonus(rating)

    return critChance, critChanceRating, critChanceRatingBonus
end

function character_proto:GetHaste()
    if E.isVanilla then return end
    local rating = CR_HASTE_MELEE
    local haste = GetHaste()
    local hasteRating = GetCombatRating(rating)
    local hasteRatingBonus = GetCombatRatingBonus(rating)
    return haste, hasteRating, hasteRatingBonus
end

function character_proto:GetMastery()
    if not GetMasteryEffect then return end
    local rating = CR_MASTERY
    local mastery, bonusCoeff = GetMasteryEffect()
    local masteryRating = GetCombatRating(rating)
    local masteryBonus = GetCombatRatingBonus(rating) * bonusCoeff
    return mastery, masteryRating, masteryBonus
end

function character_proto:GetVersatility()
    if not GetVersatilityBonus then return end
    local versatility = GetCombatRating(CR_VERSATILITY_DAMAGE_DONE)
    local versatilityDamageBonus = GetCombatRatingBonus(CR_VERSATILITY_DAMAGE_DONE) + GetVersatilityBonus(CR_VERSATILITY_DAMAGE_DONE)
    local versatilityDamageTakenReduction = GetCombatRatingBonus(CR_VERSATILITY_DAMAGE_TAKEN) + GetVersatilityBonus(CR_VERSATILITY_DAMAGE_TAKEN)
    return versatility, versatilityDamageBonus, versatilityDamageTakenReduction
end

function character_proto:GetAvoidance()
    if not GetAvoidance then return end
    local rating = CR_AVOIDANCE
    local avoidance = GetAvoidance()
    local avoidanceRating = GetCombatRating(rating)
    local avoidanceRatingBonus = GetCombatRatingBonus(rating)
    return avoidance, avoidanceRating, avoidanceRatingBonus
end

function character_proto:GetLeech()
    if not GetLifesteal then return end
    local rating = CR_LIFESTEAL
    local lifesteal = GetLifesteal()
    local lifestealRating = GetCombatRating(rating)
    local lifestealRatingBonus = GetCombatRatingBonus(rating)
    return lifesteal, lifestealRating, lifestealRatingBonus
end

function character_proto:GetSpeed()
    if not GetSpeed then return end
    local rating = CR_SPEED
    local speed = GetSpeed()
    local speedRating = GetCombatRating(rating)
    local speedRatingBonus = GetCombatRatingBonus(rating)
    return speed, speedRating, speedRatingBonus
end

function character_proto:GetBlock()
    local block = GetBlockChance()
    local shieldBlock = GetShieldBlock()
    return block, shieldBlock
end

function character_proto:GetDodge()
    local rating = CR_DODGE
    local dodge = GetDodgeChance()
    local dodgeRating = GetCombatRating(rating)
    local dodgeRatingBonus = GetCombatRatingBonus(rating)
    return dodge, dodgeRating, dodgeRatingBonus
end

function character_proto:GetParry()
    local rating = CR_PARRY
    local parry = GetParryChance()
    local parryRating = GetCombatRating(rating)
    local parryRatingBonus = GetCombatRatingBonus(rating)
    return parry, parryRating, parryRatingBonus
end

function character_proto:GetPowerRegen()
    local powerType = UnitPowerType("player")
    if powerType ~= Enum.PowerType.Mana then return end
    local basePowerRegen, castingPowerRegen = GetPowerRegen()
    return basePowerRegen, castingPowerRegen
end

function character_proto:GetManaRegen()
    local baseManaRegen, castingManaRegen = GetManaRegen()
    return InCombatLockdown() and castingManaRegen or baseManaRegen or nil
end

function character_proto:GetSpellBonusHealing()
    return GetSpellBonusHealing()
end

function character_proto:GetSpellHitModifier()
    local rating = CR_HIT_SPELL
    local hitMod = GetSpellHitModifier()
    local hitModRating = GetCombatRating(rating)
    local hitModRatingBonus = GetCombatRatingBonus(rating)
    return hitMod, hitModRating, hitModRatingBonus
end

function character_proto:GetAttackPower()
    if not UnitAttackPower then return end
    local base, posBuff, negBuff = UnitAttackPower(self.unit)
    return base + posBuff + negBuff
end

-- defense skill exists until wrath; later builds return nothing useful
function character_proto:GetDefense()
    if not UnitDefense then return end
    local base, modifier = UnitDefense(self.unit)
    return base and (base + (modifier or 0)) or nil
end

-- mythic+ rating (mainline)
function character_proto:GetDungeonScore()
    if not (C_ChallengeMode and C_ChallengeMode.GetOverallDungeonScore) then return end
    local score = C_ChallengeMode.GetOverallDungeonScore()
    return (score and score > 0) and score or nil
end

function character_proto:GetSpellBonusDamage()
    local holySchool = 2 -- start at 2 to skip physical damage
    local minValue = GetSpellBonusDamage(holySchool)
    
    for school = (holySchool + 1), MAX_SPELL_SCHOOLS do
        local value = GetSpellBonusDamage(school)
        minValue = min(minValue, value)
    end
    
    return minValue
end

local SortByDurability = function(a, b)
    if (a.percentage ~= b.percentage) then
        return a.percentage < b.percentage
    end
    return a.slot < b.slot
end

function character_proto:OnEvent(event, ...)
    slots = table.wipe(slots or {})

    local lowest = 1

    for slot = INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED do
        local itemID = GetInventoryItemID("player", slot)
        if itemID ~= nil then
            local durability, max = GetInventoryItemDurability(slot)
            if durability then
                local percentage = durability / max
                local row = {
                    slot = slot,
                    slotName = L.SLOTS[slot] or UNKNOWN,
                    durability = durability,
                    max = max,
                    percentage = percentage
                }
                table.insert(slots, row)

                if percentage < lowest then
                    lowest = percentage
                end
            end
        end
    end

    table.sort(slots, SortByDurability)

    local item = slots[1]
    if item then
        local durability = PERCENTAGE_STRING:format(item.percentage * 100)
        self.Text:SetFormattedText(DATATEXT_STRING, self.name, self.color:WrapTextInColorCode(durability))
    else
        self.Text:SetText(self.name)
    end
end

function character_proto:Update()
    self:OnEvent("ForceUpdate")
end

function character_proto:Enable()
    if self.Text then
        self.Text:SetText(self.name)
    end

    self:RegisterEvent("MERCHANT_SHOW")
	self:RegisterEvent("PLAYER_ENTERING_WORLD")
	self:RegisterEvent("UPDATE_INVENTORY_DURABILITY")
	self:SetScript("OnEvent", self.OnEvent)
	self:SetScript("OnEnter", self.OnEnter)
	self:SetScript("OnLeave", self.OnLeave)
	self:Update()

    -- ToggleCharacter from a tainted click makes Blizzard's CharacterFrame OnShow compare secret
    -- PlayerFrame health values (Retail, Forever), so click the micro button from secure code instead
    local button = self.Button
    if not button then
        button = CreateFrame("Button", nil, self, "SecureActionButtonTemplate")
        button:SetAllPoints(self)
        button:RegisterForClicks("AnyUp", "AnyDown")
        button:SetAttribute("type", "click")
        button:SetAttribute("clickbutton", _G.CharacterMicroButton)
        button:SetScript("OnEnter", function() self:OnEnter() end)
        button:SetScript("OnLeave", function() self:OnLeave() end)
        self.Button = button
    end
    button:Show()
    return true
end

function character_proto:Disable()
    if self.Text then
        self.Text:SetText("")
    end

    self:UnregisterAllEvents()
	self:SetScript("OnEvent", nil)
	self:SetScript("OnEnter", nil)
	self:SetScript("OnLeave", nil)
    if self.Button then
        self.Button:Hide()
    end
    self:Hide()
end

MODULE:AddElement("Character", character_proto)
