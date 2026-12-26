# UI

The game's interface as frames: an editor that draws it the way the game
does (from the game's FDF files and the map's), a scene where a player
picks units and buildings and the console answers, the frame tree, and the
code that reaches each frame. This repo is the map project (`wc3.bni`:
Warcraft III 1.26a under wc3-run, the jvm's frame natives); the editor and
the readers live in the toolchain's crates (`../wc3-rs`, `../fdf-rs`,
`../wc3-run`).

## At a glance

- **Status:** every step of the plan done (how the game reads FDF, the
  definitions, the live tree, the layout, the scene, the editor, picking
  in it, a map's own frames): VS Code draws an `.fdf` (Frames), and the
  game's console as the map's units have it with the frames the map's
  code makes (Console), without the game.
- **Run:** Test Map or Edit UI (the buttons in VS Code, on any file
  here), or `wc3 build --project .` (`build/scene.w3x`); wc3-run only
  (its VM and natives). `tests/consoles.sh <game> <out>` after `wc3 build
  --project tests`: hands off the mouse meanwhile, it's the game's.
- **Code:** `map/` (the map's files; `UI/Scene.fdf` the panel's frames),
  `src/scene.j` (the scene), `src/examples.j` (a function an example of
  reaching the game's frames), `src/panel.j` (their check boxes),
  `tests/` (the tour of the consoles, `moved/` the same with the frames
  moved by code; `tests/map` units of its own whose
  buttons want one place).
- **Reference for what a frame is:** the game itself. Game.dll 1.26a reads
  the FDF files (its own tokenizer and parser, `IFDFile.cpp`), builds the
  frames (`CFrame`, `CSimpleFrame`, `CLayoutFrame`) and lays them out;
  wc3-run runs its code alone (as `wc3-run ini` runs its `.txt` parser)
  and in a game (the live frame tree). What our readers give is checked
  against it, never against documentation.
- **Secondary references:** Tasyen's "The Big UI-Frame Tutorial" (Hive:
  Reforged's API and the frames' names; Hive refuses automated reading,
  so read in a browser), `../UjAPI-main` (its origin frames),
  `../Edemium` (a map whose UI is made with these natives).

## Rules

- **The game decides.** Every rule of reading and layout is found in
  Game.dll (decompiled, then run by wc3-run on test files) and written
  down here with the address it came from. Where Reforged differs, it's
  said, not guessed.
- **Text is the truth** (the toolchain's rule): the editor's changes are
  the map's text (its `.fdf`, `.toc` and code), shown live; nothing kept
  only in the editor.
- **Rust does the work, the page draws** (the World Editor's rule): a
  process reads the files and lays the frames out; the VS Code page
  draws what it's sent and sends input.
- **No names known by heart.** Frame types, statements and origin frames
  come from the game's tables (below), not lists typed in.

## Plan

1. **How the game reads FDF** (`wc3-run fdf <game> <file.fdf|.toc>`):
   Game.dll's loader run on a file, what it builds dumped (each frame
   definition: type, name, `INHERITS`, its statements' values) with the
   errors it writes to `FramedefErrors.log`. fdf-rs's reading checked on
   the game's 76 read files (done: the same) and on test files of each odd case (case,
   inheritance order, a missing parent, `WITHCHILDREN`, `IncludeFile`,
   repeated names, a string over a line, operators the tokenizer knows).
2. **Frame definitions as the game has them** (fdf-rs, a model over its
   syntax tree): inheritance resolved as the game resolves it, values
   typed by the game's statement table; the same as step 1's dump. Done
   (fdf-rs's `defs.rs`, its README, "definitions" and "layout").
3. **The live frame tree** (wc3-run's `src/game/inspector.rs`,
   `WC3RUN_INSPECT=<port>`; VS Code's Edit UI, the MCP's `ui_*`): a
   running game's frames (type, name, parent, rectangle, visibility,
   points, textures, a simple frame's regions, text, a sprite's model);
   points, size, visibility, text, textures and sprites' models changed
   in the game, the JASS and
   FDF of the changes; a frame selected in VS Code lit in wc3-run's
   layers view, one clicked there selected in VS Code, one dragged there
   moved or resized by its corners and sides. Done.
4. **Layout** (Rust): points and sizes to rectangles in the 0.8 × 0.6
   screen as `CLayoutFrame` does (its order, its cycles, a missing
   anchor), the same as step 3's tree for the same screen. Done (fdf-rs's
   `layout.rs`, checked by wc3-run's `tests/maps/fdf-layout.sh`).
5. **The scene** (this repo): a small 1.26a map, a few players' units, a
   hero, workers, buildings, so that picking each shows its console
   (portrait, info panel, command card, inventory, build menu); the code
   that reaches frames (`BlzGetOriginFrame`, `BlzGetFrameByName`,
   `BlzFrameSetPoint` ...) with what each line does. Tested in wc3-run.
   Done ("The scene" below).
6. **The editor** (wc3-rs extension, a page per project): the screen
   drawn from steps 2 and 4 (textures, text, models' portraits from the
   toolchain's readers) over the scene; the frame tree beside it; a frame
   picked shows its definition, its inheritance chain, how to reach it in
   code (origin frame, by name and context, a child) and its points;
   moving or resizing writes the map's code or FDF (text is the truth).
   Done for one `.fdf` and the game's console (wc3-rs README, "Frame
   definitions (FDF)", Frames, Console), the portrait and the clock
   with it ("The portrait and the clock" below); the console's frames moved there are a
   function's calls in the map's code ("Frames moved by code" below);
   an FDF's own models too ("Models in an FDF" below), and the
   frames the map's code makes ("Frames made by code" below).
7. **Picking in the editor's scene:** units and buildings of the map
   picked as in the game, the console filled from the object data
   (abilities to command buttons by their positions, the inventory, the
   build menu), as the game's frames show it in step 3. Done (Console;
   one unit at a time), the same as the tour's trees: "The command card"
   below for what the game does with the data.
8. **The map's own frames:** its `.toc` and `.fdf` loaded
   (`BlzLoadTOCFile`), frames made (`BlzCreateFrame`,
   `BlzCreateSimpleFrame`, `BlzCreateFrameByType`), their texture, text
   and events: jvm natives in wc3-run on Game.dll's own functions, the
   editor showing them as the game will. Done: `BlzLoadTOCFile`,
   `BlzCreateFrame`, `BlzCreateSimpleFrame`, `BlzCreateFrameByType`,
   `BlzDestroyFrame` (made again after a load, saved; the FDF's errors
   in wc3-run's log), parents and children (`BlzFrameGetParent`,
   `BlzFrameSetParent`, `BlzFrameGetChildrenCount`, `BlzFrameGetChild`,
   `BlzFrameGetName`), events (`BlzTriggerRegisterFrameEvent`,
   `BlzGetTriggerFrame` ..., `BlzFrameClick`: wc3-run's `docs/extensions.md`).
   Controls' values and state too (`BlzFrameSetValue`,
   `BlzFrameSetEnable`, `BlzFrameSetAlpha` ...: "Values and state").
   How they look (`BlzFrameSetScale`, `BlzFrameSetTextColor`,
   `BlzFrameSetVertexColor`, `BlzFrameSetFont`,
   `BlzFrameSetTextAlignment`, `BlzFrameSetLevel`) and tooltips
   (`BlzFrameSetTooltip`): "Looks and tooltips".
   Animations, a text area's lines, the mouse kept in a frame
   (`BlzFrameSetSpriteAnimate`, `BlzFrameAddText`, `BlzFrameCageMouse`):
   "Animations, text areas, the mouse's cage". Next: the editor.

## Reference: the scene

Player 1 (Human): a town hall, barracks, altar, blacksmith, guard tower,
farms, three peasants, four footmen, a rifleman, a priest, a sorceress, a
mortar team, a Paladin (level 4, four items, skill points to spend) and an
Archmage. Player 2 (Orc, a computer that stays): three grunts, a
headhunter, a Blademaster. A gold mine, a merchant, a tavern, two trolls
in the south, items on the ground.

- **The examples** (the panel's boxes; off gives the game's back): the
  command buttons in a row (origin frames), the unit's name held (by
  name, `FrameHold`), no minimap, the items in a column (each on the one
  before), the upper bar half clear (children), the hero's life on its
  icon (`BlzCreateFrameByType`, a point on the game's frame), a button
  with a tooltip that heals what's selected (FDF, an event, in sync).
- **Their own frames by context:** a row's made of one definition, its
  create context its number; its children's `SetPoint`s need
  `UseActiveContext`, else the names are looked for in context 0.
- **A `.toc` of one line ends with an empty line:** `UI\Scene.fdf` and
  one `\n` isn't read (`BlzLoadTOCFile` false, no frame made); `\n\n` is,
  and `\r\n`. Git makes `\r\n` `\n` here, so the file has the empty
  line. Why, and what a longer list loses, isn't found yet.
- **What a click makes is there later:** the event comes back in a turn,
  `BlzFrameClick`'s too.
- **The tour** (`tests/consoles.sh`): 15 consoles (each building, a
  worker, one and four soldiers, a caster, both heroes, the shops, an
  enemy, the mine), 38 of units it makes (other races', two attacks,
  ancients, shops, `tests/map`'s), a building menu and a hero's skills
  (`BlzFrameClick`), and each example on and off, the game's whole frame
  tree for each in `<out>/<name>.json`. Checked: where each example puts
  its frames, and that off, every frame code can reach is where it was.
  Not checked by it: the upper bar's alpha (seen in a picture), the
  tooltip under a mouse, two players.

## Reference: the command card (Game.dll 1.26a)

From the tour's trees, and the code where an address is given.

- **A place taken:** the button goes to the first free place after it
  (along the row, then the next), with none to the first before it
  (`0x6f36d3e0`).
- **Who comes first:** the buttons are in a table by object and order
  (`0x6f3777d0`), one added at its end when it's first met in the whole
  game and kept, and the card is filled in that order (`0x6f372cb0`): of
  two that want one place the one shown earlier in the game has it, so
  the same unit's card depends on what was selected before. Not the list's
  order (`Trains` turned round is the same card).
- **A menu stays open** when a script selects another unit (the tour
  closes it by Cancel).
- **Damage:** one for each attack the unit has, the second beside the
  first; none for an attack on trees alone (a peasant's), nor for a second
  like the first (a mortar team's). What stands on its roots has the
  attacks its `Aroo` says. No `showUI`: the panel shows it, the Attack
  button is missing.
- **Shops:** `Anei`'s button (no ability, its `Buttonpos` in
  `NeutralAbilityFunc.txt`) when the shop's `Aneu` or `Aall` has `DataC1`;
  goods grey with no unit of the player's within its `DataA1`; a unit's
  own shop (`Makeitems`) counts no stock of what lacks its `Requires`.
- **The rest:** the rally button is the unit's race's; under the name is
  the class `UnitGlobalStrings.txt` says for its `type` (Undead,
  Mechanical ...), not for a building; `Stop` is lit at rest but for
  buildings; an ability cast by itself shows `Unart` only when the player
  has what it needs.

## Reference: Game.dll 1.26a

Addresses are the DLL's at its base 0x6F000000.

- **Source files** (from its asserts): `IFDFile.cpp` (the parser,
  0x6F5E8410–0x6F5EFF40), `FDFile.cpp`, `FrameDef.cpp`, `Tokenizer.cpp`,
  `CFrame.cpp`, `CSimpleFrame.cpp`, `CScreenFrame.cpp`, `CFramePoint.cpp`,
  the frame kinds' (`CTextFrame.cpp`, `CButtonFrame.cpp` ...).
- **The tokenizer's words:** a table of 235 (id, text) at 0x6F96CBA0:
  `0x100` long, `0x101` float, `0x102` string literals, C operators
  (`<<=` `==` `&&` `%=` ...), then the statements (`0x117` `Frame`,
  `0x118` `StringList`, `0x119` `Texture`, `0x11A` `String`, `0x11B`
  `IncludeFile`, `0x11E` `Anchor`, `0x18A` `INHERITS`, `0x18B`
  `WITHCHILDREN` ...).
- **Frame types:** 33 (name, factory) at 0x6F96B6A8: BASE, FRAME,
  CONTROL, BUTTON, SPRITE, MESSAGE, TEXT, BACKDROP, TEXTBUTTON, CHECKBOX,
  EDITBOX, SLIDER, SCROLL, SCROLLBAR, RADIOGROUP, LISTBOXITEM, LISTBOX,
  STATUSBAR, HIGHLIGHT, MODEL, DIALOG, MENU, POPUPMENU, CHATDISPLAY,
  TEXTAREA, LISTBUTTON, SIMPLETOP, SIMPLEFRAME, SIMPLEGRID, SIMPLEBUTTON,
  SIMPLECHECKBOX, SIMPLESTATUSBAR, SIMPLEMESSAGEFRAME. A type is found by
  Storm's hash of its name (`Ordinal_590`, 0x6F5EBFA0); one not there is
  looked for among types registered at run time (0x6FACD580: the glue's
  GLUEBUTTON, GLUETEXTBUTTON ...), else `(%s//%d) Error, unrecognized
  frametype "%s"!`.
- **Blocks:** one parser per block kind (0x6F5EED50, 0x6F5EF570,
  0x6F5EFF40 ...), each a switch on the tokenizer's ids, a string after
  the block's word its name (`0x102`), `INHERITS` (`0x18A`) next.
- **A map's TOC and frames** (wc3-run's frames.rs): the reader
  +0x5D8DE0 (fastcall: the file, the strings' table 0x6FACD214; the
  frames' 0x6FACD264, a status) adds to the tables (+0x5C8510 clears
  them first: the start's); a CFrame made of its definition by
  +0x5C9560 (the name, the parent; unused, the priority, the context),
  a CSimpleFrame by +0x5C9610 (the name, the parent; the context): each
  registered by name and context (+0x6068A0, +0x608570). The GameUI's
  simple frames' root is its +0x428. Put under another parent by
  +0x5FF6D0 (a CFrame; the parent, 0, 1; its count at +4 raised for the
  call), +0x609980 (a CSimpleFrame; the parent).
- **Loading:** the engine's start (0x6F008420, `Engine.cpp`) opens
  `FramedefErrors.log` (`CFrameDefStatus`), where every error goes, then
  loads `UI\FrameDef\FrameDef.toc`.

## Reference: the portrait and the clock (Game.dll 1.26a)

Read in the code and measured in wc3-run (`WC3RUN_DRAWDUMP`: matrices,
lights, materials). Drawn so by wc3-rs's Console
(`editor/src/sprites.rs`, `extension/webview/console-models.js`).

- **The portrait's model:** `<the unit's file>_portrait.mdx`, else the
  unit's model itself (0x6F27A950).
- **Its place:** 0.2075, 0.030625 from the bottom left, 0.09 by 0.0856;
  drawn first, the console's art over its corners. What the model doesn't
  cover is black.
- **Its camera:** the model's first, with its tracks; near and far the
  camera's. Its field of view is the diagonal's, shared out as an angle,
  not a tangent: the vertical one is `fov / sqrt(1 + aspect²)`, aspect
  0.09/0.0856, the horizontal's tangent the vertical's times the aspect
  (three heroes and units, to four digits).
- **Its light:** one, directional, (-1, 0.8, -1) in the model's space,
  white, its ambient 0.33; no other ambient.
- **Its animation:** `Portrait` (`Portrait - 1`, `- 2` ... one picked
  when the last ends), `Portrait Talk` while the unit speaks. Not known:
  how often a variant of some rarity comes (the Console: 1 in 1 + rarity).
- **The clock's model:** the skin's `TimeOfDayIndicator`, unlit, in the
  screen's units: its origin the screen's bottom left; over the console's
  art, under the upper buttons.
- **Its animation:** `Stand` at `hour / DayHours` of its length (the
  callback at 0x6F3659A0); `Stand Alternate` by a flag (which: not
  known). Its global sequences don't move.
- **The hour:** 0:00 when a map starts; a melee map's script sets 8:00
  (`bj_MELEE_STARTING_TOD`).
- **A geoset's colour with no key in the animation** (`KGAC` has keys,
  none of them in it) is black, an alpha's (`KGAO`) 1: the clock's star
  is there by day, unseen.

## Reference: models in an FDF (Game.dll 1.26a)

Read in the code (the types' setups, table +0x969cb8; CSpriteFrame's
model +0x60f360, its drawing +0x60ec00) and measured on a map that has
each case (`../wc3-run/tests/maps/fdf-models.sh`); drawn so by wc3-rs's
Frames (`editor/src/sprites.rs`, `webview/console-models.js`).

- **What's drawn:** a SPRITE's, a MODEL's or a STATUSBAR's
  `BackgroundArt`, a STATUSBAR's `StatusBarSprite`, a control's (BUTTON
  ...) `ControlArt`: its `BackgroundArt` is passed over.
- **No camera** (no `SpriteCamera`, or one the model hasn't): the model's
  origin is at the frame's bottom left corner, a unit of it one of the
  screen's (0.8 x 0.6), seen from above (+z to the viewer), z from -500
  to 500. The frame's `Width` and `Height` change nothing of it.
- **`SpriteScale x y z`** (three floats, no commas): the first is the
  scale of all. Particles go further apart by it, none gets bigger.
- **`SpriteCamera n`:** through the model's camera, over the **viewport**;
  its fov as the portrait's (`fov / sqrt(1 + aspect²)`, the viewport's
  aspect). The viewport is the whole screen, unless the frame or the
  nearest above it has `LayerStyle "SETSVIEWPORT"`: then that one's
  rectangle (it clips what has no camera too). `SpriteScale` scales the
  model about its origin, not its camera: it goes out of sight.
- **Light:** none: what's lit is black, `Unshaded` layers are as they are;
  team colour and team glow are white (the glow none in wc3-run). `LayerStyle "NOSHADING"` changes
  nothing. (Not looked at in Reforged.) wc3-run's `FrameSetLight` gives a
  frame and all in it a light: "Frames made by code" below.
- **Animation:** a SPRITE plays the model's first sequence, whatever its
  name: round, or once, held at its end (`NonLooping`). A MODEL plays
  nothing: its tracks are at their last keys, global sequences and
  particles go on. A `StatusBarSprite` is at the bar's value's part of the
  first sequence: 50 when it's made, between `Values min max,` (two
  floats, no comma between; 0 and 100): `20 60` is 75%; past the most it
  goes round (`0 10`: 0%).
- **`Alpha`** (a whole number, 0 to 255) fades the model's materials, not
  its particles.
- **Size:** by the points where they say it; where neither they nor
  `Width` and `Height` do, the model's extent (`MODL`) times the scale.
  Off by a few per cent for Footman, Peasant and Peon, why isn't known;
  exact for seven others.
- Drawn in the definition's order, the later over the earlier.

## Reference: frames moved by code (Game.dll 1.26a, wc3-run)

Measured by `tests/moved.sh` (every frame code reaches in the consoles
moved as the map starts, `tests/moved/src/moved.j`, which wc3-rs's
`writes_the_moves` test writes; 55 consoles, the same as the Console
view's) and by maps that hid them.

- **Placed again by the game** whenever a unit's selected, so code's place
  stays only held (`FrameHold(frame, FRAME_HOLD_POINTS, true)`): the
  command buttons, the hero buttons, the info panel's icons
  (`SimpleInfoPanelIconDamage` 0 and 1, `Armor` 2, `Rank` 3, `Food` 4,
  `Gold` 5, `Hero` 6). Their sizes stay. All others stay where code put
  them, as do the strings and textures in them.
- **Shown again by the game** (`FRAME_HOLD_VISIBLE`): those, the item
  buttons, the heroes' life and mana bars, `SimpleHeroLevelBar`,
  `SimpleInfoPanelUnitDetail`. Not: the bars themselves, the minimap and
  its buttons, the portrait, the clock, the upper buttons, the idle
  workers' button.
- A String's or Texture's context is its frame's: `InfoPanelIconValue` 2
  is the armor's.
- A `CFrame` (the world, the minimap, the portrait, the clock) is cut at
  the screen's sides; a simple frame isn't.

## Reference: frames made by code (Game.dll 1.26a, wc3-run)

Measured by wc3-run's `tests/maps/code-frames` (`tests/maps/fdf-models.sh
<game> <out> code-frames`), which wc3-rs's Console is checked against
(`editor/src/made.test.rs`, env `CODE_FRAMES_TREE`, the `tree.json` it
writes).

- **Light** (the jvm's, neither Reforged's nor UjAPI's, whose launcher
  lights every model alike): `FrameSetLight(frame, x, y, z, color,
  ambient)`, the way it goes, its colour, the ambient one's. The
  portrait's: `(f, -1.0, 0.8, -1.0, 0xFFFFFFFF, 0xFF545454)`. On every
  model in the frame, the nearest light's: one call on a panel lights all
  its models, one of its own is lit apart. `FrameClearLight(frame)`: none,
  the game's own again for the portrait. A frame that says `NOSHADING`
  isn't lit. A model in a frame is no team's, so its team glow (a
  portrait's background), white in the game as it is, isn't drawn by
  wc3-run: the light would colour the whole rectangle.
- **Scale** (`BlzFrameSetScale`): the frame's size, its points' numbers
  (but `BlzFrameSetAbsPoint`'s), its text, its model, and its children's,
  said before or after; a child made later takes its parent's. Not a
  backdrop's corners, insets and tiles.
- **A simple frame of nothing** (`BlzCreateFrameByType("SIMPLESTATUSBAR",
  name, parent, "", 0)`) is over all of its parent: `BlzFrameSetPoint`
  changes one corner, the other stays. `BlzFrameClearAllPoints` first.
- A bar made is at 50 of 0 to 100: half of it drawn.
- **A text's font:** `FrameFont "MasterFont"` with no `DecorateFileNames`
  is no file: the game's own font, 0.012 high, as one that says none (a
  simple frame's `String` so crashes the game). One whose FDF says it is
  `FIXEDSIZE` is as high as its font's picture at the window's size, not
  as said; `BlzFrameSetFont`'s is exact.
- A `String` with no points is in the middle of its frame; a text of a
  button with no `ButtonText`, from the button's top left.
- The text of a definition made in contexts of its own is put by context
  0's frame, unless it says `UseActiveContext`: rows of one definition
  have their texts over each other.

- **Levels** (`BlzFrameSetLevel`): a frame's over its parent's other
  children of a lesser one, all at 0 first; of one level the last set is
  over. Under 0 a child of the game's UI is under the world: not seen.
- **A simple frame's shown or not** is one flag (+0x94; 0x6f609b50 shows,
  0x6f609ad0 hides): shown, every simple frame in it is, one hidden by
  itself before too; in a hidden one neither does anything. A frame that
  isn't simple has its own. `BlzFrameIsVisible` says the flag: a simple
  frame's in a hidden one false, another's its own, a String's true.
- **What a frame's asked** (`BlzFrameGetWidth`, `GetHeight`, `GetText`,
  `GetValue` ...) right as it's made is what its definition says: 0 with
  no size said (a text's too), a button's text its text frame's, a value
  by `SliderInitialValue`, a simple status bar's 50 of 0 to 100. A
  String's and a Texture's parent is null.
- **A frame's children** (`BlzFrameGetChild`): those of its family only
  (simple ones, or the others; no String, no Texture). Simple ones as
  they were put there, whatever their levels. The others by level, one
  put after those of its level; `SetLevel` puts it last of its level even
  when it's that already, `SetParent` to the parent it has does nothing.
  Level -1: `ControlBackdrop`, then `Pushed`, `Disabled`,
  `DisabledPushed`, whatever their order in the file; highlights 9750.
  The game makes what a control says none of: a text button's text, a
  slider's thumb, a scroll bar's two buttons, a text area's and a list's
  scroll bar (0.03 wide, hidden), an edit box's texts. `CONTROL` by type
  is none: the game falls, wc3-run gives null.
- **The GameUI's children** as a map starts: the world, the portrait's, the
  simple frames' top, the clock's, the minimap, CinematicPanel; the
  dialogs (LogDialog, AllianceDialog, the menu's) only after the map's
  initialization, so its children's numbers from 6 on aren't the same
  then. ConsoleUI's: the minimap's buttons', the command card's
  background, the command card, the info bar, the resource bar, the upper
  buttons, the hero bar, the idle workers'; the tooltip after a unit's
  first picked. Neither has a parent. All: wc3-run's
  `tests/maps/game-frames.sh`.
- **Simple frames' levels:** CSimpleTop draws them all together, not as
  they're in each other, after the portrait and before the clock, the
  minimap and every frame that isn't simple: no level puts one over a
  `BACKDROP`. Ten levels, 0 to 9: the console's art is at 1, a frame put
  under the game's UI at 2, a child one over its parent (made later or put
  under it too); `BlzFrameSetLevel` moves the children as far, and 0 is
  under the console's art. In a level: the five draw layers, in a layer the
  textures, then the texts. **Textures of one level and layer** are drawn
  by their places in memory, whichever was made first, and may change
  as a save is loaded: give one a level.
- **A slider:** 0 to 1, at 0, till said. Its thumb goes from its left, an
  upright one's from its bottom (the least value there). The mouse puts
  it, pressed anywhere on it or its thumb pulled: the value is the mouse's
  part of as much as the thumb goes (a `SCROLLBAR`: of all the bar), from
  the least, at the step's multiples (`SliderStepSize`,
  `BlzFrameSetStepSize`; none said: any value, a `SCROLLBAR`'s by 0.01). An FDF's negative step is
  the positive; its 0 puts 0 whatever's pulled (`BlzFrameSetStepSize`'s 0:
  any value).
- **A text area** (`CTextArea`, +0x61dd30, +0x61e0b0, +0x61da20): its
  lines are `TextAreaLineHeight` + `TextAreaLineGap` apart (0.015, 0) from
  `TextAreaInset` (0.01) under its top, in its own font. As many are seen
  as fit between the insets, a whole number of them one less (0.06 of
  0.015: 3), the last ones. They're as wide as the area less both insets,
  its scroll bar's width and 0.0165, whether the bar's seen or not; it is
  when there are more lines than are seen, its thumb at the bottom for the
  last. No `TextAreaScrollBar`: one of its own, 0.03 wide.
  Scrolled, the bar's value is how many lines are under those seen (a
  notch of the wheel: one; the bar pressed or its thumb pulled: the
  mouse's part of the bar's height by the lines there are under the first
  ones, rounded, wherever the thumb is held); lines added don't move a scrolled one. Its
  first drawing puts it at the last lines, so wc3-run keeps a value said
  before (`BlzFrameSetValue` of the area; `frame_scroll.rs`).
- The lights, levels, lines and values are the same in a save loaded.

## Reference: how the game reads FDF (step 1)

`wc3-run fdf <game> <file.toc> [frame ...]` (Game.dll's loader alone;
`WC3RUN_FDF_MPQ` an archive of test files over the game's). Found on the
game's files and on test files, one case each:

- **A map's FDF changes nothing in 1.26a:** `UI\FrameDef\FrameDef.toc`
  is read once, at the engine's start (its one call, +0x85D5, before
  any map's archive is open), and Game.dll names no other `.toc` or
  `.fdf`. Checked in the game: BootyBay with `UI\FrameDef\UI\ResourceBar.fdf`
  imported (ResourceBarFrame 0.6 × 0.1) loads from it, and the frame is
  the game's 0.33828 × 0.0218. What a map can change is what's loaded
  when the frames are made, after it's open: the files they name
  (textures, models, by the same path) and `war3mapSkin.txt`'s
  strings; frames moved, resized, hidden by code (Edit UI's JASS).
- **The game's own FrameDef.toc loads with no error** once the glue's
  frame types are registered (the engine registers 7 before it reads it,
  +0x875BF0: GLUEBUTTON as BUTTON, GLUETEXTBUTTON as TEXTBUTTON,
  GLUECHECKBOX, GLUEPOPUPMENU, GLUEEDITBOX and SLASHCHATBOX as EDITBOX,
  TIMERTEXT as TEXT). Without them its files give 72 errors.
- **Keywords in their case only:** a file whose first word is `frame`
  gives nothing and says nothing; `inherits` says `Expected "{", but found
  "{"` (sic). **Frame types in any case** (`"backdrop"`: Storm's hash).
- **An error stops the rest of its file;** the frame being read is kept
  (with what it read till then), the frames below it aren't.
- **`INHERITS` only of a frame above** (`cannot find frame "X" for "Y" to
  inherit from!`), one that takes the new frame's type's statements (else
  `frame Copy cannot inherit from Parent: conflicting types`). Children
  copied by `WITHCHILDREN` have no name: code can't find them.
- **The table of frames by name** (what `BlzGetFrameByName`/
  `BlzCreateFrame` see) has a toc's files' top-level frames only: a
  frame only in an `IncludeFile`'s file, or a child, isn't in it. Names
  are found in their case only (`ConsoleUI`, not `consoleui`).
- **A name twice:** `Error, frame Dup already found!` (no file or line).
- **A statement not of the frame's type:** `token "Wibble" invalid for
  given frame type!`; a missing `,`: `Expected ",", but found "Height"`.
- **An unknown type:** `unrecognized frametype "(null)"!` (the game
  passes no name).
- **Lines in an included file** are said with the including file's name
  and the included file's line (`DialogWar3.fdf//625`).
- **What it reads, dumped** (`WC3RUN_FDF_DUMP=1`): each token its
  tokenizer gives (+0x5F0B1F: ESI the id; the lexer at [EDI]: +0x24 the
  value, a long, a float's bits or a string's text, +0x28 a word's text,
  +0x34 the line) and each top-level word its dispatcher is given
  (+0x5D44E0: a registry at +0xACD3F8, a word with no handler ending the
  file, nothing said: how `frame` and a stray number end one), written
  again as FDF, a file between `// file` and `// end of file` (an
  included file's inside its includer's, read once however often
  included), the log where the game says it. Its strings are the file's
  bytes (UTF-8 in the game's own: `Battle.net®`).
- **fdf-rs reads the game's 76 files as the game does** (fdf-rs
  `tests/game.rs`, `the_game_reads_what_we_parse`: the dump against its
  syntax tree, `,` aside, numbers as the game's f32): the same
  statements, values and blocks in every file. War3Patch.mpq's FrameDef
  files (10 of them) have no names in its listfile: extracted with the
  names of the dump's files.
