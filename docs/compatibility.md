# Compatibility

Authoritative for clients, TOC loading, oUF variants, secret values and decisions; other docs link here.

## Supported clients

One `Tainted.toc` (`## Interface: 11509, 20506, 38002, 50504, 120107, 16001`):

| Client          | Interface | Game type  | Family     | oUF                |
|:----------------|:----------|:-----------|:-----------|:-------------------|
| Retail/Midnight | `120107`  | `standard` | `mainline` | `libs\oUF`         |
| Classic Forever | `16001`   | `camelot`  | `mainline` | `libs\oUF`         |
| Classic Era     | `11509`   | `vanilla`  | `classic`  | `libs\oUF_Classic` |
| Classic TBC     | `20506`   | `tbc`      | `classic`  | `libs\oUF_Classic` |
| Classic WotLK   | `38002`   | `wrath`    | `classic`  | `libs\oUF_Classic` |
| Classic MoP     | `50504`   | `mists`    | `classic`  | `libs\oUF_Classic` |

- WotLK is Titan 3.80.x (`Wrath` flavor, `WOW_PROJECT_WRATH_CLASSIC`), not retired 3.4.x; don't assume
  3.4.x behavior. Tainted does not support Cata; `libs/oUF_Classic` also loads on Cata (`40402`).

## TOC rules

- No `Tainted_*.toc`: a suffixed TOC overrides `Tainted.toc` on its client.
- Shared files untagged; client-specific lines tagged `[AllowLoadGameType ...]` with a family
  (`mainline`, `classic`) or game types (`vanilla, tbc, wrath`, `mists`). One ordered list.
- Unrecognized condition tokens count as satisfied: a `camelot`-only line also needs
  `[ExcludeLoadGameType standard, classic]`.
- Per-game metadata (`## OptionalDeps`) uses the same suffix.
- `[Game]`/`[Family]` path variables work everywhere but are unused: variants are named files
  (`init_classic.xml`, `init_mists.xml`) split by oUF variant, and inline branches still need flags.

## Current status

Every module loads on all 6 clients except lines tagged in `Tainted.toc`. Non-obvious mechanisms:

- Tooltips: data post-calls where `GameTooltip.ProcessInfo` exists (Retail, Forever), `OnTooltipSet*`
  hooks elsewhere.
- Player auras: `SecureAuraHeaderTemplate` on Classic (`modules/auras/classic`); mainline uses Blizzard's
  `AuraContainer` (`modules/auras/mainline`), which renders secret values itself.
- Datatexts: an element's `Enable` returns `true` only if it can run on the client.
- Blizzard tweaks: feature detection (`MirrorTimerContainer`, `QueueStatusButton`, `C_Housing`,
  experience APIs). Frames are re-anchored from `SetPoint` hooks with `ClearAllPointsBase`/`SetPointBase`,
  never by replacing methods. Wrath/MoP `WatchFrame` is reparented to `UIParent` to leave the right
  managed container.
- Threat bar hides while threat values are secret (Retail, Forever). Merchant uses
  `C_MerchantFrame.SellAllJunkItems` where it exists, the bag loop elsewhere.
- Dispels are `classic`-only: addons can't read the combat log on Retail/Forever. Interrupts use the
  combat log on `classic`, and on `mainline` pair the player's interrupt cast with an enemy cast
  stopping in the same frame (`mainline.lua`, see `docs/interrupts.md`). Auto
  keystone, dungeon portals and `core\keystone.lua` are `standard`-only. Skyriding race is the
  standalone `Skyriding` addon.
- Install sets `taintLog` to 0 on Retail; elsewhere every login sets it to the `C.general.taintLog` level
  (the client resets it to 0 now and then). On Retail (12.0.5)
  turning it on mid-session breaks frame-method `hooksecurefunc` hooks until `/reload` (client bug,
  reproduces with no addons; #13). For a Retail taint log: `/console taintLog 1`, then `/reload`.

## Decisions

Agreed during the rebuild; don't re-litigate without a new reason.

- **General:** feature detection first; a client flag only where nothing can be tested. Submodules
  (`dispels`, `interrupts`, `screenshots`) are fixed upstream, then the pointer is bumped.
- **Minimap:** 198 on mainline (Blizzard default), 180 on classic. Maps and Minimap are two registry
  modules. Datatexts run on every client so the strip is never empty.
- **Chat:** one shared implementation. Right chat = first undocked, non-temporary frame
  (`ChatFrame2..max`), no saved ID. Window 3 (Voice) is Blizzard's. Chat owns the first-run reset.
- **Action bars:** `countdownForCooldowns` stays in the Core install. Bars 6–8 always exist, off via
  `C.actionbars.bar6/7/8`. Backgrounds follow their Blizzard bar. Main-bar paging is Blizzard's.
- **Auras:** secret timers show raw seconds (`TruncateWhenZero`), plain ones `E.FormatTime`.
- **Tooltips:** spell/aura IDs always, NPC ID Shift-only, Era vendor-price line, weapon skill
  on weapons (Forever by skill ID, Era by name), Blizzard comparison anchoring. Nothing more (pet-battle, talent, recipe, azerite, conduit, totem ID hooks dropped).
- **Blizzard tweaks:** experience keeps every bar that can have data (Azerite, Artifact, Anima, house
  favor on Retail). Objective tracker: Tainted anchor on mainline, Edit Mode fallback. Durability below
  the minimap strip (`C.blizzard.durability`). Ghost uses the taxi button's anchor (Retail, Forever,
  MoP); talking head Retail/Forever; swing timer Forever only, a skin of Blizzard's, sized and stacked
  below the class power; visibility stays with Edit Mode (writing it taints). Raid utility dropped (Blizzard `/wm`, `/readycheck`, keybinds);
  unit frames hide the raid manager.
