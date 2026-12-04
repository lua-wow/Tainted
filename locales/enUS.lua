local _, ns = ...
local E, L = ns.E, ns.L

-- Blizard
local INVSLOT_HEAD = _G.INVSLOT_HEAD or 1
local INVSLOT_NECK = _G.INVSLOT_NECK or 2
local INVSLOT_SHOULDER = _G.INVSLOT_SHOULDER or 3
local INVSLOT_BODY = _G.INVSLOT_BODY or 4
local INVSLOT_CHEST = _G.INVSLOT_CHEST or 5
local INVSLOT_WAIST = _G.INVSLOT_WAIST or 6
local INVSLOT_LEGS = _G.INVSLOT_LEGS or 7
local INVSLOT_FEET = _G.INVSLOT_FEET or 8
local INVSLOT_WRIST = _G.INVSLOT_WRIST or 9
local INVSLOT_HAND = _G.INVSLOT_HAND or 10
local INVSLOT_FINGER1 = _G.INVSLOT_FINGER1 or 11
local INVSLOT_FINGER2 = _G.INVSLOT_FINGER2 or 12
local INVSLOT_TRINKET1 = _G.INVSLOT_TRINKET1 or 13
local INVSLOT_TRINKET2 = _G.INVSLOT_TRINKET2 or 14
local INVSLOT_BACK = _G.INVSLOT_BACK or 15
local INVSLOT_MAINHAND = _G.INVSLOT_MAINHAND or 16
local INVSLOT_OFFHAND = _G.INVSLOT_OFFHAND or 17
local INVSLOT_RANGED = _G.INVSLOT_RANGED or 18
local INVSLOT_TABARD = _G.INVSLOT_TABARD or 19

-- general
L.gold = "|cffffd700g|r"
L.silver = "|cffc7c7cfs|r"
L.copper = "|cffeda55fc|r"

L.OFFLINE = _G.PLAYER_OFFLINE or "Offline"
L.GHOST = "Ghost"

-- merchant
L.merchant = {
    ["notEnoughMoney"] = "You don't have enough money to repair.",
    ["repairCost"] = "Your gear has been repaired for %s.",
    ["junkSold"] = "Your junk items have been sold.",
    ["junkSoldFor"] = "Your junk items have been sold for %s."
}

-- tooltips
L.PET_HAPINESS = "Pet is %s"
L.PET_DAMAGE = "Pet is doing %s damage"
L.PET_LOYALTY = "Pet is %s loyalty"
L.PET_HAPPINESS_STATES = { "Unhappy", "Content", "Happy" }
L.PET_LOYALTY_GAINING = "gaining"
L.PET_LOYALTY_LOSING = "losing"
L.IN_BAG = "In Bag"
L.WEAPON_SKILL_SWORDS = "Swords"
L.WEAPON_SKILL_AXES = "Axes"
L.WEAPON_SKILL_MACES = "Maces"

-- experience
L.PET_EXPERIENCE = "Pet Experience"
L.EXP_REMAINING = "Remaining"
L.EXP_PER_HOUR = "XP/hour"
L.EXP_TIME_TO_LEVEL = "Time to level"

-- datatexts
L.ADDON_CPU = "AddOn CPU"
L.ADDON_MEMORY = "AddOn Memory"
L.BANDWIDTH = "Bandwidth"
L.BAGS = _G.HUD_EDIT_MODE_BAGS_LABEL or "Bags"

L.CHARACTER = _G.CHARACTER or "Character"
L.COLLECT_GARBAGE = "(Ctrl or Alt Click) Collect Garbage"
L.COORDINATES = "Coordinates"
L.CURSOR = "Cursor"
L.DEFICIT = "Deficit"
L.DOWNLOAD = "Download"
L.EARNED = "Earned"
L.FRAMERATE = "Framerate"
L.GUILD = _G.GUILD or "Guild"
L.HEALING_BONUS = "Healing Bonus"
L.HIT_CHANCE = "Hit Chance"
L.HOME = _G.HOME or "Home"
L.INSTANCE = _G.INSTANCE or "Instance"
L.INSTANCES = "Saved Instances"
L.KEY_STONES = "Key Stones"
L.LATENCY = "Latency"
L.LOCAL_TIME = "Local"                                                                                                                                                                                                                                                                                                                                                                                                                      
L.LOOT_SPEC = "Loot Spec"
L.MANA_REGEN = _G.MANA_REGEN or "Mana Regen"
L.MANA_PER_SEC = "%0.2f mana per sec"
L.MAP = _G.WORLD_MAP or "Map"
L.MEMBERS = "Members"
L.MICRO_MENU = "Micro Menu"
L.NO_GUILD = "No Guild"
L.PROFIT = "Profit"
L.PROTOCOL = "Protocol"
L.REAGENTS = "Reagents"
L.SERVER_TIME = "Server"
L.SESSION = "Session"
L.SLOTS = {
    [INVSLOT_HEAD] = "Head",
    [INVSLOT_NECK] = "Neck",
    [INVSLOT_SHOULDER] = "Shoulder",
    [INVSLOT_BODY] = "Shirt",
    [INVSLOT_CHEST] = "Chest",
    [INVSLOT_WAIST] = "Waist",
    [INVSLOT_LEGS] = "Legs",
    [INVSLOT_FEET] = "Feet",
    [INVSLOT_WRIST] = "Wrist",
    [INVSLOT_HAND] = "Hands",
    [INVSLOT_FINGER1] = "Finger 1",
    [INVSLOT_FINGER2] = "Finger 2",
    [INVSLOT_TRINKET1] = "Trinket 1",
    [INVSLOT_TRINKET2] = "Trinket 2",
    [INVSLOT_BACK] = "Back",
    [INVSLOT_MAINHAND] = "Main Hand",
    [INVSLOT_OFFHAND] = "Off Hand",
    [INVSLOT_RANGED] = "Ranged",
    [INVSLOT_TABARD] = "Tabard"
}
L.SPEC = "Spec"
L.SPENT = "Spent"
L.SUBZONE = "Subzone"
L.TOTAL = _G.TOTAL or "Total"
L.UNKNOWN = _G.UNKNOWN or "Unknown"
L.WARBAND = "Warband"
L.WORLD = _G.WORLD or "World"
L.WORLD_BOSSES = "World Bosses"
L.ZONE = _G.ZONE or "Zone"

L.TOGGLE_BAGS_TEXT = "Click to Toggle Bags"
L.TOGGLE_BAGS_BAR_TEXT = "Shift + Click to Toggle Bags Bar"
L.TOGGLE_CHARACTER_TEXT = "Click to Toggle Character Info"
L.TOGGLE_TALENTS_TEXT = "Click to Toggle Talents"
L.TOGGLE_WORLD_MAP_TEXT = "Click to Toggle World Map"
L.CHANGE_LOOT_SPEC_TEXT = "Right Click to Change Loot Spec"
L.SWITCH_SPEC_TEXT = "Right Click to Switch Spec"
L.PRINT_IDS_TEXT = "Shift + Click to Print IDs"
L.HOLD_SHIFT_TO_SHOW_ALL_CHARACTERS = "Hold Shift to show all characters"
