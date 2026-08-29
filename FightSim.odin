package ghostspast

import "core:math/linalg"
import "core:fmt"
import "core:math/rand"
import "core:math"
import "core:slice"
import "core:sort"
ActionName :: enum {
	TalonStrike,
	Smash,
	Heal,
}

Action :: struct {
	name:     ActionName,
	value:    f32,
	cooldown: f32,
	windup:   f32,
	recovery: f32,
	lastUse:  f32,
}

ActionRecord :: struct {
	action:    Action,
	source:    Target,
	startStep: f32,
	endStep:   f32,
	outcomes:  [dynamic; 20]Outcome,
}

Outcome :: struct {
	target:  Target,
	deltaHP: f32,
}

CombatSim :: struct {
	actionSequence: [dynamic]ActionRecord,
	complete:       bool,
	win:            bool,
}


indexableAction :: struct {
	fighterIndex: int,
	priority:     f32,
	actionIndex:  int,
	nextUse:      f32,
	ally:         bool,
}

Target :: struct {
	index: int,
	ally:  bool,
}

Boss :: FighterStats

sortIndexableAction :: proc(f, s: indexableAction) -> int {
	if f.nextUse < s.nextUse do return -1
	if f.nextUse > s.nextUse do return 1
	if f.priority > s.priority do return -1
	return 0
}
simulateBossFight :: proc(charStats: []FighterStats, bf: ^BossFight) {
    cs:= bf.sim
	deadC := 0
	deadE := 0
	cCount := len(charStats)
	eCount := len(bf.boss)
	orderedActions := [dynamic; 200]indexableAction{}
	// get every possible action in one list and do an initial sort
	for f, i in charStats {
		nextTS := f.nextAttack
		for a, j in f.attacks {
			append(&orderedActions, indexableAction{i, f.nextAttack, j, nextTS, true})
			nextTS = nextTS + a.windup + a.recovery
		}
	}
	for f, i in bf.boss {
		nextTS := f.nextAttack
		for a, j in f.attacks {
			append(&orderedActions, indexableAction{i, f.nextAttack, j, nextTS, false})
			nextTS = nextTS + a.windup + a.recovery
		}
	}
    // slice.sort_by()
    fmt.println(orderedActions[:])
	sort.quick_sort_proc(orderedActions[:], sortIndexableAction)
	//now all of the possible actions should be in the correct order
	//use the first item in the list, and save the record
	//determine if the fight should end or continue
	//resort the orderedActions
	for true {
        fmt.println(orderedActions[:])
		ar, cD, eD := doAction(orderedActions[0], charStats, bf.boss[:])
		append(&cs.actionSequence, ar)
		deadC += cD
		deadE += eD
		//check if one side is fully dead
		if cCount == deadC {
			break
		}
		if eCount == deadE {
			cs.win = true
			break
		}
		//if we haven't exited yet, then sort for the next action
		orderedActions[0].nextUse = ar.endStep + ar.action.cooldown
		sort.bubble_sort_proc(orderedActions[:], sortIndexableAction)
	}
	cs.complete = true
}

doAction :: proc(
	nextAction: indexableAction,
	chars, enemies: []FighterStats,
) -> (
	ActionRecord,
	int,
	int,
) {
	ar := ActionRecord{}
	ar.startStep = nextAction.nextUse
	ar.source = Target{nextAction.fighterIndex, nextAction.ally}
	cDeaths := 0
	eDeaths := 0
	if nextAction.ally {
		ar.action = chars[nextAction.fighterIndex].attacks[nextAction.actionIndex]
	} else {
		ar.action = enemies[nextAction.fighterIndex].attacks[nextAction.actionIndex]
	}
	ar.endStep = ar.startStep + ar.action.windup + ar.action.recovery
	//now actually determine the outcomes and apply the effects
	//using highly simplified logic for now.
    targets:=1
	if nextAction.ally {
		for &c, i in enemies {
			if c.damageTaken < c.maxHealth {
				c.damageTaken += ar.action.value
                append(&ar.outcomes,Outcome{Target{i, false},ar.action.value})
				if c.damageTaken >= c.maxHealth do eDeaths += 1
                targets-=1
                if targets==0 do break
			}
		}
	} else{
       for &c, i in chars {
			if c.damageTaken < c.maxHealth {
				c.damageTaken += ar.action.value
                append(&ar.outcomes,Outcome{Target{i, false},ar.action.value})
				if c.damageTaken >= c.maxHealth do cDeaths += 1
                targets-=1
                if targets==0 do break
			}
		} 
    }


	return ar, cDeaths, eDeaths
}

/**
    Creates the bosses that will be present in the next fight and appends to
    the list of boss fights.
**/
generateNextBossFight::proc(allocator:=context.allocator){
    bf:=BossFight{}
    //given the fight number scale the difficulty
    numFights:=f32(len(state.run.bossFights))
    //min is 5*(fightcount)
    min:=math.pow(1.1,numFights)+6.9
    //max is at least 2xmin and scales up to 8^(fightcount)
    max:=math.pow(1.3,numFights)+8.7
    scale:=rand.float32_range(min,max)
    //enemy count and split
    count:=int(rand.float32_range(1,2+numFights/3))
    count= math.min(count, 10)
    scale=scale/f32(count)
    bossStats:= make([dynamic]FighterStats,allocator)
    bossVisuals:= make([dynamic]BossInfo,allocator)
    for i in 0..<count{
        //create a boss at the associated scale
        hp:= rand.float32_range(.6,.8)*scale
        attackCount:= int(rand.float32_range(1+numFights/3,3+numFights/3))
        bs:=FighterStats{}
        bs.maxHealth=hp
        bs.name=fmt.tprintf("bossman %v",i)
        bs.nextAttack=3.1+f32(i)
        for j in 0..<attackCount{
            effectiveness:= rand.float32()
            damage:= linalg.lerp(1+numFights,numFights*1.5+2,effectiveness)
            append(&bs.attacks,Action{.TalonStrike,damage,6,4,2,0})
        }
        append(&bossStats,bs)
        bi:=BossInfo{}
        append(&bossVisuals,bi)
    }
    bf.boss=bossStats[:]
    append(&state.run.bossFights, bf)
}