- **Bags:** one implementation; clients differ only in data (bag IDs, sort, Classic bank). Every client
  shows Blizzard's bag-slot buttons as a strip (mainline adds the reagent slot); Blizzard's bags bar
  is hidden. Blizzard slot templates, nothing secure. Classic shows Blizzard's own container-frame item
  buttons (their frames become invisible holders): addon-created slots run the template's inline
  `OnClick` tainted and can't use items in combat. The Classic bank container keeps Tainted buttons.
  Toggles hooked, never replaced. `BAG_UPDATE` marks
  a bag dirty, `BAG_UPDATE_DELAYED` refreshes only dirty bags; a hidden window catches up on show.
  Non-goals: mainline/warband/reagent bank, item level, junk/new markers, categories, currencies, movers.
- **Classic sort:** hearthstone, class, subclass (desc), equip slot, quality (desc), name, ID, full
  stacks first; junk fills from the end; special bags take fitting items first. Never starts in combat;
  `PLAYER_REGEN_DISABLED`/`BANKFRAME_CLOSED` stop it. Keyring never sorted. `C.bags.sort_bank` sorts
  the open bank separately.
- **Unit frames:** plugins (Atonement, AuraTrack, RaidDebuffs) may be edited;
  oUF_Tempest is out of scope. The Atonement bar is created on no client (spell-ID aura lookups are
  secret on Retail/Forever). Healer position: `C.unitframes.raid.healer`, role override `E.db.role`.
  Unit-frame code is shared, Retail oUF is the reference; a remaining difference is a capability
  check, not a client flag. AlternativePower on every client. Adapter ports skipped: castbar duration
  objects, colour curves, range without polling, Auras shim.
- **Raid auras:** Retail/Forever use oUF `Auras` groups with Blizzard filters. Buffs:
  `BIG_DEFENSIVE`, `EXTERNAL_DEFENSIVE` (Forever ignores these and `PLAYER`: one `HELPFUL` group with
  `maxDuration` 60 instead). Debuffs: `RAID_PLAYER_DISPELLABLE`,
  boss, `CROWD_CONTROL`, `IMPORTANT` (Forever ignores `RAID_PLAYER_DISPELLABLE` and `CROWD_CONTROL`:
  one `HARMFUL` group sorted by `UnitFrameDebuff`, `maxDuration` 600, instead). Classic keeps
  AuraTrack and RaidDebuffs.
- **Miscellaneous:** dispels on all Classic clients with per-client data; dungeon portals accept
  per-season data upkeep.
- **SavedVariables:** `TaintedDatabase` is `realm → character → data`, and readers skip non-table
  entries. `Tainted.db` is the current character's runtime state. It exists from Tainted's
  `ADDON_LOADED`, so it is available at file scope in any addon with `## Dependencies: Tainted`.
  Reserved keys: `installed`, `experience`, `money`, `keystone`, `vault`, `role`, `chat`, and any
  future Tainted key. Tainted's own keys are lowercase words, and it never adds a key that is an
  addon folder name. Edit addons keep per-character state in `Tainted.db[<addonName>]` and write
  nowhere else in `TaintedDatabase`. Tainted has no account-wide state for edit addons: declare your
  own `## SavedVariables`. `/tainted reset` wipes this character's table in place (edit-addon
  subtables included) and `TaintedChatHistory`, then reloads. It doesn't touch an edit addon's own
  SavedVariables. Edit addons must not write to `Tainted.db` on `PLAYER_LOGOUT`, because that write
  would land after the reset's wipe and survive it.
  `TaintedSettings` = `{ profiles = { [name] = overrides }, keys = { [characterKey] = name } }`.
  A profile has `C`'s shape and only the values that differ from `config/settings.lua`. Colours are
  stored as `{ r, g, b, a }` (0–1). Character key: `"Name - Realm"`, or `"Name"` on Forever.
  Each character's own profile is named after its character key; sharing a profile means assigning
  its name in `keys`. Unassigned, missing or non-table profile → the character's own profile
  (`profiles[characterKey]`), or no overrides if that doesn't exist. Overrides are applied leaf by leaf at load, and
  unknown keys or type mismatches are ignored. Only keys present in `C` can be overridden; in lists,
  existing indices can be replaced but not added or removed; frame references (e.g. `anchor[2]`)
  can't be overridden. Precedence: profile > `config/settings.lua`. An edit addon's change to `E.C`
  wins over both only for settings Tainted reads at `PLAYER_LOGIN` or later. Module gates
  (`if not C.<feature> then return end`) stay at file scope, so they are fixed before edit addons load;
  so are `general.taintLog` and `miscellaneous.screenshots`. Other values are read at login or later:
  don't copy a setting into a file-scope local or proto field.
  Tainted exposes `E.C`, `E.defaults` (colours as plain `{ r, g, b, a }`), `E.profile`,
  `E.characterKey`. Tainted_Options writes `TaintedSettings`, followed by `ReloadUI()`, and builds
  overrides from the saved profile plus pending edits, never from `E.C`. `/tainted reset` is a factory
  reset of this character: it also clears its entry in `keys` and its own profile, so it is back to
  `config/settings.lua`. Shared profiles are kept.
