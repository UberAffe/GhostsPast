package ghostspast

import "core:fmt"
import k2 "karl2d"

UIAction::struct{
    using _: UIElement,
    name: string,
    src: string,
    value: f32,
    targets: string,
}

doActionTLBox::proc(uistate:^UIState,inProgress:bool,action:ActionRecord,chars,enemies:[]FighterStats)-> UIResponseType{
    tlAction:= new(UIAction)
    tlAction.id=_getID(uistate)
    // fmt.printfln("tlID:%v",tlAction.id)
    tlAction.rect={0,0,180,180}
    tlAction.draw=drawActionTLBox
    tlAction.color=k2.RED
    if inProgress do tlAction.color=k2.GREEN
    tlAction.name=fmt.tprint(action.action.name)
    tlAction.value=action.action.value
    if action.source.ally{
        tlAction.src=chars[action.source.index].name
    } else{
        tlAction.src=enemies[action.source.index].name
    }
    _addToUI(uistate,tlAction)
    return .none
}

drawActionTLBox::proc(uistate:^UIState, e: ^UIElement){
    tl:=cast(^UIAction)e
    k2.draw_rect(tl.rect,k2.RED)
    k2.draw_rect({tl.rect.x+2,tl.rect.y+2,tl.rect.w-4,tl.rect.h-4},k2.GRAY)
    k2.draw_text(fmt.tprintf("%v\n%v\n%v",tl.src,tl.value,tl.targets),{tl.rect.x+4,tl.rect.y+4},12,k2.BLACK)
}