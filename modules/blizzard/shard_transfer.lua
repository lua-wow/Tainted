local _, ns = ...
local E, C = ns.E, ns.C
local MODULE = E:GetModule("Blizzard")

--------------------------------------------------
-- Shard Transfer Imminent
--------------------------------------------------
local ShardTransfer = {}

function ShardTransfer:Init()
    local frame = _G.ShardTransferImminentFrame
    local owner = _G.TaintedExperienceBar or _G.TaintedChatLeft
    if (not frame or not owner) then return end

    -- Blizzard anchors it to ChatAlertFrame, over the raid frames; its minimize button sits on its left
    frame:ClearAllPoints()
    frame:SetPoint("BOTTOMLEFT", owner, "TOPLEFT", 29, C.chat.margin) -- 24 px button + 5 px gap
end

MODULE.ShardTransfer = ShardTransfer
