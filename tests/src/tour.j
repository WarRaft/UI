// The tour: each kind of unit and building selected in turn, its console
// left up a while (tests/consoles.sh reads the game's frames then); then
// the Paladin's again, each example's box clicked on and off.

library Tour initializer Init requires Scene, ScenePanel

    globals
        private integer at = 0
        private integer array ids
        private string array names
        private integer array owners
        private unit extra = null
        private integer count = 0
        private integer found
        private unit got
        private integer example = 1
        private boolean turned = false
    endglobals

    // `owner`: whose it's made for, -1 one the map has.
    private function Made takes integer id, string name, integer owner returns nothing
        set ids[count] = id
        set names[count] = name
        set owners[count] = owner
        set count = count + 1
    endfunction

    private function Add takes integer id, string name returns nothing
        set ids[count] = id
        set names[count] = name
        set owners[count] = -1
        set count = count + 1
    endfunction

    // The button clicked of the one selected.
    private function Menu takes integer place, string name returns nothing
        set ids[count] = 0
        set names[count] = name
        set owners[count] = place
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
        // A menu of the one selected: by its button.
        if ids[at] == 0 then
            call BlzFrameClick(BlzGetOriginFrame(ORIGIN_FRAME_COMMAND_BUTTON, owners[at]))
            call Say(names[at])
            set at = at + 1
            return
        endif
        call ClearSelection()
        if extra != null then
            call RemoveUnit(extra)
            set extra = null
        endif
        set found = ids[at]
        set got = null
        if owners[at] >= 0 then
            set extra = CreateUnit(Player(owners[at]), found, 0, 0, 270)
            set got = extra
        else
            call GroupEnumUnitsInRect(g, bj_mapInitialPlayableArea, null)
            call ForGroup(g, function Match)
        endif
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
        call Made('hgyr', "made-hgyr", 0)
        call Made('hmtm', "made-hmtm", 0)
        call Made('hrtt', "made-hrtt", 0)
        call Made('hgry', "made-hgry", 0)
        call Made('hkni', "made-hkni", 0)
        call Made('hcas', "made-hcas", 0)
        call Made('hhou', "made-hhou", 0)
        call Made('hwtw', "made-hwtw", 0)
        call Made('hvlt', "made-hvlt", 0)
        call Made('ugar', "made-ugar", 0)
        call Made('uaco', "made-uaco", 0)
        call Made('uzig', "made-uzig", 0)
        call Made('uobs', "made-uobs", 0)
        call Made('ewsp', "made-ewsp", 0)
        call Made('etrp', "made-etrp", 0)
        call Made('etol', "made-etol", 0)
        call Made('edoc', "made-edoc", 0)
        call Made('opeo', "made-opeo", 0)
        call Made('oshm', "made-oshm", 0)
        call Made('otto', "made-otto", 0)
        call Made('Edem', "made-Edem", 0)
        call Made('Udea', "made-Udea", 0)
        call Made('Ofar', "made-Ofar", 0)
        call Made('Nbst', "made-Nbst", 0)
        call Made('nmer', "made-nmer", 15)
        call Made('ngad', "made-ngad", 15)
        call Made('nfoh', "made-nfoh", 15)
        call Made('nvil', "made-nvil", 15)
        call Made('h000', "made-h000", 0)
        call Made('h001', "made-h001", 0)
        call Made('h003', "made-h003", 0)
        call Made('h002', "made-h002", 0)
        call Menu(8, "made-h002-build")
        call Menu(11, "back-1")
        call Made('h004', "made-h004", 0)
        call Made('h005', "made-h005", 0)
        call Made('h006', "made-h006", 0)
        call Made('h007', "made-h007", 0)
        call Made('h008', "made-h008", 0)
        call Made('n000', "made-n000", 15)
        call Add('hpea', "back-2")
        call Menu(8, "menu-build")
        call Menu(11, "back-3")
        call Add('Hpal', "back-4")
        call Menu(7, "menu-skills")
        call Menu(11, "back-5")
        call Add('Hpal', "before")
        call TimerStart(CreateTimer(), 2.5, true, function Next)
    endfunction

endlibrary
