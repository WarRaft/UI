// The scene's panel: a check box for each example (src/examples.j).

library ScenePanel initializer Init requires FrameExamples

    globals
        private integer rows = 0
        private trigger checked = null
    endglobals

    private function Run takes integer row, boolean on returns nothing
        if row == 1 then
            call ExampleCommandRow(on)
        elseif row == 2 then
            call ExampleHeldName(on)
        elseif row == 3 then
            call ExampleNoMinimap(on)
        elseif row == 4 then
            call ExampleItemColumn(on)
        elseif row == 5 then
            call ExampleClearBar(on)
        elseif row == 6 then
            call ExampleHeroLife(on)
        elseif row == 7 then
            call ExampleHealButton(on)
        endif
    endfunction

    // Which row's box it was: the one that's the frame clicked.
    private function Checked takes nothing returns nothing
        local integer row = 1
        loop
            exitwhen row > rows
            if BlzGetTriggerFrame() == BlzGetFrameByName("SceneRowCheck", row) then
                call Run(row, BlzGetTriggerFrameEvent() == FRAMEEVENT_CHECKBOX_CHECKED)
            endif
            set row = row + 1
        endloop
    endfunction

    private function Add takes framehandle panel, string label returns nothing
        local framehandle row
        set rows = rows + 1
        // The row's number is its create context: the names of the frames
        // in it are told apart by it.
        set row = BlzCreateFrame("SceneRow", panel, 0, rows)
        call BlzFrameSetPoint(row, FRAMEPOINT_TOPLEFT, panel, FRAMEPOINT_TOPLEFT, 0.02, -0.018 - 0.026 * rows)
        call BlzFrameSetText(BlzGetFrameByName("SceneRowText", rows), label)
        call BlzTriggerRegisterFrameEvent(checked, BlzGetFrameByName("SceneRowCheck", rows), FRAMEEVENT_CHECKBOX_CHECKED)
        call BlzTriggerRegisterFrameEvent(checked, BlzGetFrameByName("SceneRowCheck", rows), FRAMEEVENT_CHECKBOX_UNCHECKED)
    endfunction

    private function Make takes nothing returns nothing
        local framehandle panel
        call DestroyTimer(GetExpiredTimer())
        call BlzLoadTOCFile("UI\\Scene.toc")
        set panel = BlzCreateFrame("ScenePanel", BlzGetOriginFrame(ORIGIN_FRAME_GAME_UI, 0), 0, 0)
        call BlzFrameSetAbsPoint(panel, FRAMEPOINT_TOPRIGHT, 0.795, 0.57)
        set checked = CreateTrigger()
        call TriggerAddAction(checked, function Checked)
        call Add(panel, "Command buttons in a row")
        call Add(panel, "The unit's name held")
        call Add(panel, "No minimap")
        call Add(panel, "Items in a column")
        call Add(panel, "The upper bar half clear")
        call Add(panel, "The hero's life on its icon")
        call Add(panel, "A button of the map's own")
    endfunction

    private function Init takes nothing returns nothing
        call TimerStart(CreateTimer(), 0, false, function Make)
    endfunction

endlibrary
