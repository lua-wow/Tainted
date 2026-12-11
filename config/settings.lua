local _, ns = ...
local E, C, A = ns.E, ns.C, ns.A

local blankTex = A.textures.blank

C["general"] = {
    ["uiScale"] = 0.64, -- 0.52,
    -- taint.log level set on install, ignored on Retail (always 0): 0 off, 1 blocked actions and the taint
    -- leading up to them, 2 + global variables, 3 + upvalues, 4 + table fields, 5 + secret value writes, 11 + everything
    ["taintLog"] = 1,
    -- Mainline (Retail, Forever) movement keys set on install: "legacy" Q/E strafe, "modern" Q/E turn.
    -- custom movement bindings are left alone
    ["turnStrafeStyle"] = "legacy",
    ["backdrop"] = {
        ["color"] = E:CreateColor(0.15, 0.15, 0.15),
        ["texture"] = blankTex
    },
    ["border"] = {
        ["size"] = 1,
        ["color"] = E:CreateColor(0, 0, 0)
    },
    ["background"] = {
        ["multiplier"] = 0.30
    },
    ["highlight"] = {
        ["color"] = E:CreateColor(0.84, 0.75, 0.65)
    },
    ["margin"] = 10
}

C["actionbars"] = {
    ["enabled"] = true,
    ["font"] = "Tainted Outlined",
    ["size"] = 34,
    ["spacing"] = 5,
    ["bar6"] = false,
    ["bar7"] = false,
    ["bar8"] = false,
    ["pet"] = {
        ["size"] = 30,
        ["spacing"] = 5
    },
    ["stance"] = {
        ["size"] = 27,
        ["spacing"] = 5,
        ["horizontal"] = false,
    },
    ["extra"] = {
        ["size"] = 40,
        ["spacing"] = 5
    },
}

C["auras"] = {
    ["enabled"] = true,
    ["font"] = "Tainted Outlined",
    ["size"] = 30,
    ["spacing"] = 3,
    ["rows"] = 3,
    ["columns"] = 12,
    ["sort"] = {
        ["method"] = "TIME",        -- "INDEX", "NAME" or "TIME"
        ["direction"] = "+"         -- "+" or "-"
    }
}

C["bags"] = {
    ["enabled"] = true,
    ["font"] = "Tainted Outlined",
    ["sort_bank"] = true,           -- classic: the sort button also sorts the open bank
    ["buttons"] = {
        ["size"] = 32,
        ["spacing"] = 5,
        ["columns"] = 0,            -- 0: computed from the number of slots
    }
}

C["blizzard"] = {
    ["durability"] = true,
    ["ghost"] = true,
    ["mirrortimers"] = true,
    ["swingtimer"] = false,
    ["talkinghead"] = true,
    ["uiwidgets"] = true,
    ["wellrested"] = true
}

C["chat"] = {
    ["margin"] = 5,
	["width"] = 450,
	["height"] = 205,
	["font"] = "Tainted",
	["ScrollByX"] = 3,
	["text"] = {
		["fading"] = {
			["enabled"] = false,
			["timer"] = 60
		}
	},
    ["history"] = {
        ["enabled"] = true,
        ["threshold"] = 0,
    },
    ["link"] = {
        ["color"] = E:CreateColor(0.08, 1.00, 0.36),
        ["brackets"] = true
    }
}

C["datatexts"] = {
    ["enabled"] = true,
    ["debug"] = false, -- shows every element in a panel at the screen center
	["font"] = "Tainted",
	["colors"] = {
        ["class"] = true,
		["text"] = E:CreateColor(1.00, 1.00, 1.00),
		["value"] = E:CreateColor(1.00, 1.00, 1.00)
	},
    ["clock"] = {
        ["format"] = "military",
        ["timezone"] = "local" -- "local" or "server"
    },
	["elements"] = {
        -- left chat
		[1] = "Guild",
		[2] = "Character",
		[3] = "Friends",
        -- right chat
		[4] = "System",
		[5] = "Specialization",
		[6] = "Gold",
        -- minimap
		[7] = "Time",
		[8] = "Coords"
	}
}

C["maps"] = {
    ["enabled"] = true,
    ["font"] = "Tainted",
    ["worldmap"] = {
        ["scale"] = 0.80,
        ["coords"] = true
    },
}

