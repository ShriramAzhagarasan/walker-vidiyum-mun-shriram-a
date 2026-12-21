# Submission

*(Earlier submission notes are in git at their tags, `a3` to `a9`.)*

```text
Assignment: Assignment 10 - Final Project: From Brief to Export
Student: Shriram Alagarasan
Project name: walker-vidiyum-mun-shriram-a, Vidiyum Mun (விடியும் முன், "Before Dawn")
GitHub repository URL: https://github.com/ShriramAzhagarasan/walker-vidiyum-mun-shriram-a
Tag a10 commit SHA: given in the Canvas note (a commit can't contain its own SHA)
Game-source revision shown in both films: 797cd84 (797cd84a7159fd6884bff3d54b4e550c8a84fefc); later commits change only docs, evidence and film records (`git diff 797cd84 a10 -- godot scripts` is empty)
Godot version, renderer, and operating system: Godot 4.7.2.stable.official.ed1daf0bf; Forward+ (Metal 4.0); macOS on an Apple M1 Pro
Renderer changed for export (yes/no; if yes, from what): no (Forward+ throughout; the export only needed the etc2_astc import flag)
Game-AI or systems element (from Assignment 9, or changed and why), in one sentence: A9's GOAP for Advay, now in the finished game. He plans at midnight from what he believes, after Selvam humiliates him at the fence; acts at 1:40; and when Manikandan refuses, replans and sulks. An audit shows that continuing from a save matches playing straight through (0 mismatches).
Persisted data and save rules (one line): loop progress (loop, clues, phone notes, completed) in user://progress.json; version read first; a newer file is never overwritten; the whole file is validated before live state changes; warn and stay playable; temp file then rename; empty default path in tests, which run with HOME redirected (CHANGE-BRIEF Part C, Revision 2).
State claimed (source-ready or export-ready) and its evidence: export-ready (built from the final revision with templates; the .app launched on the M1 Pro, Metal Forward+, exit 0; pack listing inspected; and a second player, Sajeev Salem Sivarajan, opened and finished it on his own Mac, getting past the macOS prompt himself, TEST-REPORT A10.9). Gatekeeper rejects the ad-hoc signature on first open (evidence/a10/export/).
Export target; templates installed (yes/no): macOS (universal, ad-hoc signed); yes (4.7.2.stable, macos.zip)
Export package filename and SHA-256 (if built): Vidiyum Mun.zip, 2f6a603593a9ff18c6af6e16daddd3bc2c5fb871ab2508f4daca06f97ff4449b (built at 797cd84; kept out of git)
Pitch ledger (delivered / changed / dropped counts): 4 / 2 / 0
License for my contributions: MIT for code, CC BY 4.0 for writing and design (LICENSE); third-party and generated assets keep their own terms (SOURCES.md)
Walkthrough film URL, filename, SHA-256: https://northeastern-my.sharepoint.com/:v:/g/personal/azhagarasan_s_northeastern_edu/IQCqJEvbkmqhTI1VdkydeW_rAfPgWUft08zmydpPQS5g2qk?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=fJcrLs , claude-liam-vidiyum-mun-a10-walkthrough.mp4 (8:31, 4K), cf2684f29ccd4f85b6194d63e7c29e8ef826d3a2af4d98a82e049757b576acc6
GDD film URL, filename, SHA-256: https://northeastern-my.sharepoint.com/:v:/g/personal/azhagarasan_s_northeastern_edu/IQAlZ1FbeBbbSaY5UmbyHCSzAaYwFM3zmUJc_8L1plrn-v8?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=jKFbvZ , claude-liam-vidiyum-mun-a10-gdd.mp4 (13:50, 4K), 916b0dea9ec556ec9131faa3e974152394f396031ea3d2401ca5a92a84a8cf7b
Summary of my work: see below
Known limitations: see below
```

## Summary of my work
- **Shriram (human):**
  - Decided the A10 scope in the brief, before any build run: save loop progress; a macOS export with templates; both
    menus; the audit's gap.
  - Wrote the brief's Parts A, D, E, F and G with ChatGPT's help.
  - Approved the save rules, the test contract and the run order.
  - Decided the A3 props question ("SUV only") and approved both story passes (Revisions 4 and 5).
  - After playing it ("there is a lot of dialogues … I don't see an animation at all"), chose the staging and the
    labelled concept art (Revision 6), and the four guests (Revision 7). Declined an AI-generated video in place of
    gameplay.
  - Renamed Krish, and chose to roadmap the full house and party (GDD §19) rather than rush it.
  - The human checks and reflection are in TEST-REPORT A10 and FRICTIONAL.md.
- **Claude (AI):**
  - Wrote the brief's §0 facts and drafted Parts B, C and H.
  - Ran eleven scoped `claude -p` build sessions and gated each one: import, every test with HOME redirected, the
    diff, and the real save folder.
  - Drafted the story lines and the rough Tamil.
  - Wrote GDD.md, PERFORMANCE.md, the README and TEST-REPORT sections, HANDOFF.md and the AI-recorded FRICTIONAL
    entries.
  - Two agents made the two Brutalist films.

## Known limitations
- **Not built:** the full game in the Game Bible: the house, first floor, driveway, walkable beach, 10–15 guests, the
  bar with its drunk effect, and the DJ (GDD §19, proposed).
- **Not verified:**
  - the export beyond the second Mac;
  - GPU time in the profile;
  - a screen reader.
- **Rough translation:** the story captions' Tamil is Claude's rough translation, unchecked by a native speaker.
- **The A3 rock shrine and fence** stay in the A3 showcase: they were invisible from the deck camera.
- **A9 cost tail:** 2 of 9 cost runs had a worst decision step over 0.5 ms, both before the final revision.
- **The A9 tutorial:** no learner tryout yet.
