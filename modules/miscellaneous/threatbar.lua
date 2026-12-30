local _, ns = ...
local E, C = ns.E, ns.C

-- Blizzard
local issecretvalue = _G.issecretvalue
local UnitAffectingCombat = _G.UnitAffectingCombat
local UnitDetailedThreatSituation = _G.UnitDetailedThreatSituation
local UnitName = _G.UnitName

--------------------------------------------------
-- Threat Bar
--------------------------------------------------
if not C.miscellaneous.threatbar then return end

local element_proto = {
    unit = "player"
}

function element_proto:UpdateAnchor()
    local anchor = _G["TaintedChatRightDataText"]
    if anchor then
        self:ClearAllPoints()
        self:SetAllPoints(anchor)
    end
end

function element_proto:Update()
    if not UnitAffectingCombat("player") then return end

    local isTanking, status, percentage, _, _ = UnitDetailedThreatSituation(self.unit, "target")

    -- secret where threat is restricted (Retail/Forever instances, PvP): hide, as when there's no threat
    if issecretvalue(status) or not status then
        self:SetAlpha(0)
        return
    end

    percentage = percentage or 0

    self:SetValue(percentage)

    if self.Text then
        self.Text:SetFormattedText("%.2f%%", percentage)
    end

    if self.Value then
        self.Value:SetText(UnitName("target") or "")
    end

    local color = E.ColorGradient(percentage, E.colors.threat[1], E.colors.threat[2], E.colors.threat[3])
    if color then
        self:SetStatusBarColor(color.r, color.g, color.b)

        if self.bg then
            local mu = self.bg.multiplier or 1
            self.bg:SetVertexColor(color.r * mu, color.g * mu, color.b * mu)
        end
    end

    self:SetAlpha(1)
end

function element_proto:OnShow()
    self:RegisterEvent("PLAYER_TARGET_CHANGED")
    self:RegisterUnitEvent("UNIT_THREAT_LIST_UPDATE", "target")
    self:RegisterUnitEvent("UNIT_THREAT_SITUATION_UPDATE", "player")
end

function element_proto:OnHide()
    self:UnregisterEvent("PLAYER_TARGET_CHANGED")
    self:UnregisterEvent("UNIT_THREAT_LIST_UPDATE")
    self:UnregisterEvent("UNIT_THREAT_SITUATION_UPDATE")
end

function element_proto:OnEvent(event, ...)
    if event == "PLAYER_LOGIN" then
        if self.isInit then return end
        
        self:UnregisterEvent("PLAYER_LOGIN")

        -- read at login, so edit addons can change them (#11)
        local fontObject = E.GetFont(C.miscellaneous.font)
        self:SetStatusBarTexture(C.miscellaneous.texture)
        self.Text:SetFontObject(fontObject)
        self.Value:SetFontObject(fontObject)
        self.bg.multiplier = C.general.background.multiplier or 0.15

        self:RegisterEvent("PLAYER_ENTERING_WORLD")
        self:RegisterEvent("PLAYER_DEAD")
        self:RegisterEvent("PLAYER_REGEN_ENABLED")
        self:RegisterEvent("PLAYER_REGEN_DISABLED")
        self:Hide()
        self.isInit = true
    elseif event == "PLAYER_ENTERING_WORLD" then
        self:UpdateAnchor()
        self:Hide()
    elseif event == "PLAYER_REGEN_DISABLED" then
        if not self:IsShown() then
            self:Show()
            self:Update()
        end
    elseif event == "PLAYER_DEAD" or event == "PLAYER_REGEN_ENABLED" then
        if self:IsShown() then
            self:Hide()
        end
    else
        self:Update()
    end
end

local frame = Mixin(CreateFrame("StatusBar", nil, E.PetHider), element_proto)
frame:SetPoint("TOP", 0, -10)
frame:SetSize(230, 18)
frame:SetFrameStrata("HIGH")
frame:SetMinMaxValues(0, 100)
frame:CreateBackdrop()
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnShow", frame.OnShow)
frame:SetScript("OnHide", frame.OnHide)
frame:SetScript("OnEvent", frame.OnEvent)

local bg = frame:CreateTexture(nil, "BORDER")
bg:SetPoint("TOPLEFT", frame, 0, 0)
bg:SetPoint("BOTTOMRIGHT", frame, 0, 0)
bg:SetTexture(C.miscellaneous.texture)
bg:SetColorTexture(0, 0, 0)

local text = frame:CreateFontString(nil, "OVERLAY")
text:SetPoint("RIGHT", frame, -10, 0)

local value = frame:CreateFontString(nil, "OVERLAY")
value:SetPoint("LEFT", frame, 10, 0)

frame.bg = bg
frame.Text = text
frame.Value = value

E.ThreatBar = frame
