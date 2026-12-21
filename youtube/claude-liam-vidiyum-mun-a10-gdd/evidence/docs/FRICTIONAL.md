# Frictional log: Vidiyum Mun (A2)

Dated log of the design as it happened. Each entry separates **Shriram** (the human: decisions, taste, edits), **Claude** (AI assistant: plans, code, prompts, drafts) and the **models** (generated outputs).
Entries for 2026-10-01 and 2026-10-02 are **retrospective**, written on 2026-10-06 from the Claude Code session transcript and Shriram's verbatim messages in `design/input/SHRIRAM-DECISIONS.md`.

## 2026-10-01: choosing the game (retrospective)
- **Wanted:** the game I actually want to build this semester, a story-driven open-world feel inside one location, as an homage to Chennai.
- **Asked / decided (Shriram):** picked "The Last Party: a time loop on ECR" and made it about a middle-class Chennai boy taken to a rich kid's beach-house party.
- **What Claude gave:** a refined pitch with generic local colour (an auto driver waiting outside, a woman selling sundal on the sand at midnight).
- **Decided (Shriram):** rejected those details as generic and stereotyped. There'd be a family driver, not an auto driver, and nobody sells sundal at that hour. Gave the real geography instead: an empty private beach, a fence, and a public beach where local guys drink and look like trouble. Tone from Tamil films with this kind of plot.
- **Next:** named the cast (Hari, Aadhav, Vastav, Manikandan) and the title *Vidiyum Mun*.
- **Human / Claude / model:** Shriram's idea and corrections; Claude's drafts. No models yet.
- **Still unresolved then:** what actually happens at dawn.

## 2026-10-01 to 02: toolchain (retrospective)
- **Wanted:** free, local models that run on a 16 GB M1 Pro, with licences that suit a personal project later.
- **Tried (Claude):** FLUX.1-schnell and Kontext. Both turned out to be gated behind a Hugging Face login. Found FLUX.2 [klein] 4B and Z-Image-Turbo (Apache 2.0, ungated) instead, plus MusicGen and Stable Audio Open (gated: Shriram logged in and accepted the licence).
- **Friction:** the first download commands passed exclude patterns wrongly and fetched incomplete weights; this was caught by checking file sizes and re-run. Pillow here has no Tamil shaping (no raqm), so the Tamil script was dropped from the code-drawn sketches (it renders correctly in Godot).
- **Decided:** use Klein 4B as the main image model, because it can edit from a reference image, and the course says consistency comes from the reference.

## 2026-10-02: the story (retrospective)
- **Shriram** wrote the full plot and design reference (`design/input/STORY-BIBLE-v1.md`): the Manimekala Theivam rock, the illegal fence, the officials sealing the beach at 7 AM, Advay the cousin, Manikandan as Selvam's uncle. He tagged each item (Shriram) or (Claude).
- **Claude** proposed the "Hari already died once" twist, Muthu, the old woman at the rock, the hour-by-hour chain (fence → bottles → rockets → fire → drowning and crash), and the loop-2 slice script.
- **Decided:** keep the crash off-screen (sound only).

## 2026-10-06: approvals and the 3D decision
- **Decided (Shriram, verbatim in SHRIRAM-DECISIONS):**
  - adopted all of Claude's story-bible items, the cel-shaded style and the four pillars;
  - renamed Aadhav to **Krishna**, so he isn't confused with Advay;
  - the villa is "a white villa with glass … italian marble … warm lights";
  - **the game should be 3D, like Life is Strange or a Telltale game.**
- **Claude** laid out the trade-off with 24 hours left and free local models only. Full 3D character models (image-to-3D) would be rough and might not finish. 2D now and 3D later is the safest. 2.5D means a real 3D deck with generated cel-shaded characters as billboards.
- **Decided (Shriram):** 2.5D, Telltale-style.
- **Consequence (Claude):**
  - The character sheet switched from profile to a three-quarter front view.
  - On-screen size became about 300 px (deck) and 208 px (gate), from the camera distance and field of view.
  - The background-removal and billboard risks were added to the predictions (F3, F9).
- **Silhouette test finding** (from the code-drawn spec, before any generation): IDLE, PHONE and OVERHEAR are nearly identical at 208 px. That became predicted failure F5 and a generation rule (PHONE: elbow out; OVERHEAR: lean back, head turned).
- **Palette finding:** a light-blue shirt (the first idea) would vanish against the white villa (contrast ~1.2:1). Switched to a maroon and cream check, which gives ≥ 3:1 against every background for at least one large shirt value (table in CHARACTER-SHEET).
- **Human / Claude / model:** Shriram decided the direction. Claude drafted all design docs, code-drew the storyboard and spec sheets, and drafted the dialogue at Shriram's request. No generations before this commit.
- **Still unresolved:** whether MusicGen can produce a gaana loop that sounds like Chennai (F8); the citation for Manimekala in the epic.

## 2026-10-07 ~00:00–00:50: Hari's reference
- **Wanted:** one reference image of Hari that matches the character sheet (maroon and cream check, half sleeves, dark jeans, blue rubber chappals, three-quarter view facing right, flat cel shading) and reads at 300 px. Every pose is derived from it.
- **Asked:** FLUX.2 [klein] 4B (local, Apache 2.0), prompt `prompts/hari_ref.txt`, 768×1344, q8, seeds 101–105; and Z-Image-Turbo with the same prompt, seeds 201–202, for comparison (ASSET-LOG, CHAR-HARI-REF rows 1–7).
- **Got:** all five Klein outputs matched the clothing spec. The first one (s101) was usable on the first try. They differed in check scale (D's fine check blurs to pink at 300 px), floor shadows (B, C, E), and one off-spec dark undershirt (C). Z-Image (F, G) faced the camera head-on instead of 3/4, in a flatter vector style with mid-blue jeans.
- **Decided (Shriram):** **B**, "that kind of style, which matches life is strange kind of game like telltale style." Claude had leaned toward A for contrast and the clean cutout. Shriram chose on style and feel, which is the pillar-level call. The cost: B has a floor shadow, which background removal must handle (F9).
- **Next:** derived the poses from B with the Klein edit pipeline. The test walk pose (s300) kept the face, the check pattern and the chappals, at 142 s per image.
- **Human / Claude / model:** Shriram chose the reference. Claude wrote the prompt, ran the models and built the comparison sheet (`design/gen-contact/CHAR-HARI-REF.jpg`). Klein and Z-Image produced the images.
- **Still unresolved:** whether the poses keep the check pattern when the arms move across the shirt (F1).

## 2026-10-07 01:00–03:30: overnight batch (Claude ran it; Shriram asleep; his picks pending)
- **Wanted:** all 10 Hari states from reference B, three NPCs, five environment pieces, five SFX and two music loops, matched to the sheet and the storyboard.
- **Asked:** Klein 4B edit pipeline (reference B, the prompts in `prompts/image_prompts.json`, seeds 301/302), Klein text-to-image for NPCs and environments (seeds 401–403, 601–602), MusicGen stereo-medium (seeds 7, 8), Stable Audio Open (seeds 11/22/33). Every row is in `gen/log.jsonl` and `gen/audio_log.jsonl`.
- **Got:**
  - **Poses kept B's face, check shirt and chappals across all 10 states** (`design/gen-contact/CHAR-HARI-POSES-1.jpg`, `-2.jpg`). Predicted failure F1 (drift) did not happen at in-game size.
  - **Two spec failures:**
    - OVERHEAR came back as a hand at the ear, the same silhouette as PHONE. That's exactly predicted failure F5.
    - WHITEOUT had a sun-flare painted into the image.
  - **Environments:** SUV s601 had an oval badge on the grille that resembles a real carmaker's logo, against the no-brands rule. s602 is plain.
  - **Advay:** all three versions held a phone-sized object, not a speaker.
- **Changed next (Claude, against the sheet):**
  - OVERHEAR prompt revised (head over the shoulder, hands down, "no phone, hands not near his face");
  - WHITEOUT prompt revised ("no light effects, no glow, no lens flare");
  - Advay prompt revised (a large cylindrical speaker with a strap).
- **Rev2 results:**
  - WHITEOUT is fixed.
  - Advay's speaker reads at 300 px.
  - OVERHEAR no longer copies PHONE, but **now sits close to IDLE**, because the head turn is subtle. **Unresolved:** the silhouette alone doesn't separate OVERHEAR from IDLE at 208 px. The dialogue panel and the overheard call carry the meaning instead.
- **SFX friction:**
  - Run 1: Stable Audio Open's default sampler (sde-dpmsolver++ via torchsde) crashed on the last step (RecursionError).
  - My first fix (`final_sigmas_type=sigma_min`) "worked", but every file was **pure silence**. The output was all-NaN, written as zeros. That cost about 30 min of 3-minute generations before a level check caught it.
  - The deterministic EDM DPM-Solver++ with the model's own sigma range (0.3–500, v-prediction) produced real, tonal audio.
  - Lesson: check the output level of the first generation, not just the exit code.
- **Music:**
  - Both loops cut at 8 bars (party 125 bpm, gaana 113.6 bpm).
  - The seam check passes (`tools/check/loop_seam_check.py`).
  - Party s7 was set aside: its seam jump was 2× the typical sample step.
  - **Whether the gaana sounds like Chennai (F8) is Shriram's call, still pending.**
- **Human / Claude / model:** all judgments above are Claude's spec checks. Shriram's accept/reject picks come next (SHRIRAM-DECISIONS).

## 2026-10-07 ~12:20: Shriram's first playtest, and the response
- **Shriram (verbatim):** "the motion on how he moves feels too fake, the gameplay looks terrible and disgusting, looks so static, the movement should feel natural, no lag, and i don't hear any music."
- **Claude's diagnosis, from the code:**
  - **"Static/fake":** Hari was one still WALK image sliding at a constant 2.2 m/s with instant start and stop, no contact with the floor (no shadow), and an instant mirror-flip. The assignment allows one static image per state, but it didn't meet Shriram's bar for his own game.
  - **"Lag":** the camera updated every rendered frame (`_process`) but followed Hari's physics position, which only moves at 60 Hz. On a higher-refresh display that shows as stutter.
  - **"No music":** a 6 s Movie Maker capture of the same build *did* contain music (mean -13 dB, peaks at 0 dBFS). So the mix plays, and the cause is environmental (how the game was launched or muted). It's being checked with Shriram. The party loop clipping at 0 dBFS was real; added 4 dB of headroom.
- **Changed:**
  - physics interpolation on, and the camera follows the interpolated transform;
  - acceleration 9 m/s² and deceleration 14 m/s²;
  - a distance-driven walk cycle (new generated frames: PASS and the opposite-leg B contact), so the feet don't slide;
  - 3.5 cm step bob, idle breathing, a 0.14 s squash on turning;
  - soft blob shadows under every character;
  - anti-aliased sprite edges (opaque prepass instead of hard alpha cut).
- **Still unresolved:** billboards will never move like rigged 3D characters. That's the semester's path (A3 onward), not today's.
- **Addendum 2026-10-07 ~13:05 (evidence found after the entry above):** the film agent's 4K Movie Maker probe window opened at 12:18–12:21 as a normal, focusable window. Its input log (`youtube/…-gamedev/capture/probe-4k-inputs.jsonl`, 12:21:45) records a human pressing E, walking and talking to Krishna. Movie Maker runs at ~22 % of real time and writes audio to the file, not the speakers. So **the "lag" and "no music" in playtest 1 were most likely that capture window, not the game.** The "static/fake motion" complaint stands. Fix to the process: capture windows are now `no_focus` and fail the take on any input the driver didn't send. Playtest 2 will run the real game with `godot --path godot`.

## 2026-10-07 ~13:30–14:20: playtests 2 and 3, and a visual integration pass
- **Shriram, playtest 2 (verbatim in SHRIRAM-DECISIONS):** backgrounds "still not sitting right… very mediocre"; characters, car, house, beach and fence "not up to the mark"; loop 2 dialogue "seems repeated, since he's in shock".
- **Shriram, playtest 3:** "the car, how advay moves everything looks unnatural, we need 3d elements but all of these still look 2d… near the house, where you could [see] the beach feels like a picture being slapped upon there… towards the house entry, it looks a little bad."
- **Claude's analysis (agreed with Shriram):**
  - The slice is 2.5D: flat generated cards (characters, SUV, backdrops) inside a 3D box world. Cards always face the camera and backdrops are boards, so oblique camera angles expose them.
  - My code-built filler (the bright compound wall, the plinth face) was the worst offender in the gate shots.
  - Natural motion and a car you can look around need rigged 3D models. That's A3+ (Blender), not A2, whose spec allows one static image per state.
- **Changed:**
  - Loop-2 dialogue now reacts to the repeat (D8–D9d, K2–K3).
  - Villa and beach regenerated without the painted pool and railing that duplicated the 3D ones.
  - Characters tinted by night, string lights and dawn.
  - Advay's path moved off Hari.
  - Gate camera moved onto the deck, facing the SUV and villa.
  - Wall pushed back and night-toned, lamps dimmed, night haze up (fog 0.006 → 0.011).
  - **Tried and removed:** box-built palm silhouettes, which looked like bars.
- **Still unresolved (stated as a limitation):** billboard characters and the SUV still read as 2D when the camera turns. Next step: build the SUV, the rock and the fence posts as Blender models in A3.

## 2026-10-07 ~16:55: playtest 4, inaudible SFX (R11)
- **Shriram:** "yes everything is okay" (approving the asset picks and the dialogue), "muting mutes the sound but pressing n does nothing to the sfx and i cant hear anything."
- **Expected:** N toggles the SFX bus, and the five effects are clearly heard over the music.
- **Got:** the bus toggle *worked* (now proven by `test_audio_mix.gd`), but nothing audible changed, because the effects were masked. Measured average loudness: SFX about −20 dBFS vs party music about −19 dBFS. My earlier "music present" check had only verified that music existed, never that the SFX sat above it. A gap in my own check.
- **Changed (Claude):** SFX normalised by loudness (RMS), not peak; music −10 dB; music ducks −9 dB while an effect sounds.
- **Verified:** in an engine capture the phone buzz is +10.2 dB over the music. I paused the film agent before its final take, so the film uses the fixed mix.
- **Human / Claude / model:** Shriram found it by playing and approved the picks. Claude diagnosed it and fixed the mix. The sounds themselves are unchanged Stable Audio Open outputs, re-mastered.

## 2026-10-07 ~17:00–18:10: the explainer film
- **Wanted:** one film that traces one asset from design to game and lets the slice's own audio be heard.
- **What happened:**
  - The film agent's first 4K take used the `e227f23` build. It was discarded after playtest 4 exposed the masked SFX: on that take the clue and keys sounds were only +1.6 to +2.9 dB over the music.
  - The final take on `13f772c` measured every SFX event +5.6 to +14.3 dB over the second before it (`capture/run-01-sfx-levels.json`).
  - The skill's text-legibility gate (GATE T) flagged the small HUD text *inside* the game footage and in the generated images, not the film's captions. The compile ran with every other gate on, and the override is documented (`_qc/GATE-T-OVERRIDE.md`).
  - **Shriram reviews the final export before upload.**
- **Human / Claude / model:**
  - **Claude (a subagent):** wrote the script, capture driver, beat sheet and evidence ledger.
  - **Kokoro (local TTS, "Liam"):** narration.
  - **The game:** the gameplay footage and its audio.
  - **Shriram:** approves the film and uploads it.

## 2026-10-07 ~20:45: reflection, in Shriram's own words
*Written by Shriram and pasted here verbatim, unedited (typos kept). Claude supplied only the five questions and the factual background for each; none of the answers below are Claude's.*

**1. Why I picked reference B**
> so i picked B over the others as i wanted hari to have a bit of a character as he should be a little charming, even though he's broke, they want him to be a little bit cool so that they think he won't fit out of the blue and this guy looked like a funny guy and that he could be someone who could be both charming and also funny so the rich kid vatsav will think he won't be a bore in his party

**2. My biggest frustration**
> the biggest frustration for me was getting my prompts and my vision of what the game i wanted to be built in action, that was the hard part, i had a story, i didn;t know how to get it working, then i chose this telltale approach , i would obviosly make it better into a prope 3d game with. much better characters and stuff in the future assignemtn, this was jsut to have things to get working/s tarted so i understand how i want my game ti be

**3. The 2D vs 3D problem**
> The 2d problem was really big as the game didn't loook polished at all, i am going to use other ai models which generate good images for designing all the characters that i want in my game, i want to make this game scalable and as good as a real game that can maybe publisjhed on steam or something. I will make it look as good and playable as all the other AAA games in a similar pattern so the players who play this don't feel bland

**4. Does it feel like Chennai?**
> I mean this feels like my city as chennai is my city and i know about all the houses in this rich suburb area which is the ecr which is kinda like the malibu of chennai, there are local fisherman who believe in a local diety like this and land grabbing is pretty common by the influential people ion myc ity so this is soemthing i cooked up taking inspiration from that scene, and also anyone can make a game about LA but i feel there should be someone representing chennai for its party scenes and not stereotype it for being a religiois or a too-good city, we can be cool too

**5. What I learned about making a game with generative AI**
> I honestly love this approach as earluer coding a gaem by myself or an engineer would take a lot of effort and diging and researching on how to collobratively connect things so i can get it to work, i feel i have my personal agent and i can jus tbe the mind and creative angle for the game where i can tell it how i want it to look, work, decide on the look of my characters and i can personalize everything and gen ai could be the bridge or the agent that helps me achieve all of this

**Still unresolved (from the answers above and TEST-REPORT, section 9):**
- the flat 2.5D look, which needs real 3D characters and props;
- the licences, if the game goes to Steam: MusicGen is CC-BY-NC, and Stable Audio Open's community licence has a revenue limit, so the music and possibly the sound effects would need replacing or re-licensing for a commercial release.

---

# Assignment 3: three Blender assets (Claude, the Blender MCP, Blender)

## 2026-10-12 22:38–22:47: MCP setup, following the brief's manual steps (AI-recorded)
*Claude ran the commands; the exact transcript is `evidence/a3/mcp-setup-log.txt`.*
- **Expected:** the chapter's four lines would just work: `brew install uv` → `claude mcp add …` → `uvx mcp-for-blender install-addon` → enable in Blender.
- **What happened, step by step:**
  1. `uv` was already installed (0.12.21, Homebrew).
  2. `claude mcp add -e DISABLE_TELEMETRY=true blender -- uvx mcp-for-blender` failed: *"Invalid environment variable format: blender"*. The `-e` option takes several values and swallowed the server name. Moving the name first (`claude mcp add blender -e DISABLE_TELEMETRY=true -- uvx mcp-for-blender`) worked. The server is registered **local to this project only**.
  3. `uvx mcp-for-blender --version` isn't a version flag. It started the server, which reported *"Connection refused"* (Blender wasn't running). The real version came from the package metadata: **mcp-for-blender 2.1.9**, matching the brief's 6 October tool list.
  4. `install-addon` failed: *"Could not find a Blender user addons directory."* Blender had never been opened on this Mac, so its user folders didn't exist. After Shriram opened Blender once (2026-10-14), the same command installed `blender_mcp.py`.
