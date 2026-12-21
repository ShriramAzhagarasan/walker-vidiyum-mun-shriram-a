# SOURCES — Vidiyum Mun: The Design, Against the Build

Film 2 of the A10 final project (Brutalist `godot-gdd`, walker mode). Built by a Claude Code (Opus 5.5) subagent of the
main A10 session, 2026-12-20. Narration: Liam, in for Bear (Kokoro `am_onyx`, local, free). No paid API, no upload.

## The document
- `GDD.md` — Claude's draft r1 (2026-12-19) + correction note (2026-12-20); **Shriram's approval pending**. SHA-256 at
  build time in `gdd-evidence.json` (`document.sha256`); the checker fails if the file changes.
- Base design: `design/GAME-BIBLE.md` (approved by Shriram 2026-10-19, `cda28cc`).
- Method the GDD followed: `prompts/walker/zelda-gdd.md` (MIT, nikbearbrown/walker).

## Briefs, records and evidence (repo-relative; copies with hashes under `evidence/`)
- `CHANGE-BRIEF.md` (A10): §0, §1 (Shriram's decisions), Parts A–H, Revisions 2, 3 (+ amendment), 4 and 5 (+ amendment).
  Parts A, D-state, E, F, G are Shriram's text, paraphrased with ChatGPT's help (disclosed in the repo's SOURCES.md).
  Revisions 4–5 caption lines: English drafted by Claude and approved by Shriram; the Tamil is Claude's rough translation at Shriram's request.
- `GDD.md` §19 (Roadmap): Shriram's direction for the full house and party, recorded by Claude; the suggested build order in it is Claude's.
- `design/briefs/CHANGE-BRIEF-A9.md` (GOAP rules D.1, Shriram's), commit `6cbc5a4`.
- `pitch/PROJECT-BRIEF.md` (A8 pitch: "Will exist", "Out").
- `HANDOFF.md`, `FRICTIONAL.md` (A10 sections), `PERFORMANCE.md`, `evidence/a10/` (export, performance, look-run5,
  sessions), the gate logs (`logs/run6b-gate/` at the 73ff5e7 lock; the final gate when it exists).
- External: Jeff Orkin, "Three States and a Plan: The A.I. of F.E.A.R.", Game Developers Conference 2006 — cited as the
  technique's source, as in the A9 brief. No other claim about a shipped game is made.

## Game footage
Same-build captures reused from Film 1 (`youtube/claude-liam-vidiyum-mun-a10-walkthrough/`, see its `CAPTURE.md`):
windowed Godot Movie Maker, native 3840×2160, 30 fps, **scripted keyboard input, not a playtest**, scratch HOME. Files
are copied byte-for-byte into `capture/` and hashed in `gdd-evidence.json`; the game revision and build id are in
`evidence/game-revision.txt` and `beat_sheet.json` → `metadata.game`. The skill allows this reuse ("Actual same-build
engine images and captures may be reused with hashes, capture method and source-build evidence").

## Superseded footage kept as evidence
- `evidence/before-7b/`: three frames and one input log from Film 1's captures at `73ff5e7` (hashes in
  `capture-sha256-73ff5e7.txt`), the "before" side of the inspect-and-revise beat (B15B). The film's gameplay beats use only
  the final-revision captures.

## Labelled non-footage visuals
- `evidence/look-run5/*.png`: Claude's **look-check stills** from build run 5 (1280×720, enlarged) — labelled on screen.
- `figures/*.png`: explanatory figures drawn by `tools/make_figures.py` from the named files; solid = built,
  dashed = proposed; terminal images are verbatim log lines (padding collapsed, wraps marked).
- B00 and B32 composer views are **reconstructions** ("ILLUSTRATIVE RECONSTRUCTION · NOT A TRANSCRIPT" / a suggested prompt).

## Human vs AI
- Shriram's five Supervisory Capacities (B31) are his final wording from FRICTIONAL.md, "worded with ChatGPT's help" (his disclosure), quoted short; the evidence notes are Claude's.
- Sajeev Salem Sivarajan's words (B26B, B24): TEST-REPORT A10.13, verbatim, quoted with his consent; the hint he was given is disclosed on screen.
- `design/concept/*.png` (B21C): AI concept art (FLUX.2 [klein] 4B), labelled on every frame "AI CONCEPT ART · PROPOSED · NOT IN THE GAME"; provenance in `design/concept/README.md`.
- Shriram: the story, cast, decisions, Part E predictions, the Revision 3 amendment and Revision 4–7 choices, playtest notes (TEST-REPORT A10.13), approvals
  where dated records exist. His five Supervisory Capacities moments are **pending**; B31 shows clearly labelled drafts.
- Claude: GDD r1, briefs' drafts B/C/H, every build run, this film's script, figures and checks.
- Toolkit: brutalist.art (`godot-gdd`, `ai-explainer`, `riff`), Remotion compositions `ClaudeComposerAsk`,
  `BrutalistHesitantWriter`, `GodotDesignBoard`, `GodotDesignFigure`, `ExecutedData`, `ClaudeVerdictArtifact`,
  `ClaudeTitleOutro` (unmodified).

## Corrections applied while scripting (DOUBLE-CHECK)
- Run counts counted from `exit=` lines (30/31/32/34/34/35), not copied from handoff notes that say 34–38.
- "0 mismatches across (b)–(e)": the audit's RESULT line covers (b) and (e); (c) is a deliberate counter-case (crash),
  (d) a match check (`true`). The film says exactly that.
- Pitch row 5 ("a test report a stranger can rerun") is pending, not delivered: no A10 fresh-clone or stranger rerun is
  recorded.
