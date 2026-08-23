package ghostspast

import "core:strings"
import "core:fmt"
import k2 "karl2d"

posF :: [2]f32
posI :: [2]int

UIState :: struct {
	photID, chotID, layer, activeID, lastID: int,
	mpos:                                    posF,
	elements:                                [dynamic]^UIElement,
	activeLayouts:                           [dynamic]^Layout,
	layoutIDs:                               [dynamic]int,
}

UIElement :: struct {
	id:    int,
	rect:  k2.Rect,
	draw:  proc(_:^UIState, _: ^UIElement),
	color: k2.Color,
	//sprite data
	//draw data
}
Button :: struct {
    using _:    UIElement,
    // type: ButtonType,
    // options: bit_set[ButtonOptions],
    text: string,
    textColor: k2.Color,
    fontSize:f32,
    font: k2.Font,
    background:k2.Color,

}
LayoutType :: enum {
	horizontal,
	vertical,
}
LayoutOptions :: enum {
	flex_X,
	flex_Y,
	center_Horiz,
	center_Vert,
}
Layout :: struct {
	using _:         UIElement,
	type:            LayoutType,
	options:         bit_set[LayoutOptions],
	outerSpacing:    [4]f32,
	internalSpacing: [2]f32,
	usedRect:        k2.Rect,
	elementIDs:      [dynamic]int,
}
UIResponseType :: enum {
	none,
	hover,
	active,
}

// uistate := UIState{}

