local _, ns = ...
local E, C, L = ns.E, ns.C, ns.L
local MODULE = E:GetModule("DataTexts")
local ActionBars = E:GetModule("ActionBars")

-- Blizzard
local BACKPACK_CONTAINER = _G.BACKPACK_CONTAINER or 0
local NUM_BAG_SLOTS = _G.NUM_BAG_SLOTS or 4
local NUM_TOTAL_EQUIPPED_BAG_SLOTS = _G.NUM_TOTAL_EQUIPPED_BAG_SLOTS or 4

local IsLoggedIn = _G.IsLoggedIn
local GetMoney = _G.GetMoney

-- Mine
local BAGS = L.BAGS or "Bags"
local REAGENTS = L.REAGENTS or "Reagents"
local CHARACTER = L.CHARACTER or "Character"
local DEFICIT = L.DEFICIT or "Deficit"
local EARNED = L.EARNED or "Earned"
local PROFIT = L.PROFIT or "Profit"
local SESSION = L.SESSION or "Session"
local SPENT = L.SPENT or "Spent"
local TOGGLE_BAGS_BAR_TEXT = L.TOGGLE_BAGS_BAR_TEXT
local TOGGLE_BAGS_TEXT = L.TOGGLE_BAGS_TEXT
local TOTAL = L.TOTAL or "Total"


local gold_proto = {
    threshold = 15
}

function gold_proto:FormatMoney(value)
    -- split the absolute value: floor and % round negatives toward -inf
    local sign = (value < 0) and "-" or ""
    value = math.abs(value)
    local gold = math.floor(value / 10000)
    local silver = math.floor(value / 100 % 100)
    local copper = value % 100
    return ("%s%02d%s %02d%s %02d%s"):format(sign, gold, L.gold, silver, L.silver, copper, L.copper)
end

local SortByMoney = function(a, b)
    if not a or not b then
        return false
    end

    local realmA, realmB = a.realm or "", b.realm or ""

    if realmA ~= realmB then
        if realmA == E.realm then
            return true
        end
        if realmB == E.realm then
            return false
        end
        return realmA < realmB
    end

    if a.money ~= b.money then
        return a.money > b.money
    end

    return a.name < b.name
end

function gold_proto:UpdateCharacterList(tooltip)
    self.characters = table.wipe(self.characters or {})

    for realm, realmData in next, TaintedDatabase do
        if type(realmData) == "table" then
            for name, charData in next, realmData do
                local money = type(charData) == "table" and tonumber(charData.money or "")
                if money then
                    table.insert(self.characters, { realm = realm, name = (name or ""), money = money })
                end
            end
        end
	end

    table.sort(self.characters, SortByMoney)
end

