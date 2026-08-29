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
	name:        string,
	maxHealth:   f32,
	damageTaken: f32,
	nextAttack:  f32,
	attacks:     [dynamic; 30]Action,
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
		//                mhp,chp,firstattack, attacks: name,damage,targets,cd
		return FighterStats{"Aara", 12, 0, 2, {Action{.TalonStrike, 3.5, 4, 3, 1, 0}}}
	case "Alviro":
		return FighterStats{"Alviro", 10, 0, 3, {}}
	case "Arrot":
		return FighterStats{"Arrot", 16, 0, 4.5, {}}
	case "Corben":
		return FighterStats{"Corben", 14, 0, 2.5, {}}
	case "Cypress":
		return FighterStats{"Cypress", 16, 0, 5, {}}
	case "Genasi_Man":
		return FighterStats{}
	case "Jakala":
		return FighterStats{"Jakala", 10, 0, 4, {}}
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

doFightCharacter::proc(uistate:^UIState, char:FighterStats)-> UIResponseType{
    uiFighter:= new(UIElement,context.temp_allocator)
    uiFighter.draw=drawFightCharacter
    return _addtoUIInteract(uistate, uiFighter)
}

drawFightCharacter::proc(uistate:^UIState, element:^UIElement){
    fighter:= cast(^UIFighter)element
}

UIFighter::struct{
    using _: UIElement,
}