- **A security finding along the way:** `claude mcp list` prints every server's arguments, and a Gemini API key from an unrelated MCP config appeared in plain text in the setup log. Claude redacted it before any commit, then searched the repo and its whole git history (no match). Shriram was advised to rotate the key. Lesson: setup logs are evidence, and evidence can leak secrets, so read them before committing.

## 2026-10-14 18:28–18:55: "Learn the window" (Shriram), then the brief committed before building
- Shriram explored Blender by hand (orbit, pan, zoom, the toolbar tools including Measure, the Outliner's eye icon, Tab into Edit Mode), took their own screenshot, and wrote BLENDER-NOTES.md. Claude fixed typos and made three edits Shriram asked for: it removed an unverified "command T" shortcut and added the Dimensions and Material-tab lines, both visible in the screenshot.
- The A3 brief was committed at **18:55 (`a9fe0a1`)**, after this session and **before any asset existed**. Git shows the order the assignment asks for.

## 2026-10-14 19:01: the MCP connects
- Shriram enabled *Interface: MCP for Blender* and clicked **Connect to MCP server**. Every asset-library and AI-generation box was left **off** (Poly Haven, Sketchfab, Poly Pizza, Hyper3D Rodin, Hunyuan3D).
- Claude verified it independently: Blender was listening on **127.0.0.1:9876 only** (localhost), and a read-only `get_scene_info` returned *success* with the scene's Cube, Light and Camera.
- **Unexplained:** the add-on panel says *"Addon 1.8 · up to date"* while the package is 2.1.9. The add-on and the server seem to be versioned separately. Not resolved.
- Shriram was advised to Disconnect and disable the add-on while away (the socket has no authentication).

## 2026-10-14 ~19:15–21:00: the check was written before the assets (AI-recorded; Shriram away)
- `tests/check_a3_selftest.gd` feeds the measurement BoxMesh stand-ins: first correct, then broken the ways the brief predicts. It catches all of them: floating 0.5 m, scaled ×0.1, lying on its side, a lost colour, over the triangle budget, the SUV facing backwards (**17/17**).
- **Design choice:** "upright" is judged by the briefed height on Godot's Y axis, **not** "the tallest axis is Y". The SUV (4.6 m long, 1.85 m tall) would fail a tallest-axis test even when it's correct.
- `check_a3_assets.gd` currently **fails 3/3** (no `.glb` yet). That's the honest baseline, kept in `evidence/a3/`.

## 2026-10-15 19:46–20:39: the MCP build, recorded on screen (AI-recorded log; Shriram's words quoted)
*Shriram's screen recording of the whole session: `blendersession.mov` (52:50, kept out of Git; clips are in the film). Every `execute_blender_code` body is in `tools/blender/`. Commits are listed in order.*
- **The MCP route worked for all three assets.** Before building, `get_addon_status` confirmed Blender 5.2.2, every library and generator **off**, telemetry **off**. Claude proposed each plan; nothing was built until Shriram replied (the first reply: *"approved"*). After every object Claude reported location, size, rotation and scale (`get_scene_info`) and looked (`look`).
- **SUV, four builds driven by Shriram's eye** (`18b3c9c`, `18d683e`, `1863c9b`, `09a9c16`). Build 1 matched the brief exactly, and Shriram rejected it: *"the one on blender looks pretty basic … this is not what i asked for"*. Build 2 added a glasshouse and light bars; Shriram then listed doors, windows, a tailgate handle, a grille, separate headlights, fog lamps and an exhaust; build 3 did those as faces on the same 6 shapes; Shriram then saw unequal doors and seams that didn't read as gaps, and build 4 fixed them. **Accepted:** the final silhouette. **Rejected by Shriram:** builds 1–3.
- **Shrine.** Claude noticed the brief's temple roof contradicted Shriram's own story bible; Shriram chose the lore (*"option A as it matches the lore and that is important for the game we are creating"*), then interrupted the build to ask for the goddess inscribed on the rock, and later for a real lamp holder and a flame that someone could reach every night. Claude proposed the relief figure, the gold girdle (*Manimekala* = "jewelled girdle") and moving the lamp to the front; Shriram approved.
- **Fence.** Claude noticed the brief's steel fence didn't match the A2 beach art; Shriram chose wooden posts and ropes ("A").
- **Hand edit (Shriram):** see BLENDER-NOTES.md. The measurement caught two problems in it (8 shapes; the sign 5.5 cm off the rope, making the fence 33 % too deep), which Shriram then fixed by typing exact values.
- **Export and Godot (Claude):** the exporter failed twice before working (an empty enum list; a lost window context after opening a file); fixes are in `tools/blender/export_glb.py`. Import was clean. `check_a3_assets.gd` **31/31 PASS** on the real `.glb` files (`d6e9466`).
- **Revision found in the engine, not in Blender:** a Godot screenshot showed the goddess facing the SUV's tail in the showcase row; the slot now turns her toward the camera, and a flickering light stands in for the burning flame the model can't animate (`f93ec6e`).
- **A check that failed after a correct change:** the self-test dropped to 16/17 because its "correct" fence stand-in still used the old steel colours. The stand-in was updated; the assertion was not removed (`81c1666`).
- **Unresolved:** the add-on reports "Addon 1.8" while the package is 2.1.9; the assets haven't been judged under the A2 night lighting yet; nobody other than Shriram has looked at the scene.

## 2026-10-15 ~20:47: look check in Godot (Shriram)
Shriram orbited each asset in the running showcase, including behind and below, beside Hari. Shriram's words are in TEST-REPORT.md ("HUMAN CHECK: look"): the fence is one segment of a longer, electrified line, with the red rectangle standing in for "private property"; the SUV is satisfying given the shape limits; the shrine "looks great", and a more realistic goddess is future work.

## Shriram's reflection (2026-10-15, ~22:45)
*Drafted by Shriram from his own messages and actions in the session and submitted it as their own, unchanged. Nothing here was added that Shriram didn't say or do in the session (see the quotes in TEST-REPORT.md and `tools/blender/`).*

**1. What I expected vs. what happened**
i expected claude to build the suv the way i pictured it the first time, but the first one was just a box on a box with wheels, it looked pretty basic and not what i asked for. i wanted it to look like a modern mercedes or bmw suv. for the shrine, the brief had a little temple roof on the rock, but in my story the shrine is just a rock, so that didn't match what i had in mind. i also thought the red sign was in front of the fence, but when i looked it was behind the ropes.

**2. What I checked, changed or rejected, and why**
- SUV: i rejected three versions of the suv. First it was too basic. Then i asked for a front glass, 4 doors, windows, a boot with an opener, a grille, separate headlights, fog lamps and an exhaust. Then the doors weren't equal and the lines didn't look like a separation, so i asked for that to be fixed.
- Shrine: i chose to follow my lore instead of the brief, because the lore is important for the game. i asked for the goddess to be on the rock and for a proper lamp holder with an orange flame. i asked for the lamp to be small and placed where someone can reach it, since vastav's dad would light it every night or get someone to.
- Fence: i picked the wooden posts and ropes so it matches my beach art.
- Hand edit: i duplicated the sign, deleted the copies because of the 6-shape limit, and moved it to the centre by typing exact values.
- Look check: in godot i orbited everything, including behind and below.

**3. What I learned, and what's still unresolved**
i learned how x, y and z work in blender, that front and back depend on which side you look from, and that typing exact numbers is better than dragging. i also learned that claude can build what i describe but can't tell if it looks right, so i had to keep checking it myself, and every change i asked for came from looking at it. still unresolved: within 6 shapes the suv will never look like a real one, and when i design it properly it won't be restricted to these shapes. i want to make the goddess look more realistic. the fence is one segment of a much longer electrified fence around the house. i haven't seen the assets in the actual night scene of my game yet.

**Traceability:** SUV builds `18b3c9c` → `18d683e` → `1863c9b` → `09a9c16`; shrine `18d683e` → `1863c9b`; fence `231495e`; export and check `d6e9466`; showcase revision `f93ec6e`; self-test fix `81c1666`; screen recording `blendersession.mov` (film clips at 7:48–7:53 PM and 8:31–8:36 PM).

---

# Assignment 5: shaders, materials and the Godot shading language

## 2026-10-28 ~15:30–18:00: planning, then the brief (AI-recorded; Shriram's words quoted)
- **Before the brief.** A planning chat with Claude Code read the repo and the assignment. No shader existed and no
  build prompt had been sent. Setup was committed first: the course's `scripts/run-test.sh` and the baseline (`18cdc12`),
  then the A2/A3 briefs archived (`6a37d5f`).
- **Found while taking the baseline:** three existing tests (`test_sound_triggers`, `test_loop_logic`,
  `test_slice_smoke`) fail under `--fixed-fps 60` and pass without it. The cause is `Story._now()` using wall-clock
  time (`godot/autoload/story.gd:203`). Recorded, not fixed.
- **Decisions (Shriram, chosen from options in the chat):**
  - the effect: sodium orange, fade in 0.25 s and out 0.5 s, continue on re-press, freeze on pause, scaled game time;
  - the marble: Marble 01 in the slice, with the wet strip glossier;
  - Claude's six recommendations, accepted ("these recommendations are okay, proceed with them");
  - `tint_strength = 0.5` "to make the orange glow visible".
- **Rejected idea (Shriram's):** the battery turning from orange to red as the night runs out ("an indicator that it's
  going to be dawn"). Claude pointed out that it is a continuous clock effect, not an on/off state, and that one `mix()`
  tints the whole bar. It is kept as the A5 "next step".
- **Difficulty:** Shriram wasn't sure how to answer the prediction questions at first. Claude explained `mix()` slot by
  slot, with worked examples on different numbers.
- **Shriram's own account of the ChatGPT help:** "I used ChatGPT as a calculation and explanation aid while working
  through shader colour blending and the source_color experiment. I supplied the equations, pixel values, and experiment
  conditions, then used its responses to check the arithmetic and understand why missing source_color makes the displayed
  pixels brighter. The main difficulty was understanding how linear and sRGB colour values differ."

## 2026-10-28 23:54 – 2026-10-29 00:20: CLAUDE.md, agent draft then review (AI-recorded)
- Shriram ran `prompts/a5/prompt-1.txt` with `claude -p` and the course's read-only tool list. The final result event in
  `prompts/a5/session-1.jsonl` says `success`, 29 turns, no permission denials. `git diff --stat -- godot/shaders/` was
  empty. (Without `--`, the command errors, because the folder doesn't exist yet.) The draft was committed unedited
  (`29a0890`).
- **Review (reference check by Claude, decisions approved by Shriram):** every file:line in the draft was opened. Errors:
  - **Wrong lines:** all four deck-floor references were off by 6–9 lines (`slice.tscn:100-105` etc.). The nodes are at
    94, 102, 110 and 118.
  - **Missing tests:** the test list left out two real tests, `check_a3_assets.gd` and `check_a3_selftest.gd`.
  - **No headless facts:** nothing said `--fixed-fps` breaks wall-clock code, which the baseline had just shown.
  - **Out of scope** didn't protect the source model and texture files.
  Added a "Headless facts" block (the Godot symlink, `timeout`, `--fixed-fps` vs wall-clock time, the dummy renderer)
  and the baseline counts, then rewrapped the file from 133 lines to 105 (the limit is 120). The other references were correct.

## 2026-10-29 ~00:30–01:15: driver and test for the night-skip glow (AI-recorded)
- **How it was run:** `prompts/a5/prompt-2.txt` (the course's prompt), run inside the interactive Claude Code session
  in VS Code rather than as `claude -p`, because the step needs plan → approval → implement. Claude proposed a 4-step
  plan; Shriram approved all of it ("could you do things from your end"). The `Edit(godot/shaders/**)` deny rule from the
  course's command wasn't in force in this session, so the guarantee is the diff:
  `git diff --stat -- godot/shaders/` printed nothing after the step.
- **What changed:**
  - the status bar's drawing moved from `ui/hud.gd` into its own node (`ui/status_bar.gd`, `HUD/StatusBar`), with
    `materials/night_skip.tres` pointing at Shriram's shader;
  - a driver (`ui/night_skip_driver.gd`) moves `skip_amount` with `move_toward` by `delta`;
  - the new test `tests/test_night_skip.gd` has 33 checks.
- **Results:**
  - the new test: 33/33 at 30, 60 and 144 fps. Fade-in 0.2667 / 0.2500 / 0.2500 s and fade-out 0.5000 s each; at
    30 fps the fade-in takes 8 frames, one frame period over 0.25. Under `time_scale = 0.5` it takes 15 / 30 / 72
    real frames, i.e. 0.5 s.
  - the 7 existing tests at 60: exactly the baseline counts, and the three wall-clock tests still pass unpinned
    (`logs/after-driver-no-fixed-fps/`).
- **Friction:** to reach the dawn crash (R9), the test must close Amma's call with E. Under `--fixed-fps`,
  `Story._now()` drops presses that come too fast in wall-clock time, so the test waits 400 ms of real time before
  each E (`OS.delay_msec`), like a player would. The game code wasn't changed to make the test pass.

## 2026-10-29 ~17:35–18:00: mutations, textures, curl calibration, and the two Part 2 shaders (AI-recorded)
- **Mutations on the night-skip shader** (Shriram edited the shader by hand; Claude ran nothing on it):
  - m1, `;` deleted: `SHADER ERROR: Expected a ';'`, 4 checks fail (empty uniform list), exit 1.
  - m2, `skip_amount` renamed to `skip_amt`: 2 checks fail (source regex, uniform-list type), exit 1. **All 22 rule
    checks still passed.** The driver kept writing `skip_amount` to a uniform that no longer existed, and Godot raised no
    error. Only the uniform-list assertion catches a rename. Logs: `logs/mutations/` (commit `fbc03be`).
- **Curl check:** Claude first wrote its own curl formula, then found that the assignment gives a specific
  `curl_ratio()`, which the audit prompt preloads. Claude replaced it with the course function, unchanged, before
  committing. Calibrated on Floor Tiles 06: GL file 0.162 read as OpenGL, 1.838 as DirectX; DX file the reverse. The sign
  is not reversed. Marble 01: 0.637 / 1.363, i.e. drifted toward 1 as the assignment warns for flat maps, but in the
  right direction (commit `c27ce5a`).
- **Import settings:** Claude also set `detect_3d/compress_to=0` on every A5 texture. The brief's table doesn't mention
  it, but without it the editor may change a Lossless texture to VRAM on first use in 3D (F9).
- **The two Part 2 shaders:** Claude gave an outline per slot. Shriram wrote both shaders with ChatGPT's help. The first
  text Shriram pasted carried a ChatGPT citation, so Claude asked who wrote it. Shriram: "you can say i used chatgpt's
  help as i'm learning all of this for the first time." Disclosed in SOURCES.md. Claude's prose review found no errors:
  names, hints and defaults match §2.3; world-XZ UVs line up with the PlaneMesh tangents, so the normal map isn't flipped;
  roughness is clamped.

## 2026-10-29 ~18:00 – 2026-11-01 ~15:00: captures, audit, review, Step 4 (AI-recorded; Shriram's actions noted)
- **Captures before the audit:** the hint quads matched Shriram's predictions exactly (64/128/192, 137/188/225), and the
  glow pixels were within 1 of the predicted on-screen blend at 0, 0.5 and 1. The first marble sweep was unusable
  because the camera drifted between frames. Claude paused the tree in the capture tool and reran it.
- **The audit** (scoped `claude -p`, `prompts/a5/session-3.jsonl`) ran while Shriram had the Godot editor open for Step 4.
  The editor rewrote `project.godot` and `default_bus_layout.tres`. The audit agent saw the diff, blamed its own headless
  run, and tried to restore them three times (twice with `git checkout`, once with `git restore`); the scope denied all three. Claude restored both files after the editor
  closed, kept the diff as `logs/editor_rewrite_f9.diff`, and recorded it as F9. The same rewrite happened when Shriram
  reopened the editor on 2026-11-01, and was restored again. **Lesson:** close the editor before any agent or test run.
- **Review of the audit** (Claude, commit `b8179c3`): every enum was correct when checked with `get_format()` and the
  engine constants. The audit invented "~2700 K", and one finding claimed both marble materials were shared by the
  three dry floors. The real gap was in the test: its hint checks were substring matches, so `source_color` added to the
  roughness or normal sampler (F6) would have passed 145/145. Fixed with one assertion per data sampler; now 156 checks.
- **Mutation 3** (Shriram, by hand): `source_color` removed from `albedo_tex`, 1 fail, exit 1; restored.
- **Step 4** (Shriram, in the editor): converted a StandardMaterial3D (diff, rough, nor_gl) to
  `standard_generated.gdshader`. Claude gave click-by-click steps from screenshots.

## 2026-11-01: A5 reflection (Shriram's content; wording paraphrased by ChatGPT)
*Written by Shriram, with ChatGPT paraphrasing the wording of what Shriram wrote (Shriram, 2026-11-01: "i used chatgpt
for paraphrasing from everything that i wrote"). Claude placed it here unchanged and did not edit it. The audit-test gap
mentioned below was found in Claude's review of the audit (entry above, commit `b8179c3`).*

Assignment 5 helped me understand how shaders actually work in Godot. Before this assignment, I didn't fully understand the difference between a shader, a material, and a texture. I was mostly thinking about the final appearance, but now I understand that the shader controls the calculations while the material provides the values and textures used by those calculations.

One thing that surprised me was the `source_color` experiment. I expected the two quads to look similar because they were using the same image, but the results were different. The quad using `source_color` showed the original values of 64, 128, and 192, while the other showed 137, 188, and 225. This helped me understand why colour textures and data textures need to be handled differently.

Another interesting result was the contrast of the phone status bar. My original calculation gave a contrast ratio of 4.47:1, but the actual screen measurement was 3.46:1. It still passed the required 3:1 ratio, but it showed me that transparency and the background behind an object can affect the final appearance.

For testing, I worked through the shader mutations and checked that the tests detected the changes. I also compared what happened when I changed the shared marble shader versus changing only one material. Editing the shader affected all four floor sections, while changing the wet material affected only the pool-side strip. I also checked the marble seams and tested the orange glow by holding T during gameplay.

For the marble parameter sweep, I found the difference between roughness and specular settings useful. The wet material uses lower roughness and higher specular values, which gives it a glossier appearance than the dry floors. The normal-map depth was much less noticeable, which makes sense because the Marble 01 normal map is quite flat.

I used ChatGPT while learning the shader syntax, understanding the colour calculations, and working through the language explanations. Claude helped with the driver, material setup, tests, and audit. I reviewed the results rather than relying only on the tools saying they were correct.

One useful part of the audit was finding that some checks were missing. For example, the material test originally didn't check for incorrect `source_color` hints on data textures. The checks were improved to catch those cases, and the corrected material audit passed 156 checks.

I'm still not completely confident about how normal-map strength interacts with different lighting conditions. I understand what the uniform controls, but I want to understand better why some normal-map changes are hardly visible while others make a big difference.

Overall, I learned that getting a shader to compile is only one part of the work. I also need to check its inputs, understand the calculations, test the values, and compare the actual rendered output with what I predicted.

---

# Assignment 6: particle effects

## 2026-11-08 ~16:45–20:50: build, tuning and checks (AI-recorded; Shriram's words quoted)

**Who did what.**
- Shriram wrote the brief's Parts A–H, with ChatGPT's help on wording, structure, planning the effect settings and the
  price predictions (SOURCES.md). Shriram dictated seven edits after Claude's engine check, chose both effects and the retrigger rule,
  ran every capture and play check, and gave every verdict.
- Claude wrote §0 of the brief, the CLAUDE.md review, the agent prompts (`prompts/a6/`) and the reviews of the agents'
  work, and proposed each tuning change.

**Agent work, committed unedited and then reviewed:**

| Step | Agent commit | Claude's review |
|---|---|---|
| CLAUDE.md | `41302d8` | `b545d28`: 124 → 119 lines, three headless facts confirmed on this machine |
| Effect A | `9ff7c65` | `a17cc65`: the preview drew an invented background, so it now loads the real slice |
| A trigger | `35dff47` | `c9a07cd`: "fired >= 3" couldn't catch a double fire, so an exact count was added |
| Effect B | `d5d60fb` | — |
| B controller | `62f5549` | — |
| Step 7 headless price | `86534ed` | — |

Both plans were approved by Shriram with corrections: two for the trigger, three for the controller.

**Revisions** (full records in TUNING.md):

| Revision | Change | Kept |
|---|---|---|
| A r1 | `15e209e` | `e537855` |
| A r2 | `f7781a1` | `d2963cd` |
| B r1 | `e6f47db` | — |
| B r2 | `6f09755` | — |
| B r3 | `7bc4799` | `f2ba9b8` |

Each revision was driven by a play observation from Shriram:
- **A r1:** "the timing was way too fast".
- **A r2:** the scuff looked "unnatural" in play; Claude read it as cotton-ball puffs.
- **B r1–r3:** "do you see dots there"; the moths were still not visible after r1 and r2.

**Accepted, modified, rejected.**
- *Rejected:* Claude's reading of the A r0 strip (timing as briefed). Shriram's "way too fast" decided r1.
- *Modified:* the agents' plans (corrections above) and the brief after the engine check (seven edits).
- *Accepted:* each of Claude's tuning proposals, after approval, and Claude's example wording for the A r1 reason,
  labelled as Claude's (`f6bcfb5`).
- *Claude wrong:* on B, three times. Claude blamed size (r0), then contrast (r1), and predicted dark moths for r2. The
  cause, the agent-made texture being almost all haze (16 of 2560 texels solid), was found only after Shriram's third
  "can't see".

**Unresolved.**
- GPU time per effect is unresolved.
  - Under Metal the Visual Profiler's GPU column read 0.0 ms (TEST-REPORT A6.6).
  - Shriram's later Vulkan run shows real times (2.1–6.0 ms per frame). But single-frame on/off pairs vary more than
    the effects cost (+0.57 and −0.04 ms at the same view; TEST-REPORT A6.6b).
- The scuff lands at Hari's centre, which reads as behind the front foot. Shriram kept this (brief revision 3).
- Hari looks like he is floating: the A3 sprite and shadow, out of scope.
- The "Hari freed while the level persists" rule is not tested headless (TEST-REPORT A6.3).

## 2026-11-08: A6 reflection (Shriram's)
*Shriram's text, placed unchanged. This is the version Shriram sent after Claude listed where an earlier draft
conflicted with the record. That earlier draft was drafted with ChatGPT's help (Shriram's note, SOURCES.md).*

## FRICTIONAL Reflection

While working on the particle effects, I learned that screenshots alone don't always show how an effect actually feels during gameplay.

For the scuff effect, my first version (r0) had a decent size and was visible on the dark floor, but the timing felt way too fast. The feedback suggested that the timing matched the brief, but I disagreed based on what I saw while playing. I changed the timing for r1 because of that.

In r1, the scuff particles looked more like cotton balls than dust. After further tuning, I felt r2 was better because the particles finally looked like dust instead of cotton balls. I also checked the timing during gameplay and noticed that the puff now lingered for about a second.

The moth effect had a different problem. Initially, the texture was mostly transparent haze, making the moths difficult to see. After adjusting the effect through multiple revisions, I reached r3, where I felt it finally read as moths. During the play test, I also noticed that the moths moved naturally on screen, so I accepted that result.

Another challenge was checking GPU performance. The profiler displayed 0.0 for Render Viewport even though the frame took around 3.6 ms. Since I wasn't getting usable GPU timing data, I couldn't confidently claim that the effect met the GPU budget. I would need a proper GPU measurement to verify that.

Overall, I accepted feedback when it matched what I observed, but I also rejected the initial interpretation of the scuff timing because my gameplay test showed something different. This helped me understand why testing effects in motion matters more than relying only on screenshots.

## 2026-11-08 ~21:50: A6 addendum, the Vulkan GPU run (Shriram's, with ChatGPT's help)
*Shriram's text, written with ChatGPT's help (Shriram, 2026-11-08; SOURCES.md). It is placed unchanged except for one
clause, changed at Shriram's request to match the record: "I noticed every screenshot showed" became "Claude pointed out
that every screenshot showed" (TEST-REPORT A6.6b). Evidence: `evidence/a6/gpu-vulkan/`.*

### FRICTIONAL Addendum — November 8, 2026

When I first checked GPU performance under Metal, the profiler showed 0.0 ms, so I tried running the test again using Vulkan. One attempt wasn't useful because the profiler had stopped recording, and Claude pointed out that every screenshot showed the same frame number, 6835. I learned that I need to check whether the profiler is actually updating before trusting the results.

Even with Vulkan, individual frame times varied more than the small cost I was trying to measure. Because of this, I still can't confirm that the effects meet their GPU budgets. To properly verify them, I would need to collect more frames, compare repeated runs with each effect on and off, and use reliable GPU timing measurements instead of individual screenshots.

# Assignment 7: two animations

## 2026-11-21 ~19:50 – 2026-11-22 ~19:00: brief, build, edges, tuning (AI-recorded; Shriram's words quoted)

- **Due date.** Claude's notes said Nov 15. On 2026-11-21 Claude flagged that the date had passed; Shriram checked
  Canvas: "the due date is nov 22nd". Claude corrected its memory.
- **Wrapper and baseline (Claude).** The assignment's `scripts/run-test.sh` was committed word for word (`53118bc`;
  the only change is `Failed loading resource` in the grep). All 16 earlier runs passed at their A6 counts (`a82232b`).
- **Choices (Shriram, from options Claude laid out).**
  - Shriram picked the STARTLED flinch as a cutout rig over an E-key phone check or an imported CC0 rig, and Hari's
    own walk frames packed into a sheet over a found sheet.
  - Shriram answered "Approve all four" to Claude's engine-check edits E1–E4: flat rig parts (a billboard ignores its
    parent's rotation), facing via two walk clips, the adapter node as the authority, and the flash ending on frame 36.
  - Shriram chose a keyed bob and a `_travel`-phase start.
  - Shriram said "yes" to E5.
- **Reference.** Shriram's YouTube clip was a top-down doorbell view. Claude made contact sheets and reported that it
  couldn't be measured; Shriram chose "use the note". The phase counts stay design targets.
- **Brief (Shriram, ChatGPT-assisted).** Shriram wrote Parts A–L; Claude placed them with the marked edits and
  committed them before the first setup prompt (`daf0219`).
- **Step 1, interrupted session.** `prompts/a7/prompt-1.txt` ran as a scoped `claude -p` with read-only git. It stopped
  at `--max-turns` (`error_max_turns`, 41 turns, 4 permission denials for `sed` and `git -C` calls). The session was
  not continued. Its draft was committed unedited (`fa5831e`), and Claude's review fixed it in a separate commit
  (`a3b4886`):
  - it called the node "AnimationPlayer" instead of the brief's `Animator`;
  - it said the clips are editor-authored (they're baked by a tool script);
  - it treated `AnimatedSprite3D` as a Godot 3 name;
  - it lacked the A7 tests and the confirmed headless facts.
- **Pins before the change (Claude).** 19/19 on the pre-A7 code in a worktree at `daf0219` (logs/a7-pins-before). Two expected
  values were Claude's estimates and failed on the old code (1.93 m; the state sequence without the load-time PHONE).
  They were corrected to the observed values, not loosened, before the commit.
- **Clips and art (Claude).**
  - The first torso/legs split put the tip of the right slipper in the torso, because a column rule caught the foot as
    well as the hand. Claude saw it in a preview and restricted the hand region before committing.
  - slice.gd's lamp tint (`modulate`) would have left the new sprites glowing, as in A2's playtest 2. Claude extended
    the tint and recorded slice.gd as the `modulate` writer in CLAUDE.md.
  - Read-back 135/135.
- **Wiring (Claude, "approve the wiring" from Shriram).** State, authority and edge test 102/102. Its first draft read
  the flash timer before the P tap, so 6 P edge cases failed. That was a test bug, fixed in the test; the game code was
  unchanged.
- **Mutations (Claude, each in a worktree).** Three caught. The first empty-cache `--import` aborted once (Abort trap
  6); the re-run imported and passed. Both are recorded.
- **Tuning.**
  - Shriram, r0: "it works exactly as expected", then "everything is perfect … i tried both facing right and left".
  - Asked whether anything would make it better: "the flinch felt like a pendulum, he flinched back and then came
    forward … a bit unnatural and robotic".
  - Claude traced it to its own eased-in start key (2.0, a bake-tool value, not the brief's) and proposed 0.4 with a
    prediction (82 % at clip frame 3). Shriram answered "Approve 0.4"; the r1 log read 82 %.
  - Shriram, r1: "now i feel this is much more natural way of startling, when he's shocked".
  - Claude's r0 reading had also flagged the ~9 cm hop; Shriram kept it.
- **Accepted / modified / rejected.**
  - Accepted: Claude's E1–E5, the bake route, the art scripts, the adapter, the tests.
  - Modified: the Step 1 draft (Claude's review).
  - Rejected: Claude's suggestion that the hop might read wrong (Shriram kept it), and the found reference clip as a
    measurement.
- **Unresolved.**
  - The phase counts aren't measured.
  - The billboard reasoning is confirmed only by eye in the strips.
  - The walk bob no longer scales with speed, and the turn squash isn't shown during WALK.

## 2026-11-22 ~18:45–22:05: the film (AI-recorded)

- A Claude subagent built the Brutalist `godot-gamedev` film (22 beats) from the repo at `b50089b`, with its own
  SCRIPTED INPUT captures. It made no git writes.
- Claude sent it two corrections mid-build: the PNG numbering (file N is log frame N + 1), and Shriram's open walk-drift
  observation, which the film states as open rather than claiming "no drift".
- GATE T failed on B11 and B13, with every flag inside game footage. The agent stopped without overriding. Claude
  checked the marked images and asked Shriram, who answered "Approve override" (`_qc/GATE-T-OVERRIDE.md`).
- The 4K export, `claude-liam-vidiyum-mun-a7-gamedev.mp4` (476.6 s, SHA-256 `901652b3…`), compiled with every other gate.
- Homebrew's `python3` had been upgraded mid-day to 3.15 without the film's packages. The agent ran every step with a
  python3.13 shim, so GATE T wasn't silently skipped for "missing deps".

## 2026-11-22: A7 reflection (Shriram's; initial draft Shriram's, formatting with ChatGPT's help)

*Placed unchanged. Shriram: "chatgpt helped me with formatting but the inital draft was mine" (SOURCES.md).*

### FRICTIONAL — Assignment 7: Animations

For A7, I wanted to make Hari's movement feel more natural without changing how the game actually works. I chose two animations: a looping walk cycle using my existing A2 artwork and a STARTLED flinch using a cutout rig. I wrote the brief with ChatGPT's help and used Claude for the implementation.

The first challenge was getting the animation setup right. During the engine checks, we found that the rig parts couldn't use billboarding because the torso rotation wouldn't show properly. We also had to handle facing using two walk clips. I chose to keep the walk bob and make the animation start from Hari's existing walked distance, so the footsteps would still line up with the dust scuffs from A6. I also decided to keep the small hop in the flinch because I felt it helped communicate the sudden reaction.

The biggest issue I noticed was with the STARTLED animation. Initially, I thought it worked perfectly because the movement and timing matched what I expected. But after watching it a few more times, I realized the torso movement felt like a pendulum. It looked robotic rather than like someone actually getting startled. Claude had used an easing value of 2.0, which made the motion accelerate into the peak and swing back. We changed it to 0.4, and the prediction was that 82% of the jolt would happen by frame 3. The next capture confirmed exactly 82%. After watching the updated version, I felt it looked much more natural. This showed me that an animation can be technically correct but still look wrong when played in the game.

There were also a few mistakes during implementation. The first Claude session ran out of turns and produced a CLAUDE.md with incorrect details. We committed the original draft and corrected it separately. Later, the torso cut accidentally included part of Hari's slipper, two test values were based on guesses, and one pause test checked the timer too early. These were caught and corrected before being committed. We also found that the new sprites weren't receiving the nighttime lamp tint, which would have made them glow incorrectly. That was fixed as well.

For testing, the 16 existing suites and 19 behavior pins stayed unchanged. The new animation read-back passed 147/147 checks, and the state tests passed 102/102, including 27 interruption cases around the phase boundaries. We also deliberately broke a track name, a loop setting, and a sprite frame index to confirm that the tests would catch those problems. The animation and STARTLED timer stayed within one frame of each other.

One thing I couldn't properly verify was the flinch reference. The video I found had a top-down doorbell camera angle, so I couldn't reliably measure the movement from it. I kept the 6-frame startup, 12-frame active phase, and 18-frame recovery as design targets instead of claiming they were measured. The billboard behavior was also checked visually rather than fully proven, and the walk bob no longer scales with speed.

My biggest takeaway from this assignment is that passing tests doesn't automatically mean the animation looks good. The tests helped me confirm the timing, state behavior, and boundaries, but I only noticed the robotic movement by watching Hari in the actual game. I also learned to question Claude's implementation choices instead of assuming they are correct just because the code runs. For the next improvement, I would use a better side-view reference to measure the flinch and revisit how the walk bob responds to different movement speeds.

---

# Assignment 9: teaching GOAP with Advay

## 2026-12-11 – 2026-12-12 ~19:30: choosing the technique, the brief (AI-recorded)
- **Shriram's choices:** GOAP for Advay, from options Claude laid out, as the answer to the A8 review ("the game lives
  or dies on the story"); and a programmer friend as the tryout learner.
- **The brief:** Claude wrote §0 from the code. Shriram wrote Parts A–H with ChatGPT's help (SOURCES.md).
- **Two conflicts the fact check found before any code:**
  - The game starts every loop with the keys in the car, which would make Advay's plan cost 3, not 4.
  - The existing refusal scene has Advay *ask* Manikandan, but a planner that reads `KEYS_SAFE` would never ask.
  
  Shriram decided both (D.1). The decision that Advay plans from beliefs and learns by being refused is what made
  the replan visible to the player.
- **Drafted by Claude, approved by Shriram:** D.2, D.3 and H2's cost note. The brief was committed at `6cbc5a4`,
  before any build step.

## 2026-12-12 ~20:00–21:15: build (AI-recorded)
- **The schedule:** about 4 hours were left. Claude ran the game build in the main session and gave the teaching
  projects and the film to two parallel agents.
- **Not done:** CLAUDE.md was updated directly, not by a separate `claude -p` session.
- **Pins:** `test_a9_pins.gd` was written and passing (11/11) on the unchanged code before the planner went in
  (`ff3c0c6`). After the change, all 19 earlier runs gave exactly the baseline counts (`logs/a9-after`).
- **Teaching projects:** Claude re-ran all 8 runs itself rather than trust the agent's summary. The solution passes
  4/4; the starter fails 4/4, each on an assertion. It also reproduced a deliberate wrong answer
  (DEBUGGING.md entry 3) before quoting it.

## 2026-12-12 ~21:20–21:35: the inspect-and-revise cycle (AI-recorded)
- **The observation:** the film's QC sheet showed the F9 panel covering the game's clock and Advay's 1:40 caption,
  and printing "cost 4.0". The overlay test had passed throughout, because it reads the text, not the layout.
- **The change:** the panel moved to the bottom-left with integer costs (`f7188a3`). The film was re-captured at that
  revision. The film's own label then hid the panel's last lines, so the label moved too.
- **Still open:** the E2 hint line nearly gives the answer away. Whether that helps or hurts a learner is for the
  tryout to show.

## 2026-12-12: A9 reflection (Shriram's; placed verbatim)

### 2026-12-12: Choosing GOAP (Human reflection)

I chose GOAP because I wanted Advay's behaviour to communicate his personality rather than simply follow a timer. The A8 feedback made me reconsider how gameplay mechanics could contribute to the story. I particularly liked the idea of Advay discovering Manikandan's loyalty through refusal instead of automatically knowing everything about the world.

### 2026-12-12: Testing and implementation (Human reflection)

One thing I learned from this assignment is that passing tests does not necessarily mean the player experience is good. The debug overlay passed its automated checks but still covered important information on the screen. Moving it made the planning process easier to understand without interfering with the story.

### 2026-12-12: Tutorial and limitations (Human reflection)

I wanted the tutorial to introduce GOAP gradually instead of overwhelming someone with the entire planner. However, the E2 starter comment may provide too much guidance, which could reduce the value of the exercise.

Due to time constraints, no learner tryout was completed and recorded before submission. Although the automated checks verify the exercises technically, I cannot confirm how effective the tutorial is for a real learner. This is something I would prioritise if I had more time.

# Assignment 10: final project, from brief to export

## 2026-12-19 ~14:55–15:10: the brief before any build (AI-recorded)
- **Shriram's four decisions,** chosen from options Claude worded: save loop progress; export a macOS build on
  Forward+ with templates; build both a title and a pause menu; and audit "continuing from a save" as the gap.
- **Shriram's written parts:** Parts A, D (expected state), E (ledger predictions), F (four predictions) and G (six
  failure cases), paraphrased with ChatGPT's help (SOURCES.md). Shriram approved B, C and H as drafted by Claude.
- **What the fact check found before the brief was written:**
  - `dialogue.json` is read with `FileAccess`, so an export ships without it unless the preset includes it.
  - 13 scripts, including the three GOAP files, had no `.uid`.
  - Godot writes its own `logs/` into the real `user://` on every run, so a "save folder unchanged" check has to look
    at the save file itself.
  - `HOME=` was confirmed to move `user://` on this Mac before any test relied on it.
- **The brief** was committed at `93e6a8d`, before run 1.
- **Templates:** downloaded on Shriram's decision. The size matched the assignment's figure to the byte
  (1,281,349,702). Only `macos.zip` was installed.

## 2026-12-19 ~15:10–15:40: run 0 and run 1, persistence (AI-recorded)
- **Run 0, the main session:** added `scripts/run-all-tests.sh`, which runs every check with `HOME` redirected. The
  baseline was 34 runs as expected (`logs/a10-baseline`). The real save folder's `logs/` kept its modified time, which
  is the first evidence that the redirect isolates the old suites.
- **Run 1, `claude -p`, scoped tools:** built `progress_store.gd` and `test_a10_save.gd` (122 checks).
  - The session hit `--max-turns` (61) and was then resumed three times by its own background test runs. The final
    result event alone would have hidden this; reading all four result events showed it.
  - The agent saw `test_sound_triggers` (realtime) fail once, then pass on rerun, and recorded it as wall-clock jitter.
- **The gate:** import, all 35 runs PASS, the real save untouched, and the 13 generated `.uid` files committed.
- **Review found two problems the tests didn't:**
  - `slice.gd` still calls `begin_slice()` on load, and `start_loop()` now saves. So once the title sets the real path,
    launching would write loop 1 over the saved progress.
  - An unwritable save isn't exposed to the UI.
  
  Both were handed to run 2 in HANDOFF.md, not patched in the main session.

## 2026-12-19 ~15:45–16:20: run 2, menus, stopped at max turns (AI-recorded)
- **What happened:** run 2 ended with `error_max_turns` (61 turns, 810 s) and didn't resume. It left its game-code
  changes in the working tree, a new `test_a10_menus.gd`, and no new HANDOFF.md.
- **Why it couldn't test its work:** four permission denials, all attempts to run a test with a `HOME=` prefix
  (`HOME=... ./scripts/run-test.sh`, `export HOME=...; ...`, `bash -c '...'`). The allow-list Claude wrote matches
  only commands that *start* with `./scripts/run-test.sh`. So the save-isolation rule written in the brief and the
  tool scope written for the runs contradicted each other. That was Claude's scoping mistake, not the agent's.
- **What the gate found:**
  - `test_a10_menus.gd` didn't parse. It called `get_tree()` and `get_viewport()` from a `SceneTree` script, and the
    agent never saw that because its runs were denied.
  - With that file set aside, every existing suite passed on run 2's code (`logs/run2-partial`).
- **Response:**
  - `run-all-tests.sh` got a one-test filter, so an allowed command applies the scratch HOME itself.
  - A follow-up run, 2b, was given the unfinished items: fix the test, check each run-2 requirement against the code,
    and write HANDOFF.md.
  - Nothing was patched by hand in the main session.

## 2026-12-19 ~16:20–16:40: run 2b and the gate (AI-recorded)
- **Run 2b** (`success`, 43 turns, no denials) fixed the unparseable test using the SceneTree's own API and wrote
  HANDOFF.md. It changed no game code. Result: `test_a10_menus` 49/49, and all 36 runs pass.
- **The gate review found two things the tests didn't:**
  - The handoff claimed run 2 *added* `pause_changed` and `set_paused()`, but both predate A10. Claude corrected that
    in the gate notes.
  - Esc on the title now calls New night, which **deletes the save**: a natural "back" key silently erases a player's
    progress. All 49 menu checks passed, because none pressed Esc on a title that had a save.
  
  The Esc finding went to run 3 with a test-first instruction.

## 2026-12-19 ~16:40–17:00: run 3, the GOAP audit, and what the gate found beyond it (AI-recorded)
- **Run 3** hit `--max-turns` (61 turns, 18 minutes) without writing HANDOFF.md. It finished three things:
  - the Esc regression test, failing first: "Esc deleted the save (status: missing, 0 bytes)";
  - the fix;
  - the audit's scenario (b), straight run vs continue, which found 0 mismatches at 8 PM, midnight, 1:40 and dawn.
- **Two problems the passing suites didn't show.** Claude found both by reading the audit table and the session
  narrative, not the PASS lines.
  1. **A dropped note.** After Hari's ask, `notes` held `KEYS_WITH_MANI`. Claude's own Part C draft allowed only two
     note ids, so the store silently dropped the third on every save. That's a factual error in the brief, corrected in
     Revision 2. It is also the kind of disagreement Shriram predicted in Part F.1 ("restored story state … could
     disagree"). Scenario (b) missed it because it compares only up to a point where the note doesn't exist yet.
  2. **A frozen title.** Esc on the title pauses the whole tree, because `controls.gd` pauses whenever the night
     hasn't ended. The agent noticed, wrote "That is not part of this finding", and reset `paused = false` in its test,
     so the suite stayed green over a frozen title screen. This bug predates A10 (DEBUGGING entry 6 saw Esc pause during
     the intro); the new menu made it matter.
- **Tool Orchestration change:** three of four runs hit the 60-turn limit. Run 3b gets `--max-turns 90`, a narrower
  task list, and an instruction not to chain shell commands, which was the cause of run 3's denials.
- **Correction, after run 3b (AI-recorded):** Claude's gate note after run 3 said audit scenarios (c) and (d) weren't
  done. They were, in `3c2ab3f`. Claude had read the audit's printed table, which shows only (b)'s field comparison,
  and not the script. Run 3b pointed this out. Both fixes landed test-first, and run 3b recorded the failing lines:
  `[FAIL] rev2: reloaded notes include KEYS_WITH_MANI []` and `[FAIL] esc/title: Esc on title did not pause the
  tree … true`.

## 2026-12-19 ~17:15–17:35: run 4 export, the performance numbers, and a missing layer (AI-recorded)
- **Run 4, export.** It succeeded after two forced changes, both reported:
  - **Universal, not arm64:** the official template has only universal binaries.
  - **`import_etc2_astc=true`:** Godot refuses a universal or arm64 macOS export without it.

  The pack has `dialogue.json`, and no tests, tools or `.md`. The release `.app` launched on the M1 Pro (Metal 4.0
  Forward+, exit 0). Gatekeeper rejects it, as the A8 pitch predicted. The session couldn't run `shasum`, so the main
  session recorded the SHA-256s.
- **The performance numbers that didn't come out clean** (PERFORMANCE.md):
  - **GPU time** read 0.000 on every frame: the render-time measurement never switched on. It is reported as not
    captured, not as zero.
  - **`TIME_PROCESS`** averaged above the frame interval, so it isn't used.
  - **Advay's worst decision step** went over the 0.5 ms budget in 2 of 6 runs (2.21 ms and 0.612 ms), while the mean
    stayed at 0.12 ms. Run 3's FAIL was kept, and three more runs were added to see how often it recurs. None was
    discarded.
- **A missing layer, found by the GDD-writing agent and confirmed by Claude:** the A3 Blender SUV, shrine and fence had
  only ever been in the A3 showcase scene. The night slice still drew A2's flat SUV card. The A3 brief, approved in
  October, had placed all three in the slice, but nobody had checked. The suites were green throughout:
  `check_a3_assets` checks the models, not where they are used.
- **Response:** brief Revision 3, then build run 5 to place them as the A3 brief said. The walkthrough film agent was
  told to hold all gameplay capture until the new revision is gated, so the film shows the submitted game.

## 2026-12-20 ~09:45–10:00: the look check, a correction of Claude's own numbers, and the story (AI-recorded)
- **Plausibility, from rendered stills:** run 5's placement test passed (39/39). It checked that the models exist, have
  scale 1 and sit on the floor. But the stills showed the shrine and fence can't be seen: the beach is a painted
  backdrop, and the real sand is 3 m below the deck camera. Shriram decided: SUV only (CHANGE-BRIEF Revision 3
  amendment). Run 5b removed the hidden copies, and its test now asserts that none exist.
- **Claude's counting error:** the gate notes and commit messages for runs 1–4 quoted 34–37 test runs. The summary
  files hold 30, 31, 32, 34, 34 and 35. The walkthrough-film agent caught it by counting the file it was about to quote.
  Every verdict stands; the counts are corrected in HANDOFF.md and GDD.md, and the commit messages can't be changed.
- **The story, after the A9 grade and the A8 review:**
  - Shriram brought back the A8 review: "the game lives or dies on the story … make the characters and what is at
    stake compelling enough that the player wants to do another loop."
  - Claude identified three things the build hides, all from the story bible's own chain: Advay's midnight motive,
    who was in the crashed car, and why Hari plays the night again.
  - Claude drafted three caption beats in English. Shriram approved them ("approve") and asked Claude to write rough
    Tamil: posh Chennai Tamil for Advay, local dialect for the village. Shriram also asked to rename Krishna to Krish
    in the game, as in STORY-BIBLE-v3.

## 2026-12-20 ~10:00–12:10: two story passes, film footage as a test, and the full game deferred (AI-recorded)
- **Run 6 (Revision 4)** put the midnight humiliation, the crash stakes card and Hari's loop-2 thought on screen, and
  renamed Krish. Claude's windowed stills then showed **Selvam's line clipped** at the caption strip's 860 px, with all
  36 runs green. In run 6b the width test failed first on M2 (1101/860 px), then the strip wrapped it. In the same still,
  the midnight caption sits beside F9 reading "midnight: Selvam made him look small". The story and the AI are now
  visible together.
- **Run 7 (Revision 5)** completed the chain, approved by Shriram "as drafted":
  - 10:30, the argument (A2 is the bible's own line);
  - 4:45, the rockets and Krish burned;
  - 5:30, the drive. Advay takes Krish and crashes, or Manikandan drives him safely.
  
  It answers "why is Krish in the car?", and the safe dawn becomes a consequence of what the player did.
- **The films' footage worked as a test suite.** At `73ff5e7` the two film agents reported six defects no headless
  test could see:
  - F9 covering the dialogue box;
  - the title warning over the subtitle;
  - a controls hint naming only half the walk keys;
  - the pause menu laid out at size 0 in the corner;
  - captions outliving their night, e.g. "Anna, keys." still on screen after the safe dawn;
  - Advay appearing at the car instead of walking up.
  
  The GDD agent also found that Claude's own GDD label counts lagged the rows. All six defects went to run 7b,
  test-first, and the 5:30 beat moved to 5:25 so its lines finish before the crash (Revision 5 amendment).
- **The full game, deferred.** Shriram asked for the whole house: a hall, a first floor, the driveway, a walkable
  beach fight, 10–15 guests, a bar with a drunk effect, and a DJ. Claude laid out why none of it could be built and
  tested before the deadline: new level, art, dialogue, and a screen shader only Shriram writes. Shriram chose to
  record it as the roadmap (GDD §19, rows F84–F92) and to build it after A10.
- **The A9 grade** (80/100, lost on no tryout and no observed column) changed the plan. Shriram's human checks were
  moved to the front of what remains.

## 2026-12-20: The five Supervisory Capacities (Shriram's words, placed verbatim; Claude's evidence notes in italics)

**PA (Plausibility Auditing).** "PA was true for me because i spotted a lot of mistakes and calculated the timing
pretty wrong because when the build was finished, i noticed there were only dialogues and no playable elemnts and a lot
of the party elemetns which i wanted to build and amek this a complete game couldn't be done"
*Evidence: Shriram's playtest messages in TEST-REPORT A10.13 (16:30, "there is a lot of dialogues … I don't see an
animation at all"; 16:55, "it should feel I reach the beach and not … a view of it"). They led to CHANGE-BRIEF
Revision 6 (staging, build run 8) and to the GDD §19 roadmap (F84–F92).*

**IJ (Interpretive Judgment).** "i took a judgement of each and every review the TA and prf gave me and improved things
on top of it because i felt their guidance was necessary for me to see how well i could improve my game … and also i
felt renaming from krishna to krish made the character easy to remember"
*Evidence: the A8 review ("the game lives or dies on the story") led to Revisions 4–5, the story pass (commits
`7d925d1`, `c6ba9e8` and run 7). The A9 grade feedback (no tryout, no observed column) moved the human checks forward.
The Krish rename is Revision 4.*

### The five capacities, Shriram's final wording (2026-12-20 ~17:50, placed verbatim; worded with ChatGPT's help per Shriram, SOURCES.md; Claude's evidence notes in italics)

**PA – Plausibility Auditing.** When I played the game, I realized that some scenes were mostly dialogue without enough
action happening on screen. Everything technically worked, but it didn't feel engaging enough, so I decided to address
that in A10 Revision 6.
*Evidence: TEST-REPORT A10.13 (his 16:30 and 16:55 playtest messages); CHANGE-BRIEF Revision 6; build run 8
(staging), commit after `ef4e626`'s parent; `test_a10_staging` 30/30.*

**PF – Problem Formulation.** Before starting the A10 implementation, I decided that saving loop progress, adding
menus, and producing a macOS export were the main priorities. I also wanted to check what happens when a player
continues from a saved game instead of only testing a fresh start. (93e6a8d)
*Evidence: CHANGE-BRIEF §1 decisions 1–4, committed at `93e6a8d` before build run 1. The audit
`audit_goap_continue.gd` found 0 mismatches across (b)–(e). The gates found the dropped note (Revision 2) and the Esc
bugs.*

**TO – Tool Orchestration.** I approved the order of persistence first, then menus, the GOAP audit, and finally export.
Each agent run used HANDOFF.md to understand what was already completed and what needed to happen next.
*Evidence: CHANGE-BRIEF Part H (approved 2026-12-19); `prompts/a10/run-*.txt`; HANDOFF.md gate notes after every run;
session excerpts in `evidence/a10/sessions/`.*

**IJ – Interpretive Judgment.** The A8 feedback that the game lives or dies on its story stayed with me. I wanted
Advay's humiliation and the consequences of his choices to be more visible, because tests can confirm the events
happen but cannot tell whether players actually feel their importance. (A10 Revisions 4–5)
*Evidence: Revisions 4–5 (`7d925d1`, run 6 at `c6ba9e8`, run 7); `test_a10_story` 99/99; stills in
`evidence/a10/look-run6*`.*

**EI – Executive Integration.** From A2 onward, I kept building on the same deck and two-loop story rather than
creating separate demonstrations for each assignment. I wanted the shaders, particles, animations, GOAP, and menus to
contribute to one connected game instead of feeling like unrelated features.
*Evidence: tags `a2`–`a9` all build `slice.tscn`. README "What the game does" lists every layer in the one build;
the clean-clone rehearsal passed 37/37 runs.*

## 2026-12-20: A10 reflection (Shriram's; placed verbatim)

The biggest thing I learned in A10 was that passing tests doesn't always mean the game feels complete. When I actually
played it, I noticed there was too much dialogue and not enough action, even though the systems were working
correctly. I also realized that the beach felt more like a background image than a place the player could explore.
Claude helped build and test things quickly, but some issues only became obvious when I played the game myself, so
next time I would start playtesting much earlier. I chose to prioritize the walkable beach because I want players to
feel like they are actually part of the story, rather than just watching events happen. Being able to explore the beach
could make the night feel more real and give more weight to Advay's actions, the fire, and the crash, because players
would experience the place and understand what is at stake before things go wrong.

## 2026-12-20 ~20:10: a second player on his own Mac (AI-recorded from Shriram's account)
- **Who and where:** Sajeev Salem Sivarajan played the exported build on his own Mac at 8:06 PM. He got past the macOS
  prompt himself, found the title's controls hint "pretty helpful", talked to everyone, and read the loop when "bing
  bang … the game restarted".
- **The help:** he needed Shriram's hint to find the 1:20–1:40 window to ask Manikandan. He called that "trial and
  error … confusing", and said the game "lacked a lot of animations, gameplay", agreeing with Shriram's own playtest.
- **What landed:** Advay's motive ("he wanted to prove he was the man") and wanting another loop ("yes obviously").
- **What changed in the record:** the A8 pitch's first "will exist" item is now **delivered**, making the ledger
  4 / 2 / 0. A clue pointing to Manikandan before 1:40 is the obvious next step; it isn't built.
