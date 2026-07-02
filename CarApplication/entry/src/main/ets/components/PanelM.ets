import { AjaxEntity, HTTP_BASE, PanelParm } from "../model/Entity"
import { http } from "@kit.NetworkKit"
import { EventBus } from "../model/EventBus"

@Component
export struct PanelM{
  @ObjectLink panelParm: PanelParm
  @StorageProp('userUuid') userUuid:string = ''
  updateUserInfo(){
    //句柄
    let httpRequest:http.HttpRequest = http.createHttp()
    httpRequest.request(`${HTTP_BASE}/api/user/updateUserInfo`,{
      method:http.RequestMethod.POST,

      extraData:`userUuid=${this.userUuid}&${this.panelParm.name}=${this.panelParm.value}`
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

  @Builder
  panelBody(){
   Column(){
      TextInput({placeholder:this.panelParm.placeholder,text:this.panelParm.value})
        .width("95%")
        .onChange((val)=>{
          this.panelParm.value = val
        })
      Button("修改").onClick(()=>{
        this.updateUserInfo()

      }).width("95%")

   }.width("100%").padding(10).height(120).justifyContent(FlexAlign.SpaceAround)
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
      height:200,
      title:this.panelTitle(),
      dragBar:true,
      detents:[190,800,20]
    })
  }
}