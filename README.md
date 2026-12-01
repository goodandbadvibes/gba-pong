# Ponger

Pong at Game Boy Advance limits: 240x160, integer-scaled pixels, a small 15-bit palette,
a 3x5 pixel font and square-wave blips. Made with Godot 4.7.2.

**Play online:** https://goodandbadvibes.github.io/gba-pong/

**How a run works:** points win a *game* (first to 3), games win a *round* (best of 5; level 1
needs just one game win and level 2 is a best of 3), and
each round is one node on the map. A run starts straight in the first match; the map appears
after it. Win a round to pick an upgrade and move to the next
node; lose one and the run is over, except the first time in a run: then you are revived, pick
an upgrade, and replay that level. Every 2 levels the map stops at a **relic shop**. Every level brings a new named opponent in its own color (bosses in red). Whoever loses a round
sees their paddle explode. An arrow at each serve shows which way the ball will go. Opponents get faster
and aim better every level, gain one random upgrade per level after the first (their burn, slime and poison hit you too), and every 5th level is a boss. You earn gems as you go (2 per round cleared, 5 per boss, plus gem shards you collect) and
spend them on relics. Your best run and gems are saved, and a run can be suspended and continued.

**Controls:** Up / Down arrows (or a gamepad d-pad); Left / Right and Enter on the upgrade screen.
On a phone or tablet, swipe anywhere to move your paddle and tap to continue; on the upgrade screen
tap a card, then tap it again to take it. ON SCREEN BUTTONS in the debug menu adds hold-to-move
buttons.

**Upgrades** (last for the whole run, stack a few levels):

| Upgrade | Effect |
|---|---|
| FLAME BALL | balls you hit catch fire; a burning hit makes the CPU paddle shrink until the burn ends |
| SLIME BALL | balls you hit turn slimy; a slimy hit slows the CPU paddle until it wears off |
| MAGNET BALL | balls you hit pull in nearby power-ups and gem shards |
| LONG PADDLE | +15% paddle size per level |
| POWER HIT | balls you hit fly 12% faster per level |
| LUCKY FIND | more power-ups and gem shards, shards worth more |
| WINGMAN | every game starts with an extra paddle per level that patrols up and down in front of yours |
| VENOM BALL | balls you hit are poisonous; at 10 poison a poison patch appears on the foe's track and slows its paddle while it is over it |
| OVERCHARGE | every game starts with a booster, 2 seconds per level |
| BALL FACTORY | every game starts with a ball generator on your side: 2 balls, +1 per extra level |
| TURRET | a turret per level sits on your side and speeds up your balls that pass through its ring; foe balls passing through damage it; it rebuilds after a cooldown |

**Wingmen and turrets** have HP (2 hits by default); every ball they hit costs one. Wingmen
patrol on their own and send balls back like a paddle (each hit costs 1 HP); turrets stay put,
speed up their own side's balls (1.25x per pass) and lose 1 HP to each foe ball passing through. The WINGMAN and TURRET power-ups give either side a one-off wingman or turret.

**Relics** (shop, once per run each):

| Relic | Effect |
|---|---|
| HIVE MIND | balls your turrets speed up also get your flame, slime and venom |
| WING SYNC | your wingmen use your upgrades |
| VIRULENT | burn and slime last 50% longer and hit 50% harder |
| SPLITTER | each paddle hit has a chance to split off an extra ball |
| MOMENTUM | +6% paddle size and speed per game won in a row; losing a game resets it |
| THICK PLATING | your wingmen and turrets take one more hit |
| QUICK REPAIR | destroyed turrets rebuild twice as fast |
| SECOND WIND | once per run, a lost round does not end the run |
| BALL MILL | your ball generators fire twice as fast and their balls use your upgrades |
| GEM TITHE | +2 gems for every round cleared |

