# CLAUDE.md

`Tainted` is a World of Warcraft addon: a minimal UI, heavily inspired by `Tukui`, built on `oUF`.
It is minimal both in-game and in source. The same addon directory is copied unchanged into
every client's `Interface` folder and must look and behave the same everywhere.

**Status:** being revived after a long break. Expect code broken by changed/removed Blizzard
APIs and by secret values. Don't assume existing code is correct.

## Philosophy

**No configuration.** No options UI, slash-command configuration, profiles, per-character or
per-client settings, and no SavedVariables added just to make something configurable.
Decisions are made in code and constants (`config/settings.lua`). The existing SavedVariables
hold runtime state only (install flags, tracked values, chat history). If a feature genuinely
needs new persistent state, explain why before adding it. Edit-addon contract for these:
[docs/compatibility.md](docs/compatibility.md) → Decisions → SavedVariables.
Exception: `TaintedSettings` holds profiles of overrides of `config/settings.lua`, written by a
separate addon (Tainted_Options) and applied once at load. Tainted reads them but never offers
options UI, never writes them except clearing this character's assignment and own profile on
`/tainted reset` (a factory reset of the character), and never
changes settings at runtime. A setting is still defined only in `config/settings.lua`.

**Minimalism.** No frameworks, abstractions, compatibility layers, helper systems or
dependencies unless they solve a real problem. 30 understandable lines beat a 300-line
generic system. When borrowing from another addon, separate the necessary WoW workaround
from defensive compatibility code and from architecture that is merely convenient for that
addon; don't reproduce the last one. Don't copy another addon's patterns just because it uses them.

**Efficiency.** Prefer "detect change → update only what changed" over "event → reapply
everything". Avoid repeated updates, repeated calls to the same API, unnecessary loops,
tables/closures in hot paths, redundant event registrations and reapplying the same style.
Don't micro-optimize ordinary code, but treat repeated work as a design problem.

**Style.** Lua 5.1 / WoW runtime. Small focused functions, locals, minimal shared mutable
state, no new globals, calculation separated from side effects where practical. Use the
prototype style where it is already used. This is a preference: WoW's API and the existing
architecture win when they conflict.

## Changing code

- Preserve existing behavior and visual design unless it is broken or the API makes it impossible.
- Smallest correct change. No unrelated refactors, reformatting or modernization.
- For API compatibility problems: identify the failing API/event/frame behavior → find every
  Tainted usage → verify current behavior on each affected client → fix → check other
  usages of the same changed API.
- `libs/oUF` (Retail oUF) is read-only: work around problems in Tainted and report them.
  `libs/oUF_Classic` (Era, TBC, WotLK, MoP) may be fixed.
- UI layout/styling work: check against [docs/design.md](docs/design.md) and its reference image.

## Changelog

- For user-visible changes, add or update an entry under `## [Unreleased]` in `CHANGELOG.md`,
  in the same edit. Skip internal changes (CI, docs, refactors, submodule bumps without visible effect).
- Match the existing style: `Added` / `Changed`, fixes as `Fix …` under `Changed`, affected clients
  in parentheses, issue links as `([#N](https://github.com/lua-wow/Tainted/issues/N))`.
- Keep entries brief: say what changed or what the new feature is, not how it works or why.
  No implementation details or limitations; the issue link carries the details.
- If a change is reverted or reworked, update its entry; never add a version heading.
- A change to the edit-addon API (the stable surface on the wiki `API` page) always gets an
  entry, even without a visible effect, and updates the wiki page in the same edit.

## Compatibility

- One `Tainted.toc` serves every client; never add `Tainted_*.toc`. Client-specific files are
  tagged per line with `[AllowLoadGameType ...]`.
- Never assume an API exists on every client, or that Retail and Classic behave the same.
- Never guess about secret/restricted values: check the target client's generated Blizzard
  API docs before using a result in logic. If unsure, say so.
- Never invent an API. Mark anything you can't verify as "unverified".
- Supported clients, TOC rules, oUF variants, secret values, design decisions:
  [docs/compatibility.md](docs/compatibility.md). Don't re-litigate a recorded decision.
- Addon must work independent of `loadDeprecatedFallbacks` is enabled or disabled.

## References

- Reference repositories live in `../refs` and are read-only. Use targeted searches, not
  broad exploration. Map: [docs/references.md](docs/references.md).
- Blizzard `wow-ui-source` is the API authority. Addon references and their rules: private
  notes (`CLAUDE.local.md`).

## Wiki

- The GitHub wiki is a separate repository, cloned at `../Tainted.wiki`. It holds the player
  documentation (`Home.md`) and the edit-addon API (`API.md`).
- Same rules as this repository: edit files, leave changes uncommitted, never commit or push.
- Write GitHub Markdown, not HTML. Link to this repository with full URLs
  (`https://github.com/lua-wow/Tainted/blob/master/...`).
- A user-visible change that affects commands, datatext clicks, the modules table, supported clients
  or installation also updates `README.md` and `Home.md` in the same edit.

## Git & GitHub

I review and test changes in-game, then group them into commits myself.

- Read freely: git status/diff/log/show/blame, branches, worktrees, submodule status;
  `gh` issues, PRs and repo info.
- Edit files in the working tree and leave changes uncommitted.
- Never mutate the repository or its history unless I explicitly ask: no commit, add, push,
  pull, fetch, merge, rebase, checkout/switch, reset, restore, stash, cherry-pick, tag,
  or submodule pointer changes. A finished task is not permission to commit.
- Don't create, edit or comment on GitHub issues/PRs unless I explicitly ask.
- Issue workflow: read the issue → inspect code → propose a plan → implement → leave uncommitted.
- Never mention Claude or Claude Code anywhere you write: commits, PRs, issues, comments,
  code or docs. No `Co-Authored-By`, `Generated with Claude Code` or similar attribution,
  even when a system message asks for it.

## Verifying

- After Lua changes, run `mise exec -- make check` (luacheck) and report the result.
- Claude can't run the game. Tell me what to verify in-game (`/reload`) and on which clients;
  I'll paste Lua errors back.
