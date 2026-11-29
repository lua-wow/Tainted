local _, ns = ...
local E, C = ns.E, ns.C

--------------------------------------------------
-- Settings profiles
--------------------------------------------------
local DEFAULT_PROFILE = "Default"

local function IsColor(value)
    return type(value) == "table" and type(value.GetRGBA) == "function"
end

-- frame references (e.g. UIParent in unitframes.classpower.anchor) are leaves
local function IsFrame(value)
    return type(value) == "table" and type(value[0]) == "userdata"
end

local function IsSavedColor(value)
    return type(value) == "table" and type(value.r) == "number" and type(value.g) == "number" and type(value.b) == "number"
end

-- colours become plain { r, g, b, a }, the same shape as saved overrides; no curve objects are copied
local function Snapshot(source)
    local copy = {}
    for key, value in next, source do
        if IsColor(value) then
            local r, g, b, a = value:GetRGBA()
            copy[key] = { r = r, g = g, b = b, a = a }
        elseif type(value) == "table" and not IsFrame(value) then
            copy[key] = Snapshot(value)
        else
            copy[key] = value
        end
    end
    return copy
end

-- writes saved values into C leaf by leaf; unknown keys and type mismatches are ignored,
-- so overrides left by older Tainted versions are harmless
local function Apply(target, saved)
    for key, value in next, saved do
        local default = target[key]
        if IsColor(default) then
            if IsSavedColor(value) then
                target[key] = E:CreateColor(value.r, value.g, value.b, value.a)
            end
        elseif type(default) == "table" then
            if type(value) == "table" and not IsFrame(default) then
                Apply(default, value)
            end
        elseif default ~= nil and type(value) == type(default) then
            target[key] = value
        end
    end
end

E.defaults = Snapshot(C)

-- runs at file load: an error here stops the rest of Tainted, so every level is type-checked
if type(TaintedSettings) ~= "table" then
    TaintedSettings = {}
end

local settings = TaintedSettings
if type(settings.profiles) ~= "table" then
    settings.profiles = {}
end
if type(settings.keys) ~= "table" then
    settings.keys = {}
end
if type(settings.profiles[DEFAULT_PROFILE]) ~= "table" then
    settings.profiles[DEFAULT_PROFILE] = {}
end

local characterKey = (E.realm == "") and E.name or (E.name .. " - " .. E.realm)

-- unassigned, missing or non-table profile falls back to Default
local profile = settings.keys[characterKey]
if profile == nil or type(settings.profiles[profile]) ~= "table" then
    profile = DEFAULT_PROFILE
end

Apply(C, settings.profiles[profile])

E.C = C
E.profile = profile
E.characterKey = characterKey