function gold_proto:CreateTooltip(tooltip)
    local isShiftKeyDown = IsShiftKeyDown()

	tooltip:AddLine(SESSION)
	tooltip:AddDoubleLine(EARNED, self:FormatMoney(self.earned), 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
	tooltip:AddDoubleLine(SPENT, self:FormatMoney(self.spent), 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)

    local change = self.earned - self.spent
	if (change < 0) then
		tooltip:AddDoubleLine(DEFICIT, self:FormatMoney(change), 1.0, 0.0, 0.0, 1.0, 1.0, 1.0)
	elseif (change > 0) then
		tooltip:AddDoubleLine(PROFIT, self:FormatMoney(change), 0.0, 1.0, 0.0, 1.0, 1.0, 1.0)
	end

	tooltip:AddLine(" ")

    self:UpdateCharacterList()

    local total = 0
	tooltip:AddLine(CHARACTER)

    for index, row in next, self.characters do
        if isShiftKeyDown or index <= self.threshold then
            local color = (row.name == E.name and row.realm == E.realm) and E.colors.class[E.class] or E.colors.white
            local left = (row.realm == "") and row.name or ("%s - %s"):format(row.name, row.realm)
            tooltip:AddDoubleLine(left, self:FormatMoney(row.money), color.r, color.g, color.b, 1.0, 1.0, 1.0)
            total = total + row.money
        end
	end

    local length = #self.characters
    if (length > 0) and (length > self.threshold) and (not isShiftKeyDown) then
        tooltip:AddLine(L.HOLD_SHIFT_TO_SHOW_ALL_CHARACTERS, 0.70, 0.70, 0.70)
    end

	tooltip:AddLine(" ")
	tooltip:AddDoubleLine(TOTAL, self:FormatMoney(total), 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)

    -- warband gold is Retail only: Forever has the API (and claims money transfer) but no warband gold
    if E.isStandard and C_Bank.DoesBankTypeSupportMoneyTransfer(Enum.BankType.Account) then
        local warband = C_Bank.FetchDepositedMoney(Enum.BankType.Account)
        tooltip:AddLine(" ")
        tooltip:AddDoubleLine(L.WARBAND, self:FormatMoney(warband), 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
    end

    local bagSlots, bagFree, reagentSlots, reagentFree = self:GetBagUsage()
    tooltip:AddLine(" ")
    tooltip:AddDoubleLine(BAGS, ("%d / %d"):format(bagSlots - bagFree, bagSlots), 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
    if reagentSlots > 0 then
        tooltip:AddDoubleLine(REAGENTS, ("%d / %d"):format(reagentSlots - reagentFree, reagentSlots), 1.0, 1.0, 1.0, 1.0, 1.0, 1.0)
    end

    tooltip:AddLine(" ")
    tooltip:AddLine(TOGGLE_BAGS_TEXT)
    -- classic shows the bag slots inside the bags window
    if E.isMainline and ActionBars then
        tooltip:AddLine(TOGGLE_BAGS_BAR_TEXT)
    end
end

-- containers above 'NUM_BAG_SLOTS' are the reagent bag (mainline)
function gold_proto:GetBagUsage()
    local bagSlots, bagFree, reagentSlots, reagentFree = 0, 0, 0, 0

    for containerIndex = BACKPACK_CONTAINER, NUM_TOTAL_EQUIPPED_BAG_SLOTS do
        local numSlots = C_Container.GetContainerNumSlots(containerIndex)
        local freeSlots = C_Container.GetContainerNumFreeSlots(containerIndex)
        if containerIndex > NUM_BAG_SLOTS then
            reagentSlots = reagentSlots + numSlots
            reagentFree = reagentFree + freeSlots
        else
            bagSlots = bagSlots + numSlots
            bagFree = bagFree + freeSlots
        end
    end

    return bagSlots, bagFree, reagentSlots, reagentFree
end

function gold_proto:OnMouseDown()
    if IsShiftKeyDown() and E.isMainline and ActionBars and not C.bags.enabled then
        ActionBars:ToggleBagsBar()
    else
        ToggleAllBags()
    end
end

function gold_proto:OnEvent(event, ...)
    if not IsLoggedIn() then return end

    -- get player current money
    local money = GetMoney()

    -- baseline is the money seen at login, not the saved value: that one is stale
    -- when the last session didn't save, and its difference isn't this session's
    local change = money - (self.money or money)
    if (change < 0) then
        self.spent = self.spent - change
    elseif (change > 0) then
        self.earned = self.earned + change
    end
    self.money = money

    if self.Text then
        self.Text:SetText(self:FormatMoney(money))
    end

    -- update money in saved variables
    E:SetMoney(money)
end

function gold_proto:Update()
    self:OnEvent("ForceUpdate")
end

function gold_proto:Enable()
    self.spent = 0
    self.earned = 0
    self.money = nil

    if self.Text then
        local color = C.datatexts.colors.value
        self.Text:SetTextColor(color:GetRGB())
    end
    
	self:RegisterEvent("PLAYER_ENTERING_WORLD")
	self:RegisterEvent("PLAYER_TRADE_MONEY")
    self:RegisterEvent("PLAYER_MONEY")
	self:RegisterEvent("SEND_MAIL_COD_CHANGED")
	self:RegisterEvent("SEND_MAIL_MONEY_CHANGED")
	self:RegisterEvent("TRADE_MONEY_CHANGED")
	self:SetScript("OnEvent", self.OnEvent)
	self:SetScript("OnEnter", self.OnEnter)
	self:SetScript("OnLeave", self.OnLeave)
	self:SetScript("OnMouseDown", self.OnMouseDown)
	self:Update()
    return true
end

function gold_proto:Disable()
    if self.Text then
        self.Text:SetText("")
    end
    
	self:UnregisterAllEvents()
	self:SetScript("OnEvent", nil)
	self:SetScript("OnEnter", nil)
	self:SetScript("OnLeave", nil)
	self:SetScript("OnMouseDown", nil)
    self:Hide()
end

MODULE:AddElement("Gold", gold_proto)
