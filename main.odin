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
	ui:         ^UIState,
}

RunScreen :: enum {
	selectCharacters,
	bossPrep,
	bossFight,
	bossReward,
	hoardFight,
	RunCompletion,
}

RunState :: struct {
	timeSteps:      f32,
	speed:          f32,
	screenView:     RunScreen,
	characters:     [dynamic; 10]Character,
	stats:          [dynamic; 10]FighterStats,
	currentActions: [dynamic; 10]ActionRecord,
	ghostRewards:   [dynamic]GhostReward,
	bossFights:     [dynamic]BossFight,
}

BossFight :: struct {
	boss:                  []FighterStats,
	boons:                 []Boon,
	chosen:                int,
	characterAdvancements: []CharacterAdvancement,
	sim:                   ^CombatSim,
}


Attack :: struct {
	name:     string,
	damage:   f32,
	targets:  int,
	coolDown: f32,
}

CharacterAdvancement :: struct {
	charIndex:     int,
	advancementID: int,
}

Boon :: struct {}

GhostReward :: struct {
	resources: int,
	received:  bool,
	duration:  f32,
}

state := GameState{}

main :: proc() {
	init()
	for step() {}
	shutdown()
}
init :: proc() {
	k2.init(1280, 720, "Ghosts Past")
	state.ui = initUI()
	initCharacters()
	state.run.bossFights = make([dynamic]BossFight)
	state.run.ghostRewards = make([dynamic]GhostReward)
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
	beginLayout(state.ui, .vertical, {.center_Horiz, .center_Vert}, {}, k2.get_screen_size())
	#partial switch doButton(state.ui, "Start Run", 18, [2]f32{3, 3}) {
	case .active:
		state.screenView = .run
		prepareForRun()
	}
	#partial switch doButton(state.ui, "Characters", 18, [2]f32{3, 3}) {
	}
	#partial switch doButton(state.ui, "Upgrades", 18, [2]f32{3, 3}) {
	}
	#partial switch doButton(state.ui, "Save Game", 18, [2]f32{3, 3}) {
	}
	#partial switch doButton(state.ui, "Load Game", 18, [2]f32{3, 3}) {
	}
	endLayout(state.ui)
	drawUI(state.ui)
	// k2.draw_text(fmt.tprintf("%v", k2.get_mouse_position()), {100, 100}, 14, k2.DARK_GREEN)
}

renderRun :: proc() {
	switch state.run.screenView {
	case .selectCharacters:
		renderCharacterSelection()
	case .bossPrep:
		renderBossPrep()
	case .bossFight:
		renderBossFight()
	case .bossReward:
		renderBossRewards()
	case .hoardFight:
		renderHoardFight()
	case .RunCompletion:
		renderRunComplete()
	}
}

renderCharacterSelection :: proc() {
	startUI(state.ui)
	ss := k2.get_screen_size() - {40, 40}
	beginLayout(state.ui, .vertical, {}, {20, 20}, ss)
	beginLayout(state.ui, .horizontal, {.center_Horiz}, {}, {ss.x, 100})
	#partial switch doButton(state.ui, "Back to Lobby", 16) {
	case .active:
		state.screenView = .lobby
	}
	#partial switch doButton(state.ui, "Continue", 16) {
	case .active:
		if len(state.run.characters) > 0 && len(state.run.characters) < 5 {
			state.run.screenView = .bossFight
			for c in state.run.characters {
				append(&state.run.stats, getCharBaseLine(c.name))
			}
			startBossFight()
		}
	}
	endLayout(state.ui)
	beginLayout(state.ui, .grid, {.scroll_Vert, .center_Horiz}, {}, ss)
	for &char in characters {
		#partial switch doCharacterBox(state.ui, char) {
		case .hover:
			showToolTip(state.ui, char.description)
		case .active:
			if .selected in char.flags {
				char.flags -= {.selected}
				for c, i in state.run.characters {
					if c.name == char.name {
						unordered_remove(&state.run.characters, i)
						break
					}
				}

			} else if len(state.run.characters) < 3 {
				char.flags += {.selected}
				append(&state.run.characters, char)
			}
		}
	}
	endLayout(state.ui, k2.get_mouse_wheel_delta() * 8)
	endLayout(state.ui)
	drawUI(state.ui)
}

renderBossPrep :: proc() {}
renderBossFight :: proc() {
	// fmt.printfln("rendering fight at %v",state.run.timeSteps)
	bf := state.run.bossFights[len(state.run.bossFights) - 1]
	startUI(state.ui)
	//draw the action feed
	ss := k2.get_screen_size()
	beginLayout(
		state.ui,
		.horizontal,
		{.center_Horiz, .scroll_Horiz},
		{20, ss.y - 220},
		{ss.x - 40, 200},
	)
	clear(&state.run.currentActions)
	for action in bf.sim.actionSequence {
		if action.startStep <= state.run.timeSteps {
            isCurrent:= action.startStep <= state.run.timeSteps && action.endStep >= state.run.timeSteps
            if isCurrent do append(&state.run.currentActions, action)
			#partial switch doActionTLBox(
				state.ui,
				isCurrent,
				action,
				state.run.stats[:],
				bf.boss,
			) {}
		}
	}
	endLayout(state.ui, k2.get_mouse_wheel_delta() * 8)
	drawUI(state.ui)
	drawFighters()
	state.run.timeSteps += k2.get_frame_time() * state.run.speed
}
renderBossRewards :: proc() {}
renderHoardFight :: proc() {}
renderRunComplete :: proc() {}

prepareForRun :: proc() {
	clear(&state.run.characters)
	clear(&state.run.bossFights)
	clear(&state.run.ghostRewards)
	state.run.screenView = .selectCharacters
	state.run.timeSteps = 0
	state.run.speed = 1
}

startBossFight :: proc() {
	generateNextBossFight()
	bf := &state.run.bossFights[len(state.run.bossFights) - 1]
	bf.sim = new(CombatSim)
	simulateBossFight(state.run.stats[:], bf)
	fmt.println("simulation Complete")
}

drawFighters :: proc() {
    beginLayout(state.ui,.char343,{.right_to_left},{},{})
    for c in state.run.stats{
        
    }
    endLayout(state.ui)
}
