# RIFF — Vidiyum Mun: The Design, Against the Build

Artifact + range | visible observation | interpretation (and its source) | narration (gist) | next experiment.
Captures: Film 1's same-build scripted-input takes at godot revision `73ff5e7` (build id `e5f237f8…`), copied
byte-for-byte (hashes in `evidence/capture-sha256.txt`). Ranges resolved from the input logs (t = frame / 30); exact
values in SHOTLIST.md. Observations below were checked on extracted frames (`_qc/pilot/gameplay.png`, crops).

| Artifact + range | Observation | Interpretation / source | Narration (gist) | Next experiment |
|---|---|---|---|---|
| run-B `ask` (B07) | Dialogue with Manikandan; "> Ask about Selvam / Just getting some air"; note "Mani anna kept the keys. Advay can't drive." | M3 rule (GDD M3). **The F9 panel (bottom-left) covers the dialogue box, including the choice line** (crop `_qc/pilot/B_ask_crop.png`). | the payoff; the overlay hides the choice | move the panel when a dialogue is open, or test overlay/dialogue overlap (A9 f7188a3 moved it off the HUD, not off the dialogue) |
| run-A `midnight1` (B09) | 10:49 PM ×8 → 12:00 plan cost 4, reason "midnight: Selvam made him look small; he wants control back"; captions M1, M2 (wrapped), M3, M4 | Revision 4 beat 1; overlay reads the planner (CLAUDE.md A9) | plan + motive at midnight | AT20 / H5: does the motive read in play? |
| run-B `replan` (B10) | 1:39 → 1:56 AM; Manikandan "Sir, kaalaila naane ottaren. Boss order."; F9 Save face, SulkOnDeck cost 1, reason "Manikandan refused: he is keeping the keys for Hari" | same clock event (test_a9_pins) | refusal → replan → sulk | AT20 |
| run-B `continue` (B12) | second process; title "Continue — night 2" focused; loop 2 at 8 PM | Part C | memory survives a relaunch | AT13 in the exported app (H2) |
| run-D `corrupt` (B13) | warning "Saved progress couldn't be read, starting fresh."; Continue hidden. **The warning is drawn over the "Before Dawn" subtitle** (crop `_qc/pilot/D_crop.png`). | GDD F67: "the store's status is tested; the label's text is not" | failure case; untested label overlaps | a layout test for the warning label |
| run-A `deck` (B19) | 8 PM call; dialogue "Krish veetla dhaan Ma…" (rename visible); walk across the marble deck | A5–A7 layers in one scene; Revision 4 Krish | art and sound as they play | H12: gaana authenticity (Shriram's ears) |
| run-A `title` (B25) | buttons, focus on New night; controls line "Walk: A / Left / W / Up · Talk: E / Space · Fast-forward (hold): T · Pause: Escape / P · Mute music: M · Mute sfx: N" | `_controls_hint` lists Walk from `move_left` + `move_up` only (`intro.gd:136-143`) | ledger row 2; D/S/right/down not named | AT17: a stranger's first 60 s, stopwatch |
| figures/story.png (B18) | run-A frames: M2 + F9 reason; 5:50 AM stakes card; loop-2 "Hari (thinking)" T1s | Revision 4 beats 1–3 | the story the review asked for | H10: does anyone want another loop? |
| figures/audit.png (B14) | 71 `==`, 0 `!=`; RESULT 0 mismatches (b)/(e) | Part F.1 prediction not borne out in (b)/(e); the dropped note was found by reading (FRICTIONAL A10) | audit result | — |
| figures/world.png (B17) | Claude's run-5 look-check stills: SUV on the driveway; shrine/fence only as paint | Revision 3 amendment (Shriram) | why the SUV only | H3-style look check in the export |
