import { AjaxEntity, HTTP_BASE, PanelParm } from "../model/Entity"
import { http } from "@kit.NetworkKit"
import { EventBus } from "../model/EventBus"

@Component
export struct PanelPhoto{
  @ObjectLink panelParm: PanelParm
  @StorageProp('userUuid') userUuid:string = ''
  @State selectIndex:number = -1

  @State photoList:Array<string> = []
  updateUserInfo(){
    //句柄
    let httpRequest:http.HttpRequest = http.createHttp()
    httpRequest.request(`${HTTP_BASE}/api/user/updateUserInfo`,{
      method:http.RequestMethod.POST,

      extraData:`userUuid=${this.userUuid}&${this.panelParm.name}=${this.photoList[this.selectIndex]}`
    }).then((data)=>{
      console.info(`http updateUserInfo success result:${JSON.stringify(data.result)}`)
      let result:AjaxEntity = JSON.parse(data.result.toString()) as AjaxEntity
      this.getUIContext().getPromptAction().showToast({message:result.msg})
      if(result.success){
        EventBus.emit('queryUserAction')
        this.panelParm.showFlag = false;
      }
    }).catch((err:ESObject)=>{
      console.error(`http updateUserInfo fail:${JSON.stringify(err)}`)
    })
  }
  //查询照片列表
  queryUserPhoneList(){
    //句柄
    let httpRequest:http.HttpRequest = http.createHttp()
    httpRequest.request(`${HTTP_BASE}/api/user/queryUserPhoneList`,{
      method:http.RequestMethod.POST,

      extraData:`userUuid=${this.userUuid}&${this.panelParm.name}=${this.panelParm.value}`
    }).then((data)=>{
      console.info(`http queryUserPhoneList success result:${JSON.stringify(data.result)}`)
      let rst:Array<string> = JSON.parse(data.result.toString()) as Array<string>
      this.photoList= [ ... rst]

    }).catch((err:ESObject)=>{
      console.error(`http queryUserPhoneList fail:${JSON.stringify(err)}`)
    })
  }

  aboutToAppear(): void {
    this.queryUserPhoneList()
  }

  @Builder
  panelBody(){
    Column(){
      Grid(){
        ForEach(this.photoList,(item:string,index:number)=>{
          GridItem(){
            Row(){
              Radio({group:"photoKey",value:item}).onChange((isChecked)=>{
                if(isChecked){
                  this.selectIndex = index
                }

              })
              Image(item).width(35)
            }.margin({top:10})
          }
        })

      }.columnsTemplate('1fr 1fr')
      .height(200)
      Button("修改").onClick(()=>{
        if(this.selectIndex > -1){
          this.updateUserInfo()
        }



      }).width("95%")

    }.width("100%").padding(10).height(320).justifyContent(FlexAlign.SpaceAround)
    .border({width:{top:1},color:"#BBB",style:BorderStyle.Dotted})

  }
  @Builder
  panelTitle(){
    Row(){
      Text(this.panelParm.title)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
    }.width("100%").padding(10)
  }


  build() {
    Row().bindSheet($$this.panelParm.showFlag,this.panelBody(),{
      height:370,
      title:this.panelTitle(),
      dragBar:true,
      detents:[370,800,20]
    })
  }
}