**HUD:** the rope along the very top; level (red on a boss level) and current game out of the
best-of on the left, the opponent's name in its color on the right; scores with games won beside
them, active effects with timers at the top, and both sides' upgrades along the
bottom (yours left, the opponent's right).

**Pause:** Esc, P or the II button in the top-left corner. Resume, sound on/off, view your relics,
open the debug menu,
suspend the run (continue it from the title), end the run and go to the main menu, or quit
(desktop only). Relics are also shown on the map.

**Music** is generated in code with GBA-style channels (two pulse waves, a 4-bit wave bass and
LFSR noise, 8-bit at 16 kHz). Every level starts with a low pulse and bass, and each game played adds a
layer (hats, arpeggio, lead); the tempo rises each level and again with every game. The map and upgrade screens have
their own calm track and the shop a bouncy one. The debug menu sets volume, base tempo, tempo per level, a fixed intensity and each layer
(OFF / AUTO / ON).

Winning a level plays a victory jingle and losing one a loss jingle.

**Power-ups** spawn mid-court and go to whoever touched the ball that collects them last (a freshly
served ball collects nothing). Gem shards only count for balls you hit. The **rope** (a line along the top of the HUD) burns
down over 30 seconds of a round; after that, power-ups come twice as often (both tunable).

| Icon color | Power-up | Effect |
|---|---|---|
| purple | POISON | 4 poison on the collector's foe |
| pale yellow | BOOSTER | for 6 seconds all the collector's modifiers work 1.5x as hard |
| white box | GENERATOR | a ball generator for the collector: launches 2 balls at the other side, one every 2.5 s |
| periwinkle | WINGMAN | a one-off extra paddle for the collector |
| gold | TURRET | a one-off turret for the collector |
| yellow | FAST BALL | that ball speeds up 35% |
| white | MULTI BALL | two extra balls split off it |
| green | BIG PADDLE | collector paddle 1.5x taller |
| red | SHRINK FOE | opponent paddle 0.6x as tall |
| purple | SLOW FOE | opponent paddle 0.6x as fast |

**Debug menu:** F1 or ` (backtick), or tap the top center of the screen (touch screens get a
tappable UP / DOWN / - / + / OK / CLOSE bar). It has every tunable value, including a power-up chance table that shows each
power-up's share (match length, opponent
difficulty per level, boss strength, power-up hitbox, upgrade timings and more), plus buttons to win
or lose the current round, add any upgrade, spawn power-ups or gems, and reset settings or saved
progress. Settings and progress are saved (in the browser for the web build).

## Editing content

Everything players see as content lives in plain text files in `content/`, each with notes at the
top explaining every field:

| File | What's in it |
|---|---|
| `content/powerups.cfg` | every power-up: name, color, icon, description and its effect numbers |
| `content/upgrades.cfg` | every upgrade: card name, max level, color, card text, icon and effect numbers |
| `content/relics.cfg` | every relic: name, price, color, card text, icon and effect numbers |
| `content/opponents.cfg` | opponent names and colors, boss names and the boss color |
| `content/music.cfg` | the game, map and shop tracks and the win/loss jingles |

Change a name, text, color, price, icon or number, save, and run the game (or export and deploy).
The `[section]` names are ids the code is wired to: rename the `name` line, not the section.
New sections don't add new items; new items need code. Tunable settings (speeds, timers, the
power-up chance table) are in the debug menu, with their defaults in `scripts/tuning.gd`.

## Play

Natively:

```
godot --path .
```

In the browser (after exporting):

```
node tools/export-web.mjs
npx http-server build/web -p 8139      # in PowerShell: npx.cmd http-server build/web -p 8139
```

Then open http://localhost:8139.

The Web export uses a trimmed engine (`export_templates/web_release_trimmed.zip`, about 4.4 MB
gzipped instead of 10 MB): 2D, GDScript and audio only, without deprecated APIs. If the game ever
needs something it leaves out, rebuild it with `tools/build-web-template.sh` (see the top of the
script) or remove `custom_template/release` from `export_presets.cfg` to use the stock engine.

Publish to GitHub Pages (after exporting). The title and pause screens show the build, so you can
check which version a browser is running:

```
node tools/deploy-pages.mjs
```

## Develop

```
godot --headless --path . -s res://test/test_rules.gd   # rule tests
godot --headless --path . -s res://test/qa_replay.gd    # seeded state trace (compare before/after a change)
SHOT_DIR=<folder> godot --path . -s res://test/qa_screens.gd --resolution 240x160   # screenshots of every screen
godot --headless --path . -s res://test/qa_music.gd     # hashes of every music loop and jingle
```

Game code: `scenes/main.gd` (court, rounds, power-ups, upgrades in play, debug menu),
`scripts/screens.gd` (title, map, upgrade, shop, run-over and pause screens), `scripts/run.gd` (run
progress, save, suspend), `scripts/upgrades.gd`, `scripts/relics.gd`, `scripts/music.gd`, `scripts/tuning.gd` (every tunable value),
`scripts/pixel_font.gd`, `scripts/palette.gd`, `scripts/ball.gd`.
