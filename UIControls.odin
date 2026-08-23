package ghostspast

import k2 "karl2d"

posF :: [2]f32
posI :: [2]int

UIState :: struct {
	photID, chotID, activeID, lastID: int,
	mpos:                             posF,
	elements:                         [dynamic]^UIElement,
	activeLayouts:                    [dynamic]^Layout,
	layoutIDs:                        [dynamic]int,
	scrollProgress:                   map[int]f32,
}

UIElement :: struct {
	id:    int,
	rect:  k2.Rect,
	draw:  proc(_: ^UIState, _: ^UIElement),
	color: k2.Color,
	//sprite data
	//draw data
}
Button :: struct {
	using _:    UIElement,
	// type: ButtonType,
	// options: bit_set[ButtonOptions],
	text:       string,
	textColor:  k2.Color,
	fontSize:   f32,
	font:       k2.Font,
	background: k2.Color,
}

UIResponseType :: enum {
	none,
	hover,
	active,
}

/** 
    This creates a new UIState that can be used independent or in
    parallel with other UIStates. This is particularly useful if
    there are multiple screens that you want to maintain a scroll
    position for.
**/
initUI :: proc(allocator := context.allocator) -> ^UIState {
	uistate := new(UIState, allocator)
	uistate.elements = make([dynamic]^UIElement, allocator)
	uistate.activeLayouts = make([dynamic]^Layout, allocator)
	uistate.layoutIDs = make([dynamic]int, allocator)
	uistate.scrollProgress = make(map[int]f32, allocator)
	return uistate
}
/**
    This should be called when a UIState is no longer needed.
    This does not need to be called at the end of a program.
**/
destroyUI :: proc(uistate: ^UIState) {
	free(&uistate.layoutIDs)
	free(&uistate.activeLayouts)
	free(&uistate.elements)
	free(&uistate.scrollProgress)
	free(uistate)
}
/**
    This should be called at the start of each frame before
    any ui elements are created.
**/
startUI :: proc(uistate: ^UIState) {
	clear(&uistate.elements)
	clear(&uistate.activeLayouts)
	clear(&uistate.layoutIDs)
	uistate.photID = uistate.chotID
	uistate.chotID = -1
	uistate.lastID = -1
	uistate.mpos = k2.get_mouse_position()
}
/**
    This should be called after all ui elements that are desired
    in a given frame. Depending on layout options selected this
    may shift the positions of elements around, so do not rely
    on any rect.xy values until after this function.
**/
drawUI :: proc(uistate: ^UIState) {
	for e in uistate.elements {
		e.draw(uistate, e)
		// some rectangles change during the draw call
		// so the check of if the mouse is over that rect needs to happen here
		if _pointInRect(uistate.mpos, e.rect) {
			_setHot(uistate, e.id)
		}
	}
}
/**
    This can be called to clear out the scroll progress for a ui.
**/
clearScrolls::proc(uistate:^UIState){
    clear(&uistate.scrollProgress)
}


/**
    These functions should only be called from within other UI operations
**/

_getID :: proc(uistate: ^UIState) -> int {
	uistate.lastID += 1
	return uistate.lastID
}
_isActive :: proc(uistate: ^UIState, id: int) -> bool {return uistate.activeID == id}
_isHot :: proc(uistate: ^UIState, id: int) -> bool {return uistate.photID == id}
_setActive :: proc(uistate: ^UIState, id: int) {uistate.activeID = id}
_setInactive :: proc(uistate: ^UIState) {uistate.activeID = -1}
_setHot :: proc(uistate: ^UIState, id: int) {uistate.chotID = id}
_growRect :: proc(o: ^k2.Rect, a: k2.Rect) {
	if a.x + a.w > o.x + o.w {
		o.w = a.x + a.w - o.x
	}
	if a.y + a.h > o.y + o.h {
		o.h = a.y + a.h - o.y
	}
}
_addToUI :: proc(uistate: ^UIState, toAdd: ^UIElement){
	layoutID := len(uistate.activeLayouts) - 1
	//if a layout is active, use it
	if layoutID >= 0 {
		_addToUILayout(uistate.activeLayouts[layoutID],toAdd)
	}
	append(&uistate.elements, toAdd)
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