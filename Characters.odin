package ghostspast

import k2 "karl2d"

CharacterFlags :: enum {
	unlocked,
	selected,
	ghosted,
}
Character :: struct {
	name:        string,
	flags:       bit_set[CharacterFlags],
	description: string,
	full:        string,
	headshot:    string,
}
FighterStats :: struct {
	maxHealth:     f32,
	currentHealth: f32,
	nextAttack:    f32,
	attacks:       [dynamic;30]Attack,
}
characters := []Character {
	{"Aara", {.unlocked}, "Storm Wing", "Aara.png", ""},
	{"Alviro", {.unlocked}, "Laughing Flame", "Alviro.png", ""},
	{"Arrot", {.unlocked}, "Arrot", "Arrot.png", ""},
	{"Corben", {.unlocked}, "Pirate Bane", "Corben.png", ""},
	{"Cypress", {}, "Fallen Souls", "Cypress.png", ""},
	{"Genasi_Man", {.unlocked}, "Genasi_Man", "Genasi_Man.png", ""},
	{"Jakala", {.unlocked}, "Jakala", "Jakala.png", ""},
	{"Nathan", {}, "Nathan", "Nathan.png", ""},
	{"Nepheline", {.unlocked}, "Nepheline", "Nepheline.png", ""},
	{"Sorashana", {.unlocked}, "Sorashana", "Sorashana.png", ""},
}
getCharBaseLine :: proc {
	_getCharBaseline,
}
_getCharBaseline :: proc(name: string) -> FighterStats {
	switch name {
	case "Aara":
		//                  mhp,chp,firstattack, attacks: name,damage,targets,cd,soonestNext
		return FighterStats{12, 12, 2, {{"Talon strike", 3.5, 1, 6}}}
	case "Alviro":
		return FighterStats{10,10,3,{{"Fire bolt",5,1,7},{"Claw slash",2,1,6}}}
	case "Arrot":
		return FighterStats{16,16,4.5,{{"Smash",4,1,6.5}}}
	case "Corben":
		return FighterStats{14,14,2.5,{{"Dancing cut",3.5,1,6}}}
	case "Cypress":
		return FighterStats{16,16,5,{{"Gauntlet punch",5,1,.5},{"Echo punch",1,1,7}}}
	case "Genasi_Man":
		return FighterStats{}
	case "Jakala":
		return FighterStats{10,10,4,{{"Color spray",2,2,5}}}
	case "Nathan":
		return FighterStats{}
	case "Nepheline":
		return FighterStats{}
	case "Sorashana":
		return FighterStats{}
	}
	return {}
}
_fullCharacterAssets := #load_directory("/assets/fullsize/")
fullCharacterTextures: map[string]k2.Texture
_charHeadshotAssets := #load_directory("/assets/headshot/")
charHeadshotTextures: map[string]k2.Texture

initCharacters :: proc() {
	fullCharacterTextures = make(map[string]k2.Texture)
	for a in _fullCharacterAssets {
		fullCharacterTextures[a.name] = k2.load_texture_from_bytes(a.data)
	}
	charHeadshotTextures = make(map[string]k2.Texture)
	for a in _charHeadshotAssets {
		charHeadshotTextures[a.name] = k2.load_texture_from_bytes(a.data)
	}
}
