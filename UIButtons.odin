package ghostspast

import k2 "karl2d"

doButton :: proc {
	_doButtonAll,
	_doButtonSizeAndText,
}
_doButtonSizeAndText :: proc(
	uistate: ^UIState,
	text: string,
	fontSize: f32 = 12,
	padding: [2]f32 = {3, 3},
	textColor: k2.Color = k2.RED,
	font: k2.Font = k2.FONT_DEFAULT,
) -> UIResponseType {
	return _doButtonAll(
		uistate,
		{},
		k2.measure_text(text, fontSize) + 2 * padding,
		text,
		fontSize,
		padding,
		textColor,
		font,
	)
}
_doButtonAll :: proc(
	uistate: ^UIState,
	pos, size: posF,
	text: string,
	fontSize: f32 = 12,
	padding: [2]f32 = {3, 3},
	textColor: k2.Color = k2.RED,
	font: k2.Font = k2.FONT_DEFAULT,
) -> UIResponseType {
	button := new(Button, context.temp_allocator)
	button.rect = {pos.x, pos.y, size.x, size.y}
	button.id = _getID(uistate)
	button.draw = _drawButton
	button.color = k2.DARK_BLUE
	button.text = text
	button.fontSize = fontSize
	button.textColor = textColor
	button.font = font
	_addToUI(uistate, button)
	//active is checked before hot to ensure that a full frame was processed and the topmost element in that position is activated.
	if _isActive(uistate, button.id) {
		_setInactive(uistate)
		return .active
	} else if _isHot(uistate, button.id) {
		if k2.mouse_button_went_up(.Left) do _setActive(uistate, button.id)
		return .hover
	}
	return .none
}
_drawButton :: proc(uistate: ^UIState, element: ^UIElement) {
	button := cast(^Button)element
	k2.draw_rect_outline(button.rect, 2, button.color)
	if button.text != "" {
		k2.draw_text(
			button.text,
			{button.rect.x + 2, button.rect.y + 2},
			button.fontSize,
			button.textColor,
			button.font,
		)
	}
}