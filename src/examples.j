// How a map's code reaches the game's frames and changes them. Each
// example is a function of its own, turned on and off by its row of the
// scene's panel (src/panel.j); off gives the game's back.
//
// Places are in the screen's 0.8 by 0.6, from its left bottom corner.

library FrameExamples

    globals
        private timer lifeTimer = null
        private trigger healTrigger = null
    endglobals

    // ---- 1. Found by what it is: an origin frame
    //
    // The command card's 12 buttons have no names: BlzGetOriginFrame finds
    // them by their kind and place, rows first (0..3 the top row). Here in
    // one row over the console.
    function ExampleCommandRow takes boolean on returns nothing
        local framehandle bar = BlzGetOriginFrame(ORIGIN_FRAME_COMMAND_BAR, 0)
        local framehandle button
        local integer i = 0
        loop
            exitwhen i == 12
            set button = BlzGetOriginFrame(ORIGIN_FRAME_COMMAND_BUTTON, i)
            // The old points go first: a frame keeps all it was given, and
            // two that disagree stretch it.
            call BlzFrameClearAllPoints(button)
            if on then
                call BlzFrameSetAbsPoint(button, FRAMEPOINT_BOTTOMLEFT, 0.14 + 0.0436 * i, 0.152)
            else
                // Where the game has them: from its bar's corner.
                call BlzFrameSetPoint(button, FRAMEPOINT_TOPLEFT, bar, FRAMEPOINT_TOPLEFT, 0.043625 * ModuloInteger(i, 4), -0.043 * (i / 4))
            endif
            set i = i + 1
        endloop
    endfunction

    // ---- 2. Found by its name, held against the game
    //
    // The selected unit's name is a String of SimpleInfoPanel.fdf, found by
    // the name it has there, in context 0. The game writes it anew at each
    // selection: FrameHold keeps ours (wc3-run's own native).
    function ExampleHeldName takes boolean on returns nothing
        local framehandle name = BlzGetFrameByName("SimpleNameValue", 0)
        if on then
            call BlzFrameSetText(name, "|cff80ff80Held by the map|r")
        endif
        // Held no more: what the game last wanted there is back.
        call FrameHold(name, FRAME_HOLD_TEXT, on)
    endfunction

    // ---- 3. Hidden
    //
    // The minimap and the five buttons beside it.
    function ExampleNoMinimap takes boolean on returns nothing
        local integer i = 0
        call BlzFrameSetVisible(BlzGetOriginFrame(ORIGIN_FRAME_MINIMAP, 0), not on)
        loop
            exitwhen i == 5
            call BlzFrameSetVisible(BlzGetOriginFrame(ORIGIN_FRAME_MINIMAP_BUTTON, i), not on)
            set i = i + 1
        endloop
    endfunction

    // ---- 4. Placed by one frame's points on another
    //
    // The six item slots in a column, each under the one before it: move
    // the first and they all go.
    function ExampleItemColumn takes boolean on returns nothing
        local framehandle slot = BlzGetOriginFrame(ORIGIN_FRAME_ITEM_BUTTON, 0)
        local framehandle before
        local integer i = 1
        call BlzFrameClearAllPoints(slot)
        if on then
            call BlzFrameSetAbsPoint(slot, FRAMEPOINT_TOPLEFT, 0.05, 0.5)
        else
            call BlzFrameSetAbsPoint(slot, FRAMEPOINT_TOPLEFT, 0.51625, 0.11188)
        endif
        loop
            exitwhen i == 6
            set before = slot
            set slot = BlzGetOriginFrame(ORIGIN_FRAME_ITEM_BUTTON, i)
            call BlzFrameClearAllPoints(slot)
            if on then
                call BlzFrameSetPoint(slot, FRAMEPOINT_TOPLEFT, before, FRAMEPOINT_BOTTOMLEFT, 0, -0.004)
            else
                call BlzFrameSetAbsPoint(slot, FRAMEPOINT_TOPLEFT, 0.51625 + 0.04 * ModuloInteger(i, 2), 0.11188 - 0.03813 * (i / 2))
            endif
            set i = i + 1
        endloop
    endfunction

    // ---- 5. Children
    //
    // A frame's children without knowing their names: the upper bar's
    // buttons, half clear. Alpha goes down to the children too, so the bar
    // alone would do; this is how they're walked.
    function ExampleClearBar takes boolean on returns nothing
        local framehandle bar = BlzGetOriginFrame(ORIGIN_FRAME_UPPERBUTTON_BAR, 0)
        local integer count = BlzFrameGetChildrenCount(bar)
        local integer i = 0
        loop
            exitwhen i == count
            if on then
                call BlzFrameSetAlpha(BlzFrameGetChild(bar, i), 100)
            else
                call BlzFrameSetAlpha(BlzFrameGetChild(bar, i), 255)
            endif
            set i = i + 1
        endloop
    endfunction

    // ---- 6. A frame of ours on one of the game's
    //
    // The first hero's life as a number over its icon: a TEXT made without
    // any FDF, its point on the hero's button. The life is the same for
    // every player, the first hero isn't: here it's Player 1's.
    private function LifeShown takes nothing returns nothing
        local framehandle text = BlzGetFrameByName("SceneHeroLife", 0)
        local group g = CreateGroup()
        local unit u
        call GroupEnumUnitsOfPlayer(g, Player(0), null)
        loop
            set u = FirstOfGroup(g)
            exitwhen u == null or GetUnitTypeId(u) == 'Hpal'
            call GroupRemoveUnit(g, u)
        endloop
        call BlzFrameSetText(text, I2S(R2I(GetWidgetLife(u))))
        call DestroyGroup(g)
    endfunction

    function ExampleHeroLife takes boolean on returns nothing
        local framehandle text
        if on then
            set text = BlzCreateFrameByType("TEXT", "SceneHeroLife", BlzGetOriginFrame(ORIGIN_FRAME_GAME_UI, 0), "", 0)
            call BlzFrameSetFont(text, "Fonts\\FRIZQT__.TTF", 0.012, 0)
            call BlzFrameSetPoint(text, FRAMEPOINT_TOPLEFT, BlzGetOriginFrame(ORIGIN_FRAME_HERO_BUTTON, 0), FRAMEPOINT_TOPLEFT, 0.003, -0.003)
            set lifeTimer = CreateTimer()
            call TimerStart(lifeTimer, 0.1, true, function LifeShown)
            call LifeShown()
        else
            call DestroyTimer(lifeTimer)
            set lifeTimer = null
            call BlzDestroyFrame(BlzGetFrameByName("SceneHeroLife", 0))
        endif
    endfunction

    // ---- 7. A button of ours: FDF, a tooltip, a click
    //
    // Made of map\UI\Scene.fdf's "SceneHeal". Its click comes to every
    // player's game in the same turn, GetTriggerPlayer() who clicked:
    // healing there keeps the game in sync.
    private function HealOne takes nothing returns nothing
        call SetWidgetLife(GetEnumUnit(), GetUnitState(GetEnumUnit(), UNIT_STATE_MAX_LIFE))
        call DestroyEffect(AddSpecialEffectTarget("Abilities\\Spells\\Human\\Heal\\HealTarget.mdl", GetEnumUnit(), "origin"))
    endfunction

    // SyncSelections (what each player has selected, brought to all) waits:
    // the trigger's action may, a timer's may not.
    private function Heal takes nothing returns nothing
        local group g = CreateGroup()
        local player p = GetTriggerPlayer()
        // The keyboard back to the game: else Enter clicks it again.
        if GetLocalPlayer() == p then
            call BlzFrameSetFocus(BlzGetTriggerFrame(), false)
        endif
        call SyncSelections()
        call GroupEnumUnitsSelected(g, p, null)
        call ForGroup(g, function HealOne)
        call DestroyGroup(g)
    endfunction

    function ExampleHealButton takes boolean on returns nothing
        local framehandle ui = BlzGetOriginFrame(ORIGIN_FRAME_GAME_UI, 0)
        local framehandle button
        local framehandle tip
        if on then
            set button = BlzCreateFrame("SceneHeal", ui, 0, 0)
            call BlzFrameSetAbsPoint(button, FRAMEPOINT_BOTTOMLEFT, 0.06, 0.17)
            set tip = BlzCreateFrame("SceneHealTip", ui, 0, 0)
            call BlzFrameSetPoint(tip, FRAMEPOINT_BOTTOMLEFT, button, FRAMEPOINT_TOPLEFT, 0, 0.004)
            call BlzFrameSetTooltip(button, tip)
            set healTrigger = CreateTrigger()
            call BlzTriggerRegisterFrameEvent(healTrigger, button, FRAMEEVENT_CONTROL_CLICK)
            call TriggerAddAction(healTrigger, function Heal)
        else
            call DestroyTrigger(healTrigger)
            set healTrigger = null
            call BlzDestroyFrame(BlzGetFrameByName("SceneHealTip", 0))
            call BlzDestroyFrame(BlzGetFrameByName("SceneHeal", 0))
        endif
    endfunction

endlibrary
