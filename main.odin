package ghostspast

import "core:math"
import "core:math/rand"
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
    screenView: RunScreen,
    characters: [dynamic;20]Character,
    ghostRewards: [dynamic]GhostReward,
    bossFights: [dynamic]^BossFight,
}

BossFight::struct{
    boss: Boss,
    boons: [dynamic;5]Boon,
    chosen: int,
    characterAdvancements: [dynamic]CharacterAdvancement
}

Boss::struct{
    name: string,
    hpMax: f32,
    hpCurrent:f32,
    attacks: [dynamic;20]Attack,
    cooldown: f32,
    soonestNext: f32,
}

Attack::struct{
    name: string,
    damage: f32,
    targets: int,
    coolDown: f32,
}

BossFightResult::enum{
    inprogress,
    success,
    fail,
}

CharacterAdvancement::struct{
    charIndex: int,
    advancementID: int,
}

Boon::struct{}

GhostReward::struct{
    resources:int,
    received:bool,
    duration: f32,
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
    initCharacters()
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
            prepareForRun()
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
        case .bossPrep: renderBossPrep()
        case .bossFight: renderBossFight()
        case .bossReward: renderBossRewards()
        case .hoardFight: renderHoardFight()
        case .RunCompletion: renderRunComplete()
    }
}

renderCharacterSelection::proc(){
    startUI(state.ui)
    ss:=k2.get_screen_size()-{40,40}
    beginLayout(state.ui,.vertical,{},{20,20},ss)
    beginLayout(state.ui,.horizontal,{.center_Horiz},{},{ss.x,100})
    #partial switch doButton(state.ui,"Back to Lobby",16){
        case .active:
            state.screenView=.lobby
    }
    #partial switch doButton(state.ui,"Continue",16){
        case .active:
            if len(state.run.characters)>0 && len(state.run.characters)<5{
                state.run.screenView= .bossFight
                generateNextBossFight()
            }
    }
    endLayout(state.ui)
    beginLayout(state.ui,.grid,{.scroll_Vert,.center_Horiz},{},ss)
    for &char in characters{
        #partial switch doCharacterBox(state.ui,char){
            case .hover: showToolTip(state.ui,char.description)
            case .active:
                if .selected in char.flags{
                    char.flags-={.selected}
                    for c, i in state.run.characters{
                        if c.name==char.name {
                            unordered_remove(&state.run.characters,i)
                            break
                        } 
                    }
                    
                } else{
                    char.flags+={.selected}
                    append(&state.run.characters, char)
                }
        }
    }
    endLayout(state.ui,k2.get_mouse_wheel_delta()*4)
    endLayout(state.ui)
    drawUI(state.ui)
}

renderBossPrep::proc(){}
renderBossFight::proc(){}
renderBossRewards::proc(){}
renderHoardFight::proc(){}
renderRunComplete::proc(){}

prepareForRun::proc(){
    clear(&state.run.characters)
    state.run.screenView=.selectCharacters
}

generateNextBossFight::proc(allocator:=context.allocator){
    bf:=new(BossFight,allocator)
    append(&state.run.bossFights, bf)
    numFights:=f32(len(state.run.bossFights))
    min:=5*numFights*numFights
    max:=max(math.pow(f32(8),numFights),min*2)
    scale:=rand.float32_range(min,max)
}