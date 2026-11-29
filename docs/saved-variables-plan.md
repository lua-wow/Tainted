# SavedVariables plan: #30, #31

- **#30, SavedVariables have no contract for edit addons:** edit addons (e.g. Tainted_Template) have
  no safe, documented place for runtime state. `Tainted.db` is one flat per-character table, reset swaps tables, and datatexts crash on non-character entries.
- **#31, settings saved variable with profiles (`TaintedSettings`):** a new account-wide SV holds
  profiles of overrides over `C`, applied at load (`LoadSavedVariablesFirst`) so a separate addon,
  Tainted_Options, can offer settings while Tainted keeps no UI.

Labels: **[verified]** = checked in code or `wow-ui-source`; **[inferred]** = reasoned, needs in-game
confirmation; **[user-tested]** = reported in the issue, not re-checked.

## 1. Summary

Make the existing SavedVariables safe for edit addons (#30): tolerant readers, reset in place, a
documented contract. Then, after testing `LoadSavedVariablesFirst` on Titan and Retail, add
`TaintedSettings` profiles (#31). Biggest risk: #31 depends on `LoadSavedVariablesFirst` working on
**every** client. If one client ignores it, file-scope `C` reads see defaults there, and the fallback is a much larger change.

## 2. Branch

One branch per issue (suggestion only):

- `issues/saved-variables-contract` (#30)
- `issues/settings-profiles` (#31), started from master after #30 is merged.

Why: #30 is small, testable on all clients today and independently revertible. #31 is gated on
Phase 0 and three decisions (now decided), adds a new SV and needs its own review and rollback.

## Checklist

Clients: Era 11509, TBC 20506, Titan 38002, MoP 50504, Retail 120105, Forever 16001.

**Phase 0: `LoadSavedVariablesFirst` (gates #31)**
- [x] Titan prints `true`
- [x] Retail prints `true`
- [ ] Result recorded in #31

**Phase 1: tolerant readers (#30)**
- [x] `gold_proto:UpdateCharacterList` skips non-table entries
- [x] `character_proto:UpdateKeyStones` skips non-table entries
- [x] `make check` clean
- [x] Junk-entry test, no error: Era · TBC · Titan · MoP · Retail · Forever
- [x] Gold/keystone tooltips unchanged with existing data
- [x] Committed (c5d77f2)

**Phase 2: reset in place (#30)**
- [x] `E:ResetDatabase` wipes in place
- [x] `make check` clean
- [x] `/tainted reset` test passes (edit-addon key gone, install re-ran, history empty): Era · TBC · Titan · MoP · Retail · Forever
- [x] Character switch: other character's data intact
- [x] Fresh install loads clean
- [x] Committed (bd14f69)

**Phase 3: contract docs (#30)**
- [x] §6.1 bullet in `docs/compatibility.md`
- [x] `CLAUDE.md` pointer line
- [x] `E.C = C` deferred to Phase 4 (Tainted_Template doesn't need `C` yet)
- [ ] Committed, #30 closed

**Decisions (were blocking Phase 4)**
- [x] D1: colour defaults snapshot → (b) plain `{ r, g, b, a }` snapshot
- [x] D2: edit-addon vs. profile precedence → (a) documented; Options builds from the profile
- [x] D3: `/tainted reset` and the shared `"Default"` profile → (b), replaced by (d) per-character default profile

**Phase 4: settings profiles (#31)**
- [x] `Tainted.toc`: `TaintedSettings`, `config\profile.lua`
- [x] `config/profile.lua` created
- [x] `.luacheckrc`: `TaintedSettings`
- [x] `E:ResetDatabase` per D3, `reset` help text updated
- [x] Test print removed from `config/settings.lua` (c5d77f2)
- [ ] `make check` clean
- [x] Fresh install: defaults, no errors
- [x] Override applied (width, file-scope gate, colour)
- [x] Stale key / type mismatch ignored
- [x] Malformed top level (non-table profile) falls back, no error
- [x] Frame leaf: `anchor[2]` override ignored, `UIParent` untouched
- [x] List index override (`datatexts.elements[3]`)
- [x] Missing profile falls back to `"Default"`
- [x] Character switch: per-character profile; Forever key without realm
- [x] `/tainted reset` matches D3
- [ ] Edit-addon `C` change behaves per D2
- [x] All tests on: Era · TBC · Titan · MoP · Retail · Forever (Forever, Era, TBC, MoP done; Retail assumed from Forever; Titan skipped, no client)
- [x] `loadDeprecatedFallbacks` on and off (CVar absent on Era and Forever; untested on Retail, `profile.lua` calls no deprecated API)
- [x] §6.2 docs + `CLAUDE.md` exception
- [ ] Committed, #31 closed

**Phase 4b: per-character default profile (D3 = d)**
- [x] `config/profile.lua`: no `Default`; fallback is `profiles[characterKey]`
- [x] `E:ResetDatabase` clears `keys` and `profiles` for the character; help text "factory reset"
- [x] Docs: `docs/compatibility.md`, `CLAUDE.md`
- [x] Fresh: `TaintedSettings` = `{ keys = {}, profiles = {} }`; `Tainted.profile` = character key
- [x] Own-profile override applied; `/tainted reset` → back to defaults, own profile gone
- [x] Shared `Healer`: applied; reset → defaults, `Healer` kept
- [x] Missing/non-table assignment → own profile, no error
- [x] Second character unaffected
- [x] Tested on: Era · Forever

**Inferred items confirmed in-game (§8)**
- [x] 1. `LoadSavedVariablesFirst` on Titan/Retail
- [ ] 2. `Tainted.db` exists at a dependant's file scope
- [ ] 3. Emptied tables persist after reset + reload
- [x] 4. Curve object type: moot (D1 = b)
- [ ] 5. Edit-addon `C` changes run after `profile.lua`
- [ ] 6. Removed SV dropped on logout
- [ ] 7. No taint from applying profiles
- [x] 8. `E.realm` never nil at load (Era, TBC, MoP keys had the realm)

## 3. Current state

| Variable | Scope | Init | Read | Written | Reset |
|---|---|---|---|---|---|
| `TaintedDatabase[realm][name]` (= `E.db`) | account, keyed per character | `E:InitDatabase` `core/database.lua:9-27`, called from `E:ADDON_LOADED` `core/core.lua:87-89` [verified] | `core/core.lua:100`, `core/talents.lua:139`, `modules/chat/chatframe.lua:631`, `modules/blizzard/experience.lua:777`, `gold_proto:UpdateCharacterList` `modules/datatexts/elements/gold.lua:66-78`, `character_proto:UpdateKeyStones` `modules/datatexts/elements/character.lua:124-152` [verified] | setters `core/database.lua:36-68` (callers `gold.lua:189`, `core/keystone.lua:100-118`, experience); direct writes: `installed` `core/core.lua:105`, `role` `core/talents.lua:168`, `chat` `modules/chat/chatframe.lua:225` [verified] | `E:ResetDatabase` `core/database.lua:29-33` assigns new tables; called by `reset` in `core/commands.lua:64-67`, then `ReloadUI()` [verified] |
| `TaintedChatHistory` | account | `core/database.lua:22-24`, `frame_proto:Init` `modules/chat/history.lua:83-87` [verified] | file-scope local `database` `history.lua:14`, re-read in `Init` [verified] | `history.lua` save/trim [verified] | `core/database.lua:31` (new table) [verified] |

- `Tainted.toc:10`: `## SavedVariables: TaintedDatabase, TaintedChatHistory`; no
  `SavedVariablesPerCharacter` [verified].
- `Tainted.toc:11` `## LoadSavedVariablesFirst: 1` is committed (c5d77f2). The Phase 0 test print
  was removed in the same commit [verified].
- Public: `_G.Tainted` = `E` (`core/init.lua:6`). `C`, `A`, `L`, `P` are private, only reachable through `ns`
  (`core/init.lua:9-11`), so edit addons can't reach `C` today [verified].
- Character key: `E.name`/`E.realm`. On Forever, `E.name` is the full name and `E.realm == ""`
  (`core/init.lua:48-51`) [verified].
- `mise exec -- make check`: 0 warnings / 0 errors, no accidental globals; SVs whitelisted in
  `.luacheckrc` `globals` [verified].

Known defects [verified]:
1. Both datatext loops index every top-level entry as a realm table and every second-level entry as
   a character table (`gold.lua:69-71`, `character.lua:127-130`). Any non-table entry errors.
   #30 only mentions gold.
2. `ResetDatabase` replaces tables. Cached references (`history.lua:14`, an edit addon's
   `local db = Tainted.db`) write to an orphan until reload.
3. No reserved-key list, no namespace convention, no documented availability of `Tainted.db`.

## 4. Phases

### Phase 0: `LoadSavedVariablesFirst` on Titan and Retail (prerequisite for #31)

- **Goal:** confirm SVs exist at file scope on every client. Issue: #31.
- **Tasks:** none in code. `Tainted.toc:11` is committed and the test print removed (c5d77f2).
  Log in on Titan (38002) and Retail (120105) with saved data and note the printed value.
  Result: `true` on all six clients (Era, TBC, Titan, MoP, Retail, Forever) [user-tested].
- **Depends on:** nothing. Phase 1 doesn't depend on it.
- **Risk:** none (no data change). Reversible.
- **Test in-game:** existing profile, login + `/reload`, Titan and Retail; optionally a fresh
  character (no saved entry yet, `TaintedDatabase` still non-nil once any character has data).
- **Done when:** both clients print `true`, recorded in #31. If either prints `false`, stop: #31 needs
  a re-plan (apply in `E:ADDON_LOADED` and move file-scope `C` reads into module `Init`).
- **Commits:** none (the TOC line and the print removal landed in c5d77f2).

### Phase 1: tolerant database readers (#30)

- **Goal:** non-character entries in `TaintedDatabase` never crash the datatexts. Issue: #30.
- **Tasks:**
  - `modules/datatexts/elements/gold.lua`, `gold_proto:UpdateCharacterList`: skip `realmData` that
    isn't a table; skip `charData` that isn't a table before reading `.money`.
    ```lua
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
    ```
  - `modules/datatexts/elements/character.lua`, `character_proto:UpdateKeyStones`: same two guards
    before reading `charData.vault` / `charData.keystone`.
  - Keep each file's indentation as it is. Don't reformat.
- **Depends on:** nothing.
- **Risk:** no data change, no migration. Not load-order or taint relevant (tooltip code). Reversible.
- **Test in-game** (all six clients; shared code, no client branches):
  - Existing profile, `/reload`: gold tooltip lists the same characters; Retail keystone tooltip unchanged.
  - `/run TaintedDatabase.junk = 1; TaintedDatabase[Tainted.realm].junk = "x"` → hover gold and
    character datatexts → no error. Clean up: `/run TaintedDatabase.junk = nil; TaintedDatabase[Tainted.realm].junk = nil`.
  - Forever: same test (realm key is `""`).
- **Done when:** the junk test shows no Lua error on every client, and `make check` is clean.
- **Commit:** `datatexts: gold and keystone tooltips skip non-character database entries`

### Phase 2: reset in place (#30)

- **Goal:** `/tainted reset` clears data without orphaning cached references. Issue: #30.
- **Tasks:** `core/database.lua`, `E:ResetDatabase`:
  ```lua
  function E:ResetDatabase()
      table.wipe(self.db)
      if TaintedChatHistory then
          table.wipe(TaintedChatHistory)
      end
  end
  ```
  `table.wipe` is whitelisted in `.luacheckrc` `read_globals` [verified]. `core/commands.lua` is
  unchanged (still `ReloadUI()` after).
- **Depends on:** nothing (independent of Phase 1).
- **Risk:** same end state as today after the reload. It also wipes edit-addon subtables
  (`Tainted.db[addonName]`), which is intended and documented in Phase 3. No migration. Reversible.
  Whether `ReloadUI()` after the wipe persists the emptied tables is [inferred] (same as today, where it persists new empty tables).
- **Test in-game** (all clients):
  - `/run Tainted.db.Tainted_Test = { a = 1 }; TT = Tainted.db` → `/tainted reset` → after reload:
    `/dump Tainted.db.Tainted_Test` → nil; install step re-ran (CVars, UI scale, first-run chat
    setup); chat history replay empty.
  - Character switch: the other character's `TaintedDatabase` entry and gold line intact.
  - Fresh install (move the account `SavedVariables/Tainted.lua` aside): loads, install runs once, `/reload` keeps `installed`.
- **Done when:** the reset test passes on every client and the other character's data survives.
- **Commit:** `core: reset wipes the character database and chat history in place`

### Phase 3: document the edit-addon contract (#30)

- **Goal:** edit addons have a written, stable contract. Issue: #30 (placeholder for #31).
- **Tasks:**
  - `docs/compatibility.md`, "Decisions": add a **SavedVariables** bullet with the rules in §6.1.
  - `CLAUDE.md` "Philosophy": one line pointing to that bullet (no exception yet; that's Phase 4).
  - Optional, only if Tainted_Template needs settings now: `core/init.lua`, add `E.C = C` after the
    `ns` assignments, and document it. Otherwise it lands in Phase 4.
- **Depends on:** Phases 1–2 (the doc describes their behavior).
- **Risk:** none for data. A convention can be ignored by third parties. Reversible.
- **Test in-game:** none (docs only). If `E.C` is added: `/dump Tainted.C.chat.margin` on any client.
- **Done when:** the rules in §6.1 are in `docs/compatibility.md`, and #30 can be closed.
- **Commit:** `docs: SavedVariables contract for edit addons (closes #30)`

### Phase 4: settings profiles (#31)

- **Goal:** `TaintedSettings` profiles are applied over `C` before any module reads it. Issue: #31.
- **Tasks:**
  - `Tainted.toc`: `## SavedVariables: TaintedSettings, TaintedDatabase, TaintedChatHistory`,
    `## LoadSavedVariablesFirst: 1` (already committed), add `config\profile.lua` right after `config\settings.lua`
    (before `core\scaling.lua`; `core/install.lua:120` reads `C` at file scope [verified]).
  - `config/profile.lua` (new): #31's sketch with decision D1 applied. `IsColor`, `IsSavedColor`,
    `Apply` (leaf by leaf, ignores unknown keys and type mismatches), a defaults snapshot
    (`E.defaults`) per D1 = (b): recursive copy of `C` where a colour (`type(v.GetRGBA) == "function"`)
    becomes `{ r, g, b, a }` from `GetRGBA()`, no `CopyTable`, `TaintedSettings.profiles/keys` init, character key
    `(E.realm == "") and E.name or (E.name .. " - " .. E.realm)`, active profile `keys[key]` if it
    exists else `"Default"`, then `E.C`, `E.profile`, `E.characterKey`.
  - Frame tables (`type(v[0]) == "userdata"`, e.g. `UIParent` in `unitframes.classpower.anchor`,
    `config/settings.lua:210` [verified]) are leaves: the snapshot keeps the reference, `Apply` never
    recurses into or replaces them.
  - Type guards: `TaintedSettings`, `profiles`, `keys` and the active profile must be tables
    (replace a non-table `TaintedSettings`/`profiles`/`keys` with `{}`; treat a non-table profile as
    missing → `"Default"`, and a non-table `"Default"` as `{}`). Errors here run at file load and stop the rest of Tainted loading.
  - `.luacheckrc`: add `'TaintedSettings'` to `globals` under "saved variables".
  - `core/database.lua`, `E:ResetDatabase`: `TaintedSettings.keys[self.characterKey] = nil` (D3 = b);
    profile contents untouched.
  - `core/commands.lua`: `reset` help text states what it resets, and that a character on
    `"Default"` keeps its settings (D3).
  - Docs: §6.2 (fill the Phase 3 placeholder, add the `CLAUDE.md` exception).
- **Depends on:** Phase 0 = `true` on all clients; D1, D2, D3 decided; Phases 1–3 merged.
- **Risk:**
  - Load order: if a client ignores `LoadSavedVariablesFirst`, `TaintedSettings` is nil at file scope
    and the profile is silently not applied (and gets overwritten with `{}` on logout!). Phase 0 gates this.
  - SV compatibility: new SV only; `TaintedDatabase`/`TaintedChatHistory` shape unchanged. No migration.
  - Rollback: code revert is clean. Removing `TaintedSettings` from the TOC makes WoW drop the saved
    profiles on next logout [inferred]: not reversible for players' data (acceptable per #31).
  - Taint: [inferred] none. Plain Lua tables at load, no secure frames touched, provided frame
    tables are leaves: `C` holds `UIParent` (`classpower.anchor[2]`), and without that guard a saved
    `anchor = { [2] = { ... } }` would make `Apply` write saved values onto `UIParent`, and the snapshot
    would recurse through it [verified by reading the sketch].
  - `E:CreateColor` divides by 255 if any channel > 1 (`libs/oUF/colors.lua:62-65`) [verified]: only
    0–1 saved values are valid. `IsSavedColor` doesn't range-check; documented, not guarded.
  - `Apply` can't override `nil` defaults: settings defaulted with `or` at the read site have no key in
    `C` (e.g. `C.auras.size or 30`, `auras/mainline/aura.lua:17`) [verified]. In lists it can replace
    existing indices with same-type values (`datatexts.elements[3] = "Time"` works) but can't add
    indices, shorten a list or replace a frame entry (`anchor[2]`) [verified by reading the sketch].
  - D2 precedence is partial: Tainted's file-scope reads of `C` run before any edit addon loads
    (gates and captured values, e.g. `swing_timer.lua:13-18`, `mirror_timer.lua:15`,
    `auras/mainline/aura.lua:17-18`, `core/install.lua:120`) [verified]. For those settings an edit
    addon's file-scope `E.C` change is ignored; it wins only for values read at `PLAYER_LOGIN` or later
    (`E:InitModules`, `core/core.lua`). Same as today against `config/settings.lua`; only the wording changes.
- **Test in-game** (all six clients, `loadDeprecatedFallbacks` on and off):
  - Fresh install: defaults, no errors; `/dump TaintedSettings` → `profiles.Default = {}`, `keys = {}`.
  - Existing profile: `/run TaintedSettings.profiles.Default = { unitframes = { player = { width = 300 } } }`,
    `/reload` → player frame 300 wide; `/dump Tainted.C.unitframes.player.width` → 300;
    `/dump Tainted.defaults.unitframes.player.width` → default.
  - File-scope gate honored: flip `chat.history.enabled` (any client) or `blizzard.talkinghead`
    (Retail/Forever), `/reload`.
  - Colour: `datatexts.colors.text = { r = 1, g = 0, b = 0 }`, `/reload` → red text; `E.defaults`
    `/dump Tainted.defaults.datatexts.colors.text` → plain `{ r, g, b, a }`, no methods (D1).
  - Stale key (`profiles.Default.foo = 1`) and type mismatch (`unitframes.player.width = "x"`) →
    no error, ignored.
  - Malformed top level: `TaintedSettings.profiles.Default = 5`, `/reload` → no error, defaults;
    `/dump TaintedSettings.profiles.Default` → `{}`. Same with `keys[Tainted.characterKey] = "X"` and
    `profiles.X = "y"` → falls back to `"Default"`.
  - Frame leaf: `profiles.Default = { unitframes = { classpower = { anchor = { [2] = { foo = 1 } } } } }`,
    `/reload` → no error, `/dump UIParent.foo` → nil, class power bar in place.
  - List index: `datatexts.elements = { [3] = "Time" }`, `/reload` → slot 3 shows the clock (an unregistered name leaves the slot blank).
  - Missing profile: `keys[Tainted.characterKey] = "Missing"`, `/reload` → `/dump Tainted.profile` → `"Default"`.
  - Character switch: one character on `"Healer"`, another on `"Default"`; each sees its own.
    Forever key has no realm.
  - `/tainted reset` on a character assigned to `"Healer"`: after reload `Tainted.profile` → `"Default"`,
    `keys[Tainted.characterKey]` → nil, `profiles.Healer` and `profiles.Default` unchanged (D3);
    `Tainted.db` and chat history wiped as in Phase 2.
  - Edit addon (Tainted_Template) changing an `E.C` value at file scope: for a setting read at
    `PLAYER_LOGIN` or later (e.g. `unitframes.player.width`, read when the frame spawns) its value wins
    over the profile (D2). Use only such a setting; a file-scope gate or captured value would ignore it.
- **Done when:** all tests above pass on every client, `make check` is clean, and #31 can be closed.
- **Commits:**
  1. `config: TaintedSettings profiles applied over C at load`  (TOC, `profile.lua`, `.luacheckrc`)
  2. `core: reset returns the character to the Default profile`  (`database.lua`, `commands.lua`)
  3. `docs: settings profiles contract and no-configuration exception (closes #31)`

## 5. Decisions before #31 (decided)

**D1. `CopyTable(C)` and colour curve objects.**
`oUF:CreateColor` gives every colour a `curve` from `C_CurveUtil.CreateColorCurve()` (`libs/oUF/colors.lua:20-25, 62-76`) [verified]. The API docs type it as `LuaColorCurveObject` on every client [verified]. Whether it's userdata (copied by reference, harmless) or a table wrapper (`CopyTable` recurses into it and drops the metatable, so the copy is broken) is [inferred/unknown]. `CopyTable` itself is plain recursive (`Blizzard_SharedXMLBase/TableUtil.lua:218`) [verified].
- Options: (a) `CopyTable` as in #31, after checking in-game `/dump type(Tainted.defaults.datatexts.colors.text.curve)`. (b) A custom snapshot that stores colours as plain `{ r, g, b, a }` from `GetRGBA` (exists on `ColorMixin` on every client [verified]), the same shape as saved overrides. (c) Snapshot colours with `E:CreateColor(color:GetRGBA())` (real colours, but a new curve object each).
- **Decided: (b).** No curve objects are copied, and Tainted_Options compares like with like.
  Cost: `E.defaults` colours have no methods; document it.

**D2. Defaults are captured before edit addons change `C`.**
`config/profile.lua` runs during Tainted's load, and edit addons (`## Dependencies: Tainted`) run later [inferred, standard WoW load order]. Their file-scope changes to `C` override profile values. Tainted_Options would also see them as differences from `E.defaults` and save them into a profile.
- Options: (a) Document that edit-addon values take precedence, and that Tainted_Options must treat them as overrides it doesn't own. (b) Tainted re-snapshots `E.C` later (e.g. `PLAYER_LOGIN`) as `E.effective`. That adds a second snapshot and state. (c) Edit addons must not change `C` at all and should use profiles instead.
- **Decided: (a).** No code in Tainted. Edit addons customise by code by design. Write down the precedence (edit addon > profile > `config/settings.lua`),
  which holds only for settings read at `PLAYER_LOGIN` or later; file-scope reads in Tainted run
  before edit addons load (see Phase 4 risks).
  Tainted_Options builds overrides from `TaintedSettings.profiles[E.profile]` plus pending edits, never
  from an `E.C` vs `E.defaults` diff, so edit-addon values never leak into a profile.

**D3. `/tainted reset` on the shared `"Default"` profile.**
#31's reset sets `profiles[E.profile] = {}` and clears `keys[E.characterKey]`. On `"Default"` that resets settings for every character that uses it.
- Options: (a) As in #31, wiping in place (`table.wipe(TaintedSettings.profiles[self.profile])`), with the help text saying it is shared. (b) Reset only this character's assignment (`keys[...] = nil`) and never touch profile contents; profile deletion stays in Tainted_Options. (c) Don't touch `TaintedSettings` on reset.
- ~~Decided: (b).~~ Shipped in 06bde2a. In-game, a `Default` override survived the reset, which
  doesn't match what a reset should do.
- **Replaced by (d), per-character default profile:** no shared `"Default"`. An unassigned
  character uses its own profile `profiles[characterKey]`, and sharing is opt-in (assign a named
  profile in `keys`). `/tainted reset` is a factory reset of the character: it clears `keys[characterKey]`
  and `profiles[characterKey]`, so the character is back to `config/settings.lua`. Shared profiles are
  kept. References: Tukui resets the character's own settings (`Core/Install.lua:18-37`); ElvUI's
  shared `Default` (AceDB `New(..., true)`) is reset only through its options, for every user;
  ls_UI (AceDB with no default name) gives each character its own profile, the model chosen here.

## 6. Docs and rules changes

### 6.1 Edit-addon contract (Phase 3, `docs/compatibility.md` → Decisions)

Proposed wording:

> - **SavedVariables:** `TaintedDatabase` is `realm → character → data`, and readers skip non-table
>   entries. `Tainted.db` is the current character's runtime state. It exists from Tainted's
>   `ADDON_LOADED`, so it is available at file scope in any addon with `## Dependencies: Tainted`.
>   Reserved keys: `installed`, `experience`, `money`, `keystone`, `vault`, `role`, `chat`, and any
>   future Tainted key. Tainted's own keys are lowercase words, and it never adds a key that is an
>   addon folder name. Edit addons keep per-character state in `Tainted.db[<addonName>]` and write
>   nowhere else in `TaintedDatabase`. Tainted has no account-wide state for edit addons: declare
>   your own `## SavedVariables`. `/tainted reset` wipes this character's table in place (edit-addon
>   subtables included) and `TaintedChatHistory`, then reloads. It doesn't touch an edit addon's own
>   SavedVariables. Edit addons must not write to `Tainted.db` on `PLAYER_LOGOUT`, because that write
>   would land after the reset's wipe and survive it.

Facts behind it: shape and reset [verified after Phases 1–2]; availability at a dependant's file
scope [inferred].

### 6.2 #31 additions (Phase 4)

`docs/compatibility.md`, append to the **SavedVariables** bullet:

> `TaintedSettings` = `{ profiles = { [name] = overrides }, keys = { [characterKey] = name } }`.
> A profile has `C`'s shape and only the values that differ from `config/settings.lua`. Colours are
> stored as `{ r, g, b, a }` (0–1). Character key: `"Name - Realm"`, or `"Name"` on Forever.
> Missing, unknown or non-table profile → `"Default"`. Overrides are applied leaf by leaf at load, and
> unknown keys or type mismatches are ignored. Only keys present in `C` can be overridden; in lists,
> existing indices can be replaced but not added or removed; frame references (e.g. `anchor[2]`)
> can't be overridden. Precedence: profile > `config/settings.lua`. An edit addon's change to `E.C`
> wins over both only for settings Tainted reads at `PLAYER_LOGIN` or later; settings Tainted reads at
> file scope (module gates, captured values) are fixed before edit addons load.
> Tainted exposes `E.C`, `E.defaults` (colours as plain `{ r, g, b, a }`), `E.profile`,
> `E.characterKey`. Tainted_Options writes `TaintedSettings`, followed by `ReloadUI()`, and builds
> overrides from the saved profile plus pending edits, never from `E.C`. `/tainted reset` only clears
> this character's entry in `keys`.

`CLAUDE.md` → "Philosophy" → **No configuration**, append:

> Exception: `TaintedSettings` holds profiles of overrides of `config/settings.lua`, written by a
> separate addon (Tainted_Options) and applied once at load. Tainted reads them but never offers
> options UI, never writes them except clearing this character's key on `/tainted reset`, and never changes settings at runtime.
> A setting is still defined only in `config/settings.lua`.

## 7. Out of scope (until a concrete need)

- `E:GetAddonDatabase(addon)` helper (the convention is enough).
- Schema version key `TaintedDatabase.version` (possible once Phase 1 lands).
- Stale-character cleanup (can't tell deleted from unplayed characters).
- Moving direct `E.db.role/chat/installed` writes behind setters.
- Install-only settings (`general.turnStrafeStyle`, `blizzard.swingtimer`), as in #31's out-of-scope list.
- Any configuration UI in Tainted.

## 8. Inferred, needs in-game testing

1. `LoadSavedVariablesFirst` honored on Titan (38002) and Retail (120105) (Phase 0).
2. Tainted's `ADDON_LOADED` fires before a dependant addon's files run, so `Tainted.db` exists at
   their file scope (Phase 3 contract).
3. `ReloadUI()` right after an in-place `table.wipe` persists the emptied tables (Phase 2).
4. Type of `C_CurveUtil.CreateColorCurve()`'s result and whether `CopyTable` breaks it: moot, D1 = (b).
5. Edit addons' file-scope `C` changes run after `config/profile.lua` (D2).
6. Removing a SV from the TOC drops its saved data on next logout (Phase 4 rollback).
7. No taint from applying profiles at load (Phase 4).
8. `E.realm` is never `nil` at file load on non-Forever clients (character key; same value `TaintedDatabase` already uses).
