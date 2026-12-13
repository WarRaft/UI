// The scene itself: what the map does besides its frames.

library Scene initializer Init

    // The whole map seen, gold to train and build with, the base at work:
    // a building that trains, one that researches.
    private function Start takes nothing returns nothing
        call FogMaskEnable(false)
        call FogEnable(false)
        call SetPlayerState(Player(0), PLAYER_STATE_RESOURCE_GOLD, 5000)
        call SetPlayerState(Player(0), PLAYER_STATE_RESOURCE_LUMBER, 5000)
        call SetTimeOfDay(12)
        call SuspendTimeOfDay(true)
        call DestroyTimer(GetExpiredTimer())
    endfunction

    private function Init takes nothing returns nothing
        call TimerStart(CreateTimer(), 0, false, function Start)
    endfunction

endlibrary
