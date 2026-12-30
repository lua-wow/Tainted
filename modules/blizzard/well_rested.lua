local _, ns = ...
local E, C, A = ns.E, ns.C, ns.A
local MODULE = E:GetModule("Blizzard")

--------------------------------------------------
-- Well-Rested (Forever)
--------------------------------------------------
-- Standing on a Cozy Sleeping Bag gives Resting, which adds a Well-Rested stack every minute up to 3,
-- then renews it. Its duration restarts at every stack or renewal, so the countdown runs from the
-- last change instead.
-- Drawn over the mirror timers, in their look.
if not C.blizzard.wellrested then return end

local font = A.fonts.normal

local RESTING = 1331671
local WELL_RESTED = 429959
local MAX_STACKS = 3
local INTERVAL = 60

local LABEL = C_Spell.GetSpellName(WELL_RESTED) or "Well-Rested"

local WellRested = CreateFrame("Frame", "TaintedWellRested", UIParent)
WellRested:Hide()

local restingID, wellRestedID       -- auraInstanceIDs
local stacks, expiration, startTime = 0, nil, 0
local secondsLeft
local dirty                         -- auras were secret: rescan when they no longer are

local function OnUpdate(self)
    local elapsed = GetTime() - startTime
    self.StatusBar:SetValue(elapsed)

    local left = math.max(0, math.ceil(INTERVAL - elapsed))
    if left ~= secondsLeft then
        secondsLeft = left
        self.Text:SetFormattedText("%s %d/%d  %ds", LABEL, stacks, MAX_STACKS, left)
    end
end

local function SetStacks(aura)
    local count = aura and aura.applications or 0
    local expires = aura and aura.expirationTime
    if count ~= stacks or expires ~= expiration then
        stacks, expiration, startTime = count, expires, GetTime()
    end
end

local function Scan()
    local resting = C_UnitAuras.GetPlayerAuraBySpellID(RESTING)
    local wellRested = C_UnitAuras.GetPlayerAuraBySpellID(WELL_RESTED)
    restingID = resting and resting.auraInstanceID
    wellRestedID = wellRested and wellRested.auraInstanceID
    -- the progress towards the next stack is unknown here, so it counts from now
    stacks = wellRested and wellRested.applications or 0
    expiration = wellRested and wellRested.expirationTime
    startTime = GetTime()
end

local function OnEvent(self, event, _, info)
    if C_Secrets.ShouldAurasBeSecret() then
        dirty = true
        return self:Hide()
    end

    if event == "PLAYER_ENTERING_WORLD" or not info or info.isFullUpdate or dirty then
        dirty = nil
        Scan()
    else
        if info.addedAuras then
            for _, aura in next, info.addedAuras do
                if aura.spellId == RESTING then
                    restingID, startTime = aura.auraInstanceID, GetTime()
                elseif aura.spellId == WELL_RESTED then
                    wellRestedID = aura.auraInstanceID
                    SetStacks(aura)
                end
            end
        end
        if wellRestedID and info.updatedAuraInstanceIDs then
            for _, id in next, info.updatedAuraInstanceIDs do
                if id == wellRestedID then
                    SetStacks(C_UnitAuras.GetAuraDataByAuraInstanceID("player", id))
                end
            end
        end
        if info.removedAuraInstanceIDs then
            for _, id in next, info.removedAuraInstanceIDs do
                if id == restingID then
                    restingID = nil
                elseif id == wellRestedID then
                    wellRestedID, stacks, expiration = nil, 0, nil
                end
            end
        end
    end

    secondsLeft = nil
    self:SetShown(restingID ~= nil)
end

function WellRested:Init()
    self:SetSize(206, 18)
    -- the mirror timers' default spot: their container has no valid rect while it lays out no timer
    self:SetPoint("TOP", UIParent, "TOP", 0, -102)

    self:CreateBackdrop()

    local texture = C.unitframes.texture
    local color = E.colors.mirror.WELLRESTED

    local bar = CreateFrame("StatusBar", nil, self)
    bar:SetInside()
    bar:SetStatusBarTexture(texture)
    bar:SetStatusBarColor(color.r, color.g, color.b)
    bar:SetMinMaxValues(0, INTERVAL)
    self.StatusBar = bar

    local bg = bar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(bar)
    bg:SetTexture(texture)
    local mu = C.general.background.multiplier or 0.15
    bg:SetVertexColor(color.r * mu, color.g * mu, color.b * mu)

    local text = bar:CreateFontString(nil, "OVERLAY")
    text:SetPoint("CENTER", bar, "CENTER", 0, 0)
    text:SetFont(font, 10, nil)
    self.Text = text

    -- OnUpdate only runs while shown
    self:SetScript("OnUpdate", OnUpdate)
    self:SetScript("OnEvent", OnEvent)
    self:RegisterUnitEvent("UNIT_AURA", "player")
    self:RegisterEvent("PLAYER_ENTERING_WORLD")
end

MODULE.WellRested = WellRested
