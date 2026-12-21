# SHOTLIST — Vidiyum Mun: The Design, Against the Build

godot-gdd, walker mode · Liam (Kokoro am_onyx) · 3840×2160, 30 fps · total 829.6 s · planning_only=False · capacities=shriram · story_rev4_gated=True

Status column = the beat's `design_status` (proposed / implemented / observed / pending / comparison); each beat also shows its status banner on screen. Gameplay beats are same-build scripted-input captures reused from Film 1 (see SOURCES.md).

| Beat | Start s | Dur s | Act | Status | Visual | Role |
|---|---|---|---|---|---|---|
| B00 |    0.0 |  14.2 | ASK | — | ClaudeComposerAsk | Walker B00. Illustrative reconstruction of the ask (labelled), never a transcript. |
| B01 |   14.2 |  12.0 | BLUF | — | BrutalistHesitantWriter | Hesitant writer; single-word correction 'approved' -> 'labelled' (GDD r1 is not approved; every row is labelled). |
| B02 |   26.3 |  20.2 | METADATA | pending | GodotDesignBoard | §1: ownership, approval status, the four labels. |
| B03 |   46.5 |  20.6 | VISION | comparison | GodotDesignFigure · figures/vision.png | §2 Vision, §3 Pillars. |
| B04 |   67.1 |  18.6 | LOOP | comparison | GodotDesignFigure · figures/loop.png | §4 Core loop, §8 Progression. |
| B05 |   85.8 |  22.4 | GOALS | pending | GodotDesignBoard | §5 Player-experience goals; Appendix B Traceability. |
| B06 |  108.1 |  20.9 | MECHANICS | observed | GodotDesignBoard | §6 Mechanics M1–M3. |
| B07 |  129.0 |  22.5 | PLAY | observed | GAMEPLAY run-B 77.07–99.60 s (real time; held final frame labelled if narration is longer) | Gameplay evidence for M3. |
| B08 |  151.6 |  23.1 | TECHNIQUE | observed | GodotDesignFigure · figures/goap.png | Technique: GOAP as it works in the finished game (M4, F47). |
| B09 |  174.7 |  18.0 | PLAY | observed | GAMEPLAY run-A 92.50–110.37 s (real time; held final frame labelled if narration is longer) | Gameplay: the midnight plan. |
| B10 |  192.7 |  13.7 | PLAY | observed | GAMEPLAY run-B 99.60–113.27 s (real time; held final frame labelled if narration is longer) | Gameplay: refusal -> replan -> SulkOnDeck. |
| B11 |  206.3 |  20.6 | SAVE | observed | GodotDesignBoard | Technique: save rules (Part C, Revision 2). |
| B12 |  226.9 |  11.5 | PLAY | observed | GAMEPLAY run-B 0.00–11.47 s (real time; held final frame labelled if narration is longer) | Gameplay: Continue across a relaunch. |
| B13 |  238.4 |  16.1 | PLAY | observed | GAMEPLAY run-D 0.00–10.00 s (real time; held final frame labelled if narration is longer) | Gameplay: corrupt-save outcome. |
| B14 |  254.5 |  22.1 | AUDIT | observed | GodotDesignFigure · figures/audit.png | Technique: the continue-from-save audit. |
| B15 |  276.5 |  20.3 | GATE | observed | GodotDesignBoard | Technique: what the gate found that tests missed. |
| B15B |  296.8 |  31.5 | REVISE | observed | GodotDesignFigure · figures/revise.png | Inspect-and-revise: six layout defects seen in the films' footage, not by tests; fixed in run 7b. |
| B16 |  328.3 |  18.2 | SYSTEMS | implemented | GodotDesignFigure · figures/systems.png | §7 Systems and the Godot implementation contract. |
| B17 |  346.5 |  19.2 | WORLD | comparison | GodotDesignFigure · figures/world.png | §9 World. |
| B18 |  365.7 |  30.7 | NARRATIVE | comparison | GodotDesignFigure · figures/story.png | §10 Narrative, §11 Characters; the A8 review's story-vs-mechanics thread; Revision 4 (switch: tools/story_state.json). |
| B18B |  396.4 |  22.6 | PLAYTEST | observed | GodotDesignFigure · figures/playtest.png | Human playtest → Revisions 6–7 (PA as a human check). |
| B19 |  419.0 |  18.7 | ART | observed | GAMEPLAY run-A 37.30–55.07 s (real time; held final frame labelled if narration is longer) | §12 Art direction, §13 Sound and music (gameplay evidence). |
| B20 |  437.7 |  20.7 | FEATURES | comparison | GodotDesignFigure · figures/features.png | §14 Features. |
| B21 |  458.4 |  23.7 | SCOPE | pending | GodotDesignBoard | §15 Scope. |
| B21B |  482.1 |  21.8 | ROADMAP | proposed | GodotDesignFigure · figures/roadmap.png | §19 Roadmap (Shriram's direction): the full house and party, proposed. |
| B21C |  503.9 |  17.0 | CONCEPT | proposed | GodotDesignFigure · figures/concept.png | §19 concept art, labelled; Shriram's choice of stage + concept art over an AI gameplay video. |
| B22 |  520.9 |  20.8 | EXPORT | comparison | GodotDesignFigure · figures/export.png | Technique/ledger: export state with evidence. |
| B23 |  541.7 |  35.4 | PROFILE | observed | ExecutedData | Ledger item 3 evidence: PERFORMANCE.md §1, §3 (numbers parsed from its logs). |
| B24 |  577.1 |  28.3 | LEDGER | comparison | GodotDesignFigure · figures/ledger1.png | Pitch ledger rows 1–3. |
| B25 |  605.4 |  12.3 | PLAY | observed | GAMEPLAY run-A 0.00–10.50 s (real time; held final frame labelled if narration is longer) | Ledger row 2 evidence: the title and its controls line. |
| B26 |  617.7 |  22.8 | LEDGER | comparison | GodotDesignFigure · figures/ledger2.png | Pitch ledger rows 4–6. |
| B26B |  640.5 |  25.2 | STRANGER | observed | GodotDesignBoard | Second player (Sajeev): PX3/PX5 evidence from a human, with the hint disclosed. |
| B27 |  665.8 |  22.5 | RISKS | comparison | GodotDesignBoard | §16 Technical constraints, §17 Risks. |
| B28 |  688.3 |  22.9 | OPEN | pending | GodotDesignFigure · figures/open.png | §18 Open questions and human decisions pending. |
| B29 |  711.2 |  19.8 | ACCEPTANCE | comparison | GodotDesignFigure · figures/accept.png | Appendix A Acceptance tests. |
| B30 |  731.0 |  21.1 | PROVENANCE | comparison | GodotDesignBoard | Appendix C Provenance, Appendix D Revision history, Correction note. |
| B31 |  752.1 |  46.0 | VERDICT | — | ClaudeVerdictArtifact | Verdict: five Supervisory Capacities, status=shriram (tools/capacities.json). |
| B32 |  798.1 |  26.4 | HANDOFF | — | ClaudeComposerAsk | Your Turn: bounded prompt read aloud verbatim; revise one hypothesis and specify its test; signs off. |
| B33 |  824.5 |   5.1 | OUTRO | — | ClaudeTitleOutro | OUTRO-LOCK: ClaudeTitleOutro, exact title, @NikBearBrown, slug-seeded mascot; spoken, no jingle. |
