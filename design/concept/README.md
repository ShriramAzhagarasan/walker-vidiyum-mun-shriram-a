# A10 concept art (AI-generated · proposed · not in the game)

Concept stills for the **roadmap** in GDD.md §19 (rows F84, F87, F88, F91), made on 2026-12-20 after Shriram asked
for an AI-generated "gameplay video" (declined, because it would misrepresent the build) and then chose
"Stage + concept art" (CHANGE-BRIEF Revision 6). **None of this is in the game.** They show what the design is meant to
become, and are always labelled as concept wherever they appear.

| File | Scene | Model, seed | Prompt and command |
|---|---|---|---|
| `a10-concept-fence-fight.png` | Midnight: Advay throws a bottle over the fence; the fishermen laugh (F87) | FLUX.2 [klein] 4B, seed 22, 1344×768, q8 | `gen/log.jsonl`, asset `CONCEPT-A10-FENCE-FIGHT` |
| `a10-concept-nets-fire.png` | 4:45: the nets catch fire; Krish is burned beating the flames (F87) | FLUX.2 [klein] 4B, seed 21 | `gen/log.jsonl`, asset `CONCEPT-A10-NETS-FIRE` |
| `a10-concept-hall-party.png` | The villa hall party: the DJ, the guests, the stairs to the first floor (F84, F88, F91) | FLUX.2 [klein] 4B, seed 22 | `gen/log.jsonl`, asset `CONCEPT-A10-HALL-PARTY` |

- **How they were made:** generated locally on the M1 Pro with mflux, through `tools/gen/gen_image.py`, which logs
  the exact prompt, seed and command. The model is Apache 2.0, as for the A2 art.
- **The rejected seeds** are in `gen/raw/`: fence 21, nets 22 (Krish smiling, the wrong mood) and hall 21.
- **Who chose them:** Claude picked these three; Shriram may swap them.
