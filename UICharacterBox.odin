package ghostspast

import k2 "karl2d"

CharacterBox::struct{
    using _: UIElement,
    fullTexName: string,
	name: string,
	hidden: bool,
}

doCharacterBox :: proc(uistate:^UIState,char: Character) -> UIResponseType {
	cbox := new(CharacterBox, context.temp_allocator)
	cbox.rect = {0,0, 104, 104}
	cbox.id = _getID(uistate)
	cbox.draw = _drawCharBox
	cbox.color = k2.DARK_BLUE
    if .selected in char.flags do cbox.color= k2.RED
	if !(.unlocked in char.flags) do cbox.hidden=true
	cbox.name = char.name
	cbox.fullTexName = char.full
	_addToUI(uistate, cbox)
	//active is checked before hot to ensure that a full frame was processed and the topmost element in that position is activated.
	if _isActive(uistate, cbox.id) {
		_setInactive(uistate)
		return .active
	} else if _isHot(uistate, cbox.id) {
		if k2.mouse_button_went_up(.Left) do _setActive(uistate, cbox.id)
		return .hover
	}
	return .none
}

_drawCharBox :: proc(uistate: ^UIState, element: ^UIElement) {
	cbox := cast(^CharacterBox)element
	k2.draw_rect_outline(cbox.rect, 2, cbox.color)
	tint:=k2.WHITE
	if cbox.hidden do tint=k2.BLACK
	k2.draw_texture(charHeadshotTextures[cbox.fullTexName],{cbox.rect.x+2,cbox.rect.y+2}, tint=tint)
	if cbox.name != "" {
		k2.draw_text(
			cbox.name,
			{cbox.rect.x + 2, cbox.rect.y + 2},
			14,
			k2.BLACK,
		)
	}
}