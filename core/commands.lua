local _, ns = ...
local E = ns.E

-- Blizzard
local ReloadUI = _G.ReloadUI
local GetContainerNumSlots = _G.C_Container.GetContainerNumSlots
local GetContainerItemInfo = _G.C_Container.GetContainerItemInfo
local GetContainerItemQuestInfo = _G.C_Container.GetContainerItemQuestInfo
local GetItemInfoInstant = _G.C_Item.GetItemInfoInstant
local GetInventoryItemID = _G.GetInventoryItemID
local GetInventoryItemLink = _G.GetInventoryItemLink
local ItemClass = _G.Enum.ItemClass
local INVSLOT_FIRST_EQUIPPED = _G.INVSLOT_FIRST_EQUIPPED
local INVSLOT_LAST_EQUIPPED = _G.INVSLOT_LAST_EQUIPPED
local BACKPACK_CONTAINER = _G.BACKPACK_CONTAINER
local NUM_BAG_SLOTS = _G.NUM_BAG_SLOTS or 4
local BANK_CONTAINER = _G.BANK_CONTAINER or -1
local NUM_BANKBAGSLOTS = _G.NUM_BANKBAGSLOTS
local C_Bank = _G.C_Bank

--------------------------------------------------
-- Slash Commands
--------------------------------------------------
local keys = {}
local commands = {}

SLASH_TAINTED1 = "/tainted"
SlashCmdList["TAINTED"] = function(cmd)
    local msg = cmd:gsub("^ +", "")
    local command, arg = string.split(" ", msg, 2)
    arg = arg and arg:match("^%s*(.-)%s*$")
    
    if commands[command] then
        commands[command].func(arg)
    elseif commands[""] then
        -- unknown subcommand: show help
        commands[""].func()
    end
end

function E:AddCommand(command, handler, description)
    if not commands[command] then
        table.insert(keys, command)
        table.sort(keys)
    end

    commands[command] = {
        func = handler,
        description = description
    }
end

local help = function()
    E:print(E.version)
    print("usage: |cffff8000/tainted <command> [args]|r")
    for _, cmd in next, keys do
        local row = commands[cmd]
        if (row and row.description) then
            print("|cffff8000/tainted " .. cmd .. "|r:", row.description)
        end
    end
end

local spell = function(value)
    if value then
        local data = C_Spell.GetSpellInfo(tonumber(value) or value)
        if data then
            local isKnown = C_SpellBook.IsSpellKnown(data.spellID)
            E:print("Spell " .. data.name .. " (" .. data.spellID .. ")", isKnown)
        else
            E:print("Spell " .. value .. " not found.")
        end
    else
        E:print("Please, provide a spellID or spellName.")
    end
end

local function IsGear(classID)
    return classID == ItemClass.Weapon or classID == ItemClass.Armor
end

local function PrintGroup(title, rows)
    print(" ")
    print("|cffff8000" .. title .. "|r")
    for _, row in next, rows do
        print(row)
    end
end

local function ScanBag(bagID, gear, quests)
    for slot = 1, GetContainerNumSlots(bagID) do
        local info = GetContainerItemInfo(bagID, slot)
        if info then
            local classID = select(6, GetItemInfoInstant(info.itemID))
            local quest = GetContainerItemQuestInfo(bagID, slot)
            local row = info.hyperlink .. " " .. info.itemID
            if classID == ItemClass.Questitem or quest.isQuestItem or quest.questID then
                table.insert(quests, row)
            elseif IsGear(classID) then
                table.insert(gear, row)
            end
        end
    end
end

-- character bank only: purchased tabs on mainline, the bank container and bank bags on classic
local function GetBankBagIDs()
    if C_Bank and C_Bank.FetchPurchasedBankTabIDs then
        return C_Bank.FetchPurchasedBankTabIDs(Enum.BankType.Character)
    end
    local bagIDs = { BANK_CONTAINER }
    for bagID = NUM_BAG_SLOTS + 1, NUM_BAG_SLOTS + NUM_BANKBAGSLOTS do
        table.insert(bagIDs, bagID)
    end
    return bagIDs
end

local items = function()
    E:print("Items")
    print("|cffff8000Equipped|r")
    for slot = INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED do
        local itemID = GetInventoryItemID("player", slot)
        if itemID and IsGear(select(6, GetItemInfoInstant(itemID))) then
            print(GetInventoryItemLink("player", slot), itemID)
        end
    end

    local gear, quests = {}, {}
    for bagID = BACKPACK_CONTAINER, NUM_BAG_SLOTS do
        ScanBag(bagID, gear, quests)
    end

    PrintGroup("Gear", gear)
    PrintGroup("Quest Items", quests)

    local BankFrame = _G.BankFrame
    if BankFrame and BankFrame:IsShown() then
        local bankGear, bankQuests = {}, {}
        for _, bagID in next, GetBankBagIDs() do
            ScanBag(bagID, bankGear, bankQuests)
        end

        PrintGroup("Bank Gear", bankGear)
        PrintGroup("Bank Quest Items", bankQuests)
    end
end

local reset = function()
    E:ResetDatabase()
    ReloadUI()
end

E:AddCommand("", help)
E:AddCommand("help", help, "Show this help.")
E:AddCommand("items", items, "List equipped gear, bag gear and quest items (and the bank's, if open) with their itemID.")
E:AddCommand("reset", reset, "Factory reset this character: data, chat history and settings (shared profiles are kept).")
E:AddCommand("spell", spell, "Look for spell information based on spellID or name.")

SLASH_RELOADUI1 = "/rl"
SlashCmdList["RELOADUI"] = ReloadUI
