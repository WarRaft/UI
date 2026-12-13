// The tour: each kind of unit and building selected in turn, its console
// left up a while (tests/consoles.sh reads the game's frames then); then
// the Paladin's again, each example's box clicked on and off.

library Tour initializer Init requires Scene, ScenePanel

    globals
        private integer at = 0
        private integer array ids
        private string array names
        private integer count = 0
        private integer found
        private unit got
        private integer example = 1
        private boolean turned = false
    endglobals

    private function Add takes integer id, string name returns nothing
        set ids[count] = id
        set names[count] = name
        set count = count + 1
    endfunction

    private function Match takes nothing returns nothing
        if GetUnitTypeId(GetEnumUnit()) == found then
            if got == null then
                set got = GetEnumUnit()
            endif
            // "footmen": every one of them.
            if names[at] == "footmen" then
                call SelectUnit(GetEnumUnit(), true)
            endif
        endif
    endfunction

    // The file that says which console is up.
    private function Say takes string name returns nothing
        call PreloadGenClear()
        call PreloadGenStart()
        call Preload(name)
        call PreloadGenEnd("Logs\\ui-tour\\" + name + ".txt")
    endfunction

    // The button is there once the box's click has come back.
    private function Wounded takes nothing returns nothing
        call DestroyTimer(GetExpiredTimer())
        call SetWidgetLife(got, 100)
        call BlzFrameClick(BlzGetFrameByName("SceneHeal", 0))
    endfunction

    private function Next takes nothing returns nothing
        local group g = CreateGroup()
        if at == count then
            // The rows' boxes: by the click a player's mouse makes.
            if example > 7 then
                call PauseTimer(GetExpiredTimer())
                call Say("end")
                return
            endif
            set turned = not turned
            call BlzFrameClick(BlzGetFrameByName("SceneRowCheck", example))
            if turned then
                call Say("example-" + I2S(example) + "-on")
                // Its own button clicked, the Paladin wounded: healed by it.
                if example == 7 then
                    call TimerStart(CreateTimer(), 1, false, function Wounded)
                endif
            else
                if example == 7 then
                    call Say("life-" + I2S(R2I(GetWidgetLife(got))))
                endif
                call Say("example-" + I2S(example) + "-off")
                set example = example + 1
            endif
            return
        endif
        call ClearSelection()
        set found = ids[at]
        set got = null
        call GroupEnumUnitsInRect(g, bj_mapInitialPlayableArea, null)
        call ForGroup(g, function Match)
        call DestroyGroup(g)
        set g = null
        call SelectUnit(got, true)
        if names[at] == "barracks" then
            call IssueTrainOrderByIdBJ(got, 'hfoo')
            call IssueTrainOrderByIdBJ(got, 'hrif')
        elseif names[at] == "blacksmith" then
            call IssueUpgradeOrderByIdBJ(got, 'Rhme')
        endif
        call Say(names[at])
        set at = at + 1
    endfunction

    private function Init takes nothing returns nothing
        call Add('htow', "townhall")
        call Add('hbar', "barracks")
        call Add('halt', "altar")
        call Add('hbla', "blacksmith")
        call Add('hgtw', "tower")
        call Add('hpea', "peasant")
        call Add('hfoo', "footman")
        call Add('hfoo', "footmen")
        call Add('hmpr', "priest")
        call Add('Hpal', "paladin")
        call Add('Hamg', "archmage")
        call Add('ngme', "merchant")
        call Add('ntav', "tavern")
        call Add('ogru', "enemy")
        call Add('ngol', "mine")
        call Add('Hpal', "before")
        call TimerStart(CreateTimer(), 2.5, true, function Next)
    endfunction

endlibrary