- **Edit-addon tags:** edit addons register custom tags with `E:AddTag(name, method, events)`, before
  `PLAYER_LOGIN`; Tainted registers its own tags the same way. `E.oUF` is Tainted's embedded oUF,
  exposed but internal. No `X-oUF`, no oUF global.

## oUF variants

- `libs/oUF` (Retail, read-only): `colors.debuff` is `colors.dispel`. `AddGroup` groups aren't
  exclusive (later groups need `!` negations); spell-ID filters are ignored for debuffs on friendly units.
- `libs/oUF_Classic` (branch `classic`): Era, TBC, WotLK, Cata, MoP. Retail `master` plus small Classic
  commits; shims live in `compat.lua`, game content is gated by master's `GameVersion`. Public flags
  for plugins keep the legacy names: `oUF.isRetail`, `isClassic` (Era only), `isTBC`, `isWrath`,
  `isCata`, `isMoP`. ClassPower `PostUpdate` uses the Retail signature. Mirrors Retail: frames set
  `__unit`/`__realUnit` and `__unitIndex` (number), never `frame.unit`; Target, Phase, Summon and
  PvPClassification indicators are the Retail elements (no `oUF_TargetIndicator` plugin). `Auras` is
  the button-based Buffs/Debuffs element (no container, no `AddGroup`); dispel colour keys come from
  `AuraUtil` (`None` for undispellable). QuestIndicator loads but never enables (`UnitIsQuestBoss`
  absent); selection colour comes from `UnitSelectionColor`. So nameplate health colour
  (`units/nameplate.lua`) is the one remaining oUF-variant branch.
  - Upstream sync: `git merge origin/master` on `classic`. Keep the Classic `else` branches marked
    `-- TODO: remove in 12.1.5` (`pvpindicator.lua`, `grouproleindicator.lua`, `raidroleindicator.lua`)
    when upstream deletes them: Classic has no `UnitFrameUtil`.
  - `classic-legacy` (the legacy port) and `refactor/classic-bkp` hold commits that old Tainted
    gitlinks pin; never delete them.

## Runtime client checks

Flags in `core/init.lua`, named after [TOC](https://warcraft.wiki.gg/wiki/TOC_format) game types/families:

- Game type (exact `WOW_PROJECT_ID`; Forever is `WOW_PROJECT_CAMELOT`, not mainline): `E.isStandard`,
  `E.isCamelot`, `E.isVanilla`, `E.isTBC`, `E.isWrath`, `E.isCata`, `E.isMists`, `E.isPlunderstorm`.
- Family: `E.isMainline`, `E.isClassic`.
- Family flags for API/UI differences; game flags only for game content (spells, talents, one client's
  frames). Remaining game-flag uses are content: Era vehicles, haste and pet happiness, MoP stances and
  keyring, Retail nameplate distance and currencies, install CVar defaults.
- The oUF variant has no flag: code depending on it goes in files tagged like the oUF line, or checks
  the matching game flags, or checks for a method defined only in such a file (`raid.lua`:
  `CreateRaidAuras`) or for the API itself (`indicators.lua`: `UnitIsQuestBoss`).
- `ChatFrame_*`, `SendChatMessage`, `GetItemInfo`, `IsSpellKnown`, `GetSpecialization`,
  `GetWeaponEnchantInfo` exist only via `loadDeprecationFallbacks`; use the `C_*` API.

## Secret values (Midnight / Retail)

- Secret values allow no arithmetic, comparison, string operations or table keys.
- Check the target client's generated API docs (`Blizzard_APIDocumentationGenerated`, see
  [references.md](references.md)) before using a result in logic; APIs and secret flags differ per client.
- Tags and aura features are most likely affected. Audit before fixing.
- Predicates: `C_Secrets.ShouldAurasBeSecret` (tainted `GetAuraDuration`/`GetAuraDataByIndex` error
  while true), `ShouldUnitStatsBeSecret`, `ShouldUnitThreatValuesBeSecret`.
- `AbbreviateNumbers` accepts secret numbers on Retail/Forever and returns a secret string.
- Nothing may anchor to an `AuraContainer` ("dependent object would inherit forbidden aspects").