C["miscellaneous"] = {
    ["font"] = "Tainted",
    ["texture"] = blankTex,
    ["threatbar"] = true,
    ["screenshots"] = {
        ["achievements"] = true,            -- enables screenshots of earned achievements.
        ["boss_kills"] = true,              -- enables screenshots of successful boss encounters.
        ["challenge_mode"] = true,          -- enables screenshots of successful challenge modes / mythic keys.
        ["levelup"] = true,                 -- enables screenshots when player level up.
        ["dead"] = false,                   -- enables screenshots when player dies.
        ["messages"] = true,                -- print a chat message for each screenshot event.
        ["tracer"] = false                  -- print "Screenshot Taken/Failed".
    },
    ["mythic"] = {
        ["autokeystone"] = true,
        ["portals"] = true
    }
}

C["tooltips"] = {
    ["enabled"] = true,
    ["font"] =  "Tainted Outlined",
    ["texture"] = blankTex
}

C["unitframes"] = {
    ["enabled"] = true,
    ["font"] = "Tainted Outlined",
    ["texture"] = blankTex,
    ["monochrome"] = true,
    ["color"] = E:CreateColor(0.10, 0.10, 0.10),
    ["rangeAlpha"] = 0.30,
    ["health"] = {
        ["temploss"] = {
            ["texture"] = A.textures.reduction
        },
        ["prediction"] = {
            ["colors"] = {
                ["healing"] = E:CreateColor(0.31, 0.45, 0.63, 0.40),
                ["absorb"] = E:CreateColor(0.82, 0.71, 0.23, 0.35),
                -- ["healAbsorb"] = E:CreateColor(0.82, 0.71, 0.23, 0.35)
            }
        }
    },
    ["power"] = {
        ["height"] = 4,
        ["prediction"] = {
            ["color"] = E:CreateColor(1.00, 1.00, 1.00, 0.35)
        }
    },
    ["auras"] = {
        ["size"] = 27,
        ["spacing"] = 3
    },
    ["portrait"] = {
        ["enabled"] = false,
        ["model"] = "3D",       -- "2D", "CLASS", "3D"
        ["alpha"] = 0.35
    },
    -- class power
    ["classpower"] = {
        ["width"] = 235,
        ["height"] = 16,
        ["spacing"] = 5,
        ["anchor"] = { "CENTER", UIParent, "CENTER", 0, -308 }
    },
    ["totems"] = {
        ["icons"] = false,
        ["size"] = 32,
        ["spacing"] = 5
    },
    -- swing timer (Forever, Era), anchored below the class power
    ["swingtimer"] = {
        ["enabled"] = true
    },
    -- castbar
    ["castbar"] = {
        ["font"] = "Tainted",
        ["colors"] = {
            -- ["text"] = E:CreateColor(0.84, 0.75, 0.65),
            ["text"] = E:CreateColor(1.00, 1.00, 1.00),
            ["latency"] = E:CreateColor(0.69, 0.31, 0.31, 0.75),
            ["casting"] = E:CreateColor(0.29, 0.77, 0.30),
            ["channeling"] = E:CreateColor(0.29, 0.77, 0.30),
            ["empowering"] = E:CreateColor(0.29, 0.77, 0.30),
            ["notInterruptible"] = E:CreateColor(0.85, 0.09, 0.09)
        }
    },
    -- units
    ["player"] = {
        ["enabled"] = true,
        ["width"] = 267,
        ["height"] = 30,
        ["auras"] = false,
        ["castbar"] = {
            ["mode"] = "detached",
            ["height"] = 20,
            ["icon"] = true,
            ["latency"] = true
        },
        ["buffs"] = {
            ["selfBuffs"] = true
        },
        ["tags"] = {
            ["name"] = "[classification][difficulty][level]|r [namecolor][namelong]|r",
            ["power"] = "[powercolor][curpp]|r",
            ["health"] = "[healthcolor][curhp]|r",
        }
    },
    ["target"] = {
        ["enabled"] = true,
        ["width"] = 267,
        ["height"] = 30,
        ["auras"] = true,
        ["castbar"] = {
            ["mode"] = "detached",
            ["height"] = 20,
            ["icon"] = true
        },
        ["tags"] = {
            ["name"] = "[classification][difficulty][level]|r [namecolor][namelong]|r",
            ["health"] = "[healthcolor][curhp]|r"
        }
    },
    ["targettarget"] = {
        ["enabled"] = true,
        ["width"] = 177,
        ["height"] = 30,
        ["auras"] = false,
        ["tags"] = {
            ["name"] = "[namecolor][namemedium]|r",
            ["health"] = "[healthcolor][curhp]|r"
        }
    },
    ["focus"] = {
        ["enabled"] = true,
        ["width"] = 205,
        ["height"] = 25,
        ["auras"] = true,
        ["range"] = true,
        ["castbar"] = {
            ["mode"] = "embedded",
            ["icon"] = true
        },
        ["tags"] = {
            ["name"] = "[classification][difficulty][level]|r [namecolor][namemedium]|r",
            ["health"] = "[healthcolor][perhp]%|r"
        }
    },
    ["focustarget"] = {
        ["enabled"] = true,
        ["width"] = 205,
        ["height"] = 25,
        ["auras"] = false,
        ["tags"] = {
            ["name"] = "[classification][difficulty][level]|r [namecolor][namemedium]|r",
            ["health"] = "[healthcolor][perhp]%|r"
        }
    },
    ["pet"] = {
        ["enabled"] = true,
        ["width"] = 205,
        ["height"] = 25,
        ["auras"] = true,
        ["castbar"] = {
            ["mode"] = "embedded",
            ["icon"] = true
        },
        ["tags"] = {
            ["name"] = "[namecolor][nameshort]|r [difficulty][level]|r",
            ["health"] = "[healthcolor][perhp]%|r"
        }
    },
    ["arena"] = {
        ["enabled"] = true,
        ["width"] = 205,
        ["height"] = 25,
        ["auras"] = true,
        ["castbar"] = {
            ["mode"] = "embedded",
            ["icon"] = true
        },
        ["tags"] = {
            ["name"] = "[classification][difficulty][level]|r [namecolor][namemedium]|r",
            ["health"] = "[healthcolor][curhp]|r"
        }
    },
    ["boss"] = {
        ["enabled"] = true,
        ["width"] = 205,
        ["height"] = 25,
        ["auras"] = true,
        ["castbar"] = {
            ["mode"] = "embedded",
            ["icon"] = true
        },
        ["tags"] = {
            ["name"] = "[classification][difficulty][level]|r [namecolor][namemedium]|r",
            ["health"] = "[healthcolor][perhp]%|r"
        }
    },
    ["nameplate"] = {
        ["enabled"] = true,
        ["width"] = 185,
        ["height"] = 16,
        ["auras"] = true,
        ["castbar"] = {
            ["mode"] = "detached",
            ["icon"] = true,
            ["height"] = 18
        },
        ["tags"] = {
            -- ["name"] = "[classification][difficulty][level]|r [hostility][name]|r",
            ["name"] = "[classification][difficulty][level]|r [name]",
            ["health"] = "[healthcolor][perhp]%|r"
        },
        ["minAlpha"] = 0.30,
        ["selectedAlpha"] = 1.0,
        ["selectedScale"] = 1.2
    },
    -- false: party members are shown by the raid frames
    ["party"] = {
        ["enabled"] = false,
        ["width"] = 180,
        ["height"] = 24,
        ["auras"] = true,
        ["tags"] = {
            ["name"] = "[namecolor][namemedium]|r",
            ["health"] = "[healthcolor][perhp]%|r"
        },
        -- Retail/Forever: Blizzard-drawn boss mechanic auras, right of the frame
        ["privateauras"] = {
            ["num"] = 2,
            ["size"] = 24
        },
        -- room for the aura row above each frame
        ["yOffset"] = 35
    },
    ["raid"] = {
        ["enabled"] = true,
        ["width"] = 90,
        ["height"] = 58,
        ["auras"] = false,
        ["tags"] = {
            ["name"] = "[raidcolor][nameshort]|r"
        },
        -- num, size: Retail/Forever, a centred row of `num` icons. Forever sorts one group by Blizzard's
        -- priority; Retail shows one debuff per priority group (dispellable, boss, crowd control,
        -- important), so num = 1 is dispellable only (the groups can't pick the best across categories)
        ["debuffs"] = {
            ["enabled"] = true,
            ["num"] = 1,
            ["size"] = 32
        },
        -- Retail/Forever: Blizzard-drawn boss mechanic auras, under the debuff row
        ["privateauras"] = {
            ["num"] = 2,
            ["size"] = 16
        },
        ["auratrack"] = {
            ["enabled"] = true
        },
        -- healer role and at most `threshold` group members: raid frames move to the centre
        ["healer"] = {
            ["position"] = true,
            ["threshold"] = 20
        },
        ["solo"] = false,
        ["xOffset"] = 5,
        ["unitsPerColumn"] = 5,
        ["columnSpacing"] = 5
    }
}
