export type fnType = (... data:Array<Object>)=>void

export class EventBus{
  static eventMap:Map<string,Array<Object>> = new Map<string,Array<Object>>()

  /*
  * 订阅
   */
  static on (fnName:string,fn:fnType){
    let fnList:Array<fnType> = EventBus.eventMap[fnName]
    if(fnList == null){
      EventBus.eventMap[fnName] = [fn]
    }else{
      EventBus.eventMap[fnName].push(fn)
    }
  } // end function on


  /*
  * 取消订阅
   */
  static off (fnName:string){
    let fnList:Array<fnType> = EventBus.eventMap[fnName]
    if(fnList != null){
      // 这里必须把空数组写回去；只调用 slice 不会真正清空原来的监听列表。
      EventBus.eventMap[fnName] = []
    }
  } // end function off

  /**
   * 调用
   * @param fnName
   * @param data
   */
  static  emit(fnName:string,... data:Array<Object>) {
    let fnList: Array<fnType> = EventBus.eventMap[fnName]
    if (fnList != null) {
      fnList.forEach((item: fnType, index) => {
        item(...data)
      })
    } // end function emit
  }
}
