package ghostspast

import "core:fmt"
import k2 "karl2d"

ScreenMode :: enum {
	lobby,
	run,
	characters,
	upgrades,
}

GameState :: struct {
	screenView: ScreenMode,
	run:        RunState,
    ui: ^UIState,
}

RunScreen::enum{
    selectCharacters,
    bossPrep,
    bossFight,
    bossReward,
    hoardFight,
    RunCompletion,
}

RunState :: struct {
    screenView: RunScreen
}

state := GameState{}

main :: proc() {
	init()
	for step() {}
	shutdown()
}
init :: proc() {
	k2.init(1280, 720, "Ghosts Past")
    state.ui=initUI()
}
step :: proc() -> bool {
	if !k2.update() do return false
    k2.clear(k2.LIGHT_BLUE)
	switch state.screenView {
	case .lobby:
		renderLobby()
	case .run:
		renderRun()
	case .characters:
	case .upgrades:
	}
    k2.present()
	return true
}
shutdown :: proc() {
	k2.shutdown()
}
renderLobby :: proc() {
	startUI(state.ui)
	beginLayout(state.ui,.vertical, {.center_Horiz, .center_Vert}, {}, k2.get_screen_size())
	#partial switch doButton(state.ui,"Start Run", 18, [2]f32{3, 3}) {
        case .active: 
            state.screenView=.run
            state.run.screenView=.selectCharacters
	}
	#partial switch doButton(state.ui,"Characters", 18, [2]f32{3, 3}) {
	}
	#partial switch doButton(state.ui,"Upgrades", 18, [2]f32{3, 3}) {
	}
	#partial switch doButton(state.ui,"Save Game", 18, [2]f32{3, 3}) {
	}
	#partial switch doButton(state.ui,"Load Game", 18, [2]f32{3, 3}) {
	}
	endLayout(state.ui,)
	drawUI(state.ui,)
	// k2.draw_text(fmt.tprintf("%v", k2.get_mouse_position()), {100, 100}, 14, k2.DARK_GREEN)
}

renderRun :: proc() {
    switch state.run.screenView{
        case .selectCharacters: renderCharacterSelection()
        case .bossPrep:
        case .bossFight:
        case .bossReward:
        case .hoardFight:
        case .RunCompletion:
    }
}

renderCharacterSelection::proc(){
    startUI(state.ui)
    beginLayout(state.ui,.grid,{.scroll_Vert},{50,50},k2.get_screen_size()-{50,50})
    for i in 0..<200{
        #partial switch doButton(state.ui,fmt.tprintf("Character\n    %v",i),18){}
    }
    endLayout(state.ui,k2.get_mouse_wheel_delta()*4)
    drawUI(state.ui)
}