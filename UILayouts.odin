package ghostspast

import k2 "karl2d"

LayoutType :: enum {
	horizontal,
	vertical,
	grid,
	char343,
}
LayoutOptions :: enum {
	flex_X,
	flex_Y,
	center_Horiz,
	center_Vert,
	scroll_Horiz,
	scroll_Vert,
	right_to_left,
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

beginLayout :: proc(
	uistate: ^UIState,
	type: LayoutType,
	opts: bit_set[LayoutOptions],
	start, size: posF,
) {
	//acts like doButton, but will affect all future do calls until endLayout is called.
	layout := new(Layout, context.temp_allocator)
	layout.elementIDs = make([dynamic]int, context.temp_allocator)
	layout.type = type
	layout.options = opts
	layout.internalSpacing = {2, 2}
	layout.outerSpacing = {1, 1, 1, 1}
	layout.rect = {start.x, start.y, size.x, size.y}
	layout.id = _getID(uistate)
	layout.color = {u8(layout.id) * 30, 30, 30, 100}
	layout.draw = drawLayout

	_addToUINoInteract(uistate, layout)
	layout.usedRect = {
		layout.rect.x + layout.outerSpacing.x,
		layout.rect.y + layout.outerSpacing.y,
		0,
		0,
	}
	append(&uistate.activeLayouts, layout)
	append(&uistate.layoutIDs, layout.id)
}
hotBelongsToLayout :: proc(uistate: ^UIState, layout: ^Layout) -> bool {
	for e in layout.elementIDs {
		if uistate.photID == e {
			return true
		}
		for l in uistate.layoutIDs {
			if e == l {
				if hotBelongsToLayout(uistate, cast(^Layout)uistate.elements[e]) do return true
			}
		}
	}
	return false
}
drawLayout :: proc(uistate: ^UIState, element: ^UIElement) {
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
		shiftY(uistate, layout, shiftBy)
	}
	//TODO: I still need to figure out how to remove elements that are outside of the layout range.
	if .scroll_Horiz in layout.options {
		shiftX(uistate, layout, uistate.scrollProgress[layout.id])
	}
	if .scroll_Vert in layout.options {
		shiftY(uistate, layout, uistate.scrollProgress[layout.id])
	}
	k2.draw_rect(layout.rect, layout.color)
}
shiftX :: proc(uistate: ^UIState, layout: ^Layout, shiftBy: f32) {
	layout.usedRect.x += shiftBy
	for eID in layout.elementIDs {
		uistate.elements[eID].rect.x += shiftBy
		for lID in uistate.layoutIDs {
			if eID == lID {
				shiftX(uistate, cast(^Layout)uistate.elements[eID], shiftBy)
			}
		}
	}
}
shiftY :: proc(uistate: ^UIState, layout: ^Layout, shiftBy: f32) {
	layout.usedRect.y += shiftBy
	for eID in layout.elementIDs {
		uistate.elements[eID].rect.y += shiftBy
		for lID in uistate.layoutIDs {
			if eID == lID {
				shiftX(uistate, cast(^Layout)uistate.elements[eID], shiftBy)
			}
		}
	}
}
endLayout :: proc(uistate: ^UIState, scrollBy: f32 = 0) {
	layout := pop(&uistate.activeLayouts)
	if .scroll_Horiz in layout.options || .scroll_Vert in layout.options {
		if _pointInRect(uistate.mpos, layout.rect) {
			// if hotBelongsToLayout(state.ui, layout) {
			// fmt.printfln("Hovering on layout %v", layout.id)
			state.ui.scrollProgress[layout.id] += scrollBy
		}
	}
}

_addToUILayout :: proc(layout: ^Layout, toAdd: ^UIElement) {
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
	case .grid:
		if layout.usedRect.w + toAdd.rect.w + layout.internalSpacing.x + layout.outerSpacing[2] <=
		   layout.rect.w {
			//can still fit on this row, same as .horizontal
			toAdd.rect = {layout.usedRect.x, layout.usedRect.y, toAdd.rect.w, toAdd.rect.h}
			if len(layout.elementIDs) > 0 {
				toAdd.rect.x += layout.usedRect.w + layout.internalSpacing.x
			}
		} else {
			//need to start a new row which will shift the usedRect down,
			//this can be corrected during the draw phase
			layout.usedRect = {
				layout.usedRect.x,
				layout.usedRect.y + layout.usedRect.h + layout.internalSpacing.y,
				0,
				0,
			}
			toAdd.rect = {layout.usedRect.x, layout.usedRect.y, toAdd.rect.w, toAdd.rect.h}
			if len(layout.elementIDs) > 0 {
				toAdd.rect.y += layout.usedRect.h
			}
		}
	case .char343:
		// create grid that fills in a column of 3, then 4, then 3
		// the left edge, the left side of the middle third, and the left side of the right third are the three column edges
		l := len(layout.elementIDs)
		front := layout.rect.x
		middle := front + layout.rect.w / 3
		back := middle + layout.rect.w / 3
		if .right_to_left in layout.options {
			front, back = back, front
		}
		switch l {
		case 0 ..< 3:
			toAdd.rect.x = front
		case 3 ..< 7:
			toAdd.rect.x = middle
		case:
			toAdd.rect.x = back
		}
		switch l {
		case 0, 7:
			toAdd.rect.y = layout.rect.y + .5 * (.25 * layout.rect.h)
		case 1, 8:
			toAdd.rect.y = layout.rect.y + 1.5 * (.25 * layout.rect.h)
		case 2, 9:
			toAdd.rect.y = layout.rect.y + 2.5 * (.25 * layout.rect.h)
		case:
			toAdd.rect.y = layout.rect.y + f32(l - 3) * (.25 * layout.rect.h)
		}
	}
	_growRect(&layout.usedRect, toAdd.rect)
	append(&layout.elementIDs, toAdd.id)
}
