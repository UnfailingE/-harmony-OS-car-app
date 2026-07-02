import { SvgImgLabel, SVG_BUS, SVG_HOME, SVG_ME, SVG_RFL, SVG_TIRE, SVG_UNTITLED } from '../components/SvgIcon'
import { TabMe } from '../components/TabMe'
import { http, webSocket } from '@kit.NetworkKit'
import { CarInfoEntity, HTTP_BASE, UserInfoEntity, WS_BASE } from '../model/Entity'
import { EventBus } from '../model/EventBus'
import { TabHome } from '../components/TabHome'
import { TabBus } from '../components/TabBus'
import { TabTire } from '../components/TabTire'
import { TabLight } from '../components/TabLight'

import { TabUpload } from '../components/TabUpload'


@Entry
@Component
struct Index {
  @State selectIndex:number = 0
  @StorageLink('userUuid') userUuid:string = '999'
  @StorageLink("userEntity") userEntity:UserInfoEntity = new UserInfoEntity()
  @StorageLink("carInfoEntity") carInfoEntity:CarInfoEntity = new CarInfoEntity()
  private  dvcUuid:string = ''
  @State connectFlag:boolean = false

  ws:webSocket.WebSocket|undefined = undefined
  // 记录 EventBus 是否已经注册，防止页面重复进入时多次绑定同一个事件。
  private eventReady:boolean = false

  // 安全关闭 WebSocket：页面离开或重新初始化前调用，避免旧连接残留。
  closeWebSocket(){
    try{
      this.ws?.close()
    }catch(err){
      console.error(`websocket car close exception:${JSON.stringify(err)}`)
    }
    this.ws = undefined
    this.connectFlag = false
  }

  //查询用户信息
  queryUserAction(){
    //句柄
    let httpRequest:http.HttpRequest = http.createHttp()
    httpRequest.request(`${HTTP_BASE}/api/user/queryUserInfoById`,{
      method:http.RequestMethod.POST,

      extraData:`userUuid=${this.userUuid}`
    }).then((data)=>{
      console.info(`http queryUserInfoById success result:${JSON.stringify(data.result)}`)
      let result:UserInfoEntity = JSON.parse(data.result.toString()) as UserInfoEntity
      this.userEntity.assignment(result)
      console.info(`http queryUserInfoById json result:${JSON.stringify(this.userEntity)}`)
      if(result.dvcUuid !== this.dvcUuid){
        this.dvcUuid = result.dvcUuid
        this.websocketConnect(result.dvcUuid)
      }

    }).catch((err:ESObject)=>{
      console.error(`http queryUserInfoById fail:${JSON.stringify(err)}`)
    })
  }

  //查询设备信息
  queryDeviceAction(){
    //句柄
    let httpRequest:http.HttpRequest = http.createHttp()
    httpRequest.request(`${HTTP_BASE}/api/device/queryCarDeviceByUser`,{
      method:http.RequestMethod.POST,

      extraData:`userUuid=${this.userUuid}`
    }).then((data)=>{
      console.info(`http queryCarDeviceByUser success result:${JSON.stringify(data.result)}`)
      let rst = JSON.parse(data.result.toString()) as CarInfoEntity
      this.carInfoEntity.assignment(rst)
      console.info(`http queryCarDeviceByUser success car info:${JSON.stringify(this.carInfoEntity)}`)

    }).catch((err:ESObject)=>{
      console.error(`http queryCarDeviceByUser fail:${JSON.stringify(err)}`)
    })
  }

  websocketInit(){
    // 初始化前先关闭旧连接，保证当前页面只维护一个 WebSocket。
    this.closeWebSocket()
    this.ws = webSocket.createWebSocket();

    this.ws.on('open',(err,data)=>{
      if(err){
        console.error(`websocket car open fail:${JSON.stringify(err)}}`)
        return
      }
      console.info(`websocket car open success:${JSON.stringify(data)}}`)
      this.connectFlag = true
    })

    this.ws.on('message',(err,data)=>{
      if(err){
        console.error(`websocket car message fail:${JSON.stringify(err)}}`)
        return
      }
      console.info(`websocket car message success:${JSON.stringify(data)}}`)

      this.queryDeviceAction()

    })

    this.ws.on('close',(err,data)=>{
      if(err){
        console.error(`websocket car close fail:${JSON.stringify(err)}}`)
        return
      }
      console.info(`websocket car close success:${JSON.stringify(data)}}`)
      this.connectFlag = false

    })
  }

  websocketConnect(dvcUuid:string){
    // 设备编号变化时重新连接对应车辆的 WebSocket 通道。
    try{
      this.ws?.close()
    }catch(err){
      console.error(`websocket car reconnect close exception:${JSON.stringify(err)}`)
    }
    this.ws?.connect(`${WS_BASE}/api/websocket/${dvcUuid}`)
  }

  aboutToAppear(): void {
    // 页面显示时刷新用户和车辆信息，保证首页数据是最新的。
    this.queryUserAction()
    this.queryDeviceAction()
    // 只注册一次 EventBus，避免多次进入页面后一个事件触发多次请求。
    if(!this.eventReady){
      EventBus.on('queryUserAction',()=>{
        this.queryUserAction()
      })
      this.eventReady = true
    }
    this.websocketInit()
    // setInterval(()=>{
    //   if(this.connectFlag){
    //
    //     this.websocketConnect(this.dvcUuid)
    //   }
    // },1000)
  }

  aboutToDisappear(): void {
    // 页面离开时释放事件监听和 WebSocket，减少重复回调和后台资源占用。
    EventBus.off('queryUserAction')
    this.eventReady = false
    this.closeWebSocket()
  }

  @Builder
  tabBar(text:string,index:number,svgIcon:string){
    if(this.selectIndex === index){
      Column(){
        SvgImgLabel({
          commands:svgIcon,
          colorPara:"#F00"})
        Text(text)
          .fontColor("#F00")
          .margin({top:5})
      }//end Column

    }else{
      Column(){
        SvgImgLabel({
          commands:svgIcon,
          colorPara:"#999"})
        Text(text)
          .fontColor("#999")
          .margin({top:5})
      }//end Column
    }

  }

  build() {
    Tabs({barPosition:BarPosition.End,index:this.selectIndex}){
      TabContent(){
        TabUpload()
      }.tabBar(this.tabBar("首页",0,SVG_HOME))

      TabContent(){
        TabTire()
      }.tabBar(this.tabBar("胎压",1,SVG_RFL))

      TabContent(){
        //Text("车辆")
        TabBus()
      }.tabBar(this.tabBar("车辆",2,SVG_BUS))

      TabContent(){
        TabLight()
      }.tabBar(this.tabBar("灯光",3,SVG_UNTITLED))

      TabContent(){
        TabMe()
      }.tabBar(this.tabBar("我的",4,SVG_ME))
    }.onChange((index)=>{
      this.selectIndex = index
    })
  }
}