_isActive :: proc(uistate:^UIState, id: int) -> bool {return uistate.activeID == id}
_isHot :: proc(uistate:^UIState, id: int) -> bool {return uistate.photID == id}
_setActive :: proc(uistate:^UIState, id: int) {uistate.activeID = id}
_setInactive :: proc(uistate:^UIState) {uistate.activeID = -1}
_setHot :: proc(uistate:^UIState, id, layer: int) {
	if uistate.layer < layer {
		uistate.layer = layer
		uistate.chotID = id
		// fmt.printfln("set hot to: %v",id)
	}
}
_growRect :: proc(o: ^k2.Rect, a: k2.Rect) {
	if a.x + a.w > o.x + o.w {
		o.w = a.x + a.w - o.x
	}
	if a.y + a.h > o.y + o.h {
		o.h = a.y + a.h - o.y
	}
}
_addToUI :: proc(uistate:^UIState, toAdd: ^UIElement) -> int {
	layoutID := len(uistate.activeLayouts) - 1
	//if a layout is present, use it
	if layoutID >= 0 {
		layout := uistate.activeLayouts[layoutID]
		switch layout.type {
		case .horizontal:
			toAdd.rect = {layout.usedRect.x, layout.usedRect.y, toAdd.rect.w, toAdd.rect.h}
			if len(layout.elementIDs) > 0 {
				toAdd.rect.x += layout.usedRect.w + layout.internalSpacing.x
			}
		case .vertical:
			toAdd.rect = {layout.usedRect.x, layout.usedRect.y, toAdd.rect.w, toAdd.rect.h}
			if len(layout.elementIDs) > 0 {
				toAdd.rect.y += layout.usedRect.h + layout.internalSpacing.y
			}
		}
		_growRect(&layout.usedRect, toAdd.rect)
		append(&layout.elementIDs, toAdd.id)
	}
	append(&uistate.elements, toAdd)
	return layoutID
}
_pointInRect :: proc {
	_pointInRectF,
	_pointInRectI,
}
_pointInRectF :: proc(point: posF, rect: k2.Rect) -> bool {
	return(
		point.x >= rect.x &&
		point.x <= rect.x + rect.w &&
		point.y <= rect.y + rect.h &&
		point.y >= rect.y \
	)
}
_pointInRectI :: proc(point: posI, rect: k2.Rect) -> bool {
	return _pointInRectF(cast(posF)point, rect)
}
initUI :: proc(allocator:=context.allocator) -> ^UIState {
    uistate:= new(UIState,allocator)
	uistate.elements = make([dynamic]^UIElement,allocator)
	uistate.activeLayouts = make([dynamic]^Layout,allocator)
	uistate.layoutIDs = make([dynamic]int,allocator)
    return uistate
}
destroyUI :: proc(uistate:^UIState){
    free(&uistate.layoutIDs)
    free(&uistate.activeLayouts)
    free(&uistate.elements)
    free(uistate)
}
startUI :: proc(uistate:^UIState) {
	clear(&uistate.elements)
	clear(&uistate.activeLayouts)
	clear(&uistate.layoutIDs)
	uistate.photID = uistate.chotID
	uistate.chotID = -1
	uistate.layer = -1
	uistate.lastID = -1
	uistate.mpos = k2.get_mouse_position()
}
drawUI :: proc(uistate:^UIState) {
	for e in uistate.elements {
		e.draw(uistate,e)
	}
}
beginLayout :: proc(uistate:^UIState, type: LayoutType, opts: bit_set[LayoutOptions], start, size: posF) {
	//acts like doButton, but will affect all future do calls until endLayout is called.
	layout := new(Layout, context.temp_allocator)
	layout.elementIDs = make([dynamic]int, context.temp_allocator)
	layout.type = type
	layout.options = opts
	layout.internalSpacing = {2, 2}
	layout.outerSpacing = {1, 1, 1, 1}
	layout.rect = {start.x, start.y, size.x, size.y}
	layout.id = getID(uistate)
	layout.color = {u8(layout.id) * 30, 30, 30, 100}
	layout.draw = drawLayout

	_addToUI(uistate,layout)
	layout.usedRect = {
		layout.rect.x + layout.outerSpacing.x,
		layout.rect.y + layout.outerSpacing.y,
		0,
		0,
	}
	append(&uistate.activeLayouts, layout)
}
drawLayout :: proc(uistate:^UIState, element: ^UIElement) {
	layout := cast(^Layout)element
	//fix child rects
	if .center_Horiz in layout.options {
		idealStartX := (layout.rect.w - layout.usedRect.w) / 2 + layout.rect.x
		shiftBy := idealStartX - layout.usedRect.x
		shiftX(uistate, layout, shiftBy)
	}
	if .center_Vert in layout.options {
		idealStartY := (layout.rect.h - layout.usedRect.h) / 2 + layout.rect.y
		shiftBy := idealStartY - layout.usedRect.y
		shiftY(uistate,layout, shiftBy)
	}
	k2.draw_rect(layout.usedRect, layout.color)
}
shiftX :: proc(uistate:^UIState, layout: ^Layout, shiftBy: f32) {
	layout.usedRect.x += shiftBy
	for eID in layout.elementIDs {
		uistate.elements[eID].rect.x += shiftBy
		for lID in uistate.layoutIDs {
			if eID == lID {
				shiftX(uistate,cast(^Layout)uistate.elements[eID], shiftBy)
			}
		}
	}
}
shiftY :: proc(uistate:^UIState, layout: ^Layout, shiftBy: f32) {
	layout.usedRect.y += shiftBy
	for eID in layout.elementIDs {
		uistate.elements[eID].rect.y += shiftBy
		for lID in uistate.layoutIDs {
			if eID == lID {
				shiftX(uistate,cast(^Layout)uistate.elements[eID], shiftBy)
			}
		}
	}
}
endLayout :: proc(uistate:^UIState) {
	pop(&uistate.activeLayouts)
}
getID :: proc(uistate:^UIState) -> int {
	uistate.lastID += 1
	return uistate.lastID
}
doButton :: proc {
	_doButtonAll,
	_doButtonSizeAndText,
}
_doButtonSizeAndText :: proc(uistate:^UIState, text: string, fontSize:f32=12,padding:[2]f32={3,3},textColor:k2.Color=k2.RED,font: k2.Font=k2.FONT_DEFAULT) -> UIResponseType {
    return _doButtonAll(
        uistate,
		{},
		k2.measure_text(text,fontSize)+2*padding,
		text,
        fontSize,
        padding,
        textColor,
        font
	)
}
_doButtonAll :: proc(uistate:^UIState, pos, size: posF, text: string, fontSize:f32=12,padding:[2]f32={3,3},textColor:k2.Color=k2.RED, font: k2.Font=k2.FONT_DEFAULT) -> UIResponseType {
	button := new(Button, context.temp_allocator)
	button.rect = {pos.x, pos.y, size.x, size.y}
	button.id = getID(uistate)
	button.draw = _drawButton
	button.color = k2.DARK_BLUE
	button.text = text
    button.fontSize=fontSize
    button.textColor=textColor
    button.font=font
	layer := _addToUI(uistate,button)
	//active is checked before hot to ensure that a full frame was processed and the topmost element in that position is activated.
	if _isActive(uistate,button.id) {
		_setInactive(uistate,)
		return .active
	} else if _isHot(uistate,button.id) {
		if k2.mouse_button_went_up(.Left) do _setActive(uistate,button.id)
		return .hover
	}
	if _pointInRect(uistate.mpos, button.rect) {
		_setHot(uistate,button.id, layer)
	}
	return .none
}
_drawButton :: proc(uistate: ^UIState, element: ^UIElement) {
    button:= cast(^Button)element
	k2.draw_rect_outline(button.rect, 2, button.color)
	if button.text != "" {
		k2.draw_text(button.text, {button.rect.x + 2, button.rect.y + 2}, button.fontSize, button.textColor, button.font)
	}
}
