import { PanelM } from '../components/PanelM'
import { PanelPhoto } from '../components/PanelPhoto'
import { SvgImgLabel, SVG_DEVICE, SVG_EDIT, SVG_EMAIL, SVG_MOBILE, SVG_UNTITLED, SVG_USER } from '../components/SvgIcon'
import { PanelParm, UserInfoEntity } from '../model/Entity'

@Entry
@Component
struct UserInfoPage {
  @StorageLink("userEntity") userEntity:UserInfoEntity = new UserInfoEntity()
  @State userPanelParam:PanelParm = {
    showFlag:false,
    name:"userName",
    title:'修改用户名称',
    placeholder:'请输入用户名称'
  }

  @State nicePanelParam:PanelParm = {
    showFlag:false,
    name:"niceName",
    title:'修改昵称',
    placeholder:'请输入昵称'
  }

  @State emailPanelParam:PanelParm = {
    showFlag:false,
    name:"email",
    title:'修改邮箱',
    placeholder:'请输入邮箱'
  }

  @State mobilePanelParam:PanelParm = {
    showFlag:false,
    name:"mobile",
    title:'修改手机',
    placeholder:'请输入手机'
  }

  @State devicePanelParam:PanelParm = {
    showFlag:false,
    name:"dvcUuid",
    title:'修改设备编码',
    placeholder:'请输入设备编码'
  }

  @State photoParam:PanelParm = {
    showFlag:false,
    name:"photo",
    title:'修改用户头像',
    placeholder:''
  }







  build() {
    Column() {
      Row(){
        Image($r("app.media.top_left"))
          .width(30)
          .onClick(()=>{
            this.getUIContext().getRouter().back()
          })
        Text("用户信息").fontSize(20)
        Row()
      }.width("100%").padding(10).justifyContent(FlexAlign.SpaceBetween)
      .border({width:{bottom:1}})
      .backgroundColor("#ffb5d690")

      Row(){
        Row(){
          SvgImgLabel({commands:SVG_USER})
          Text("用户头像").fontSize(20)
            .margin({left:10})
        }


        Row(){
          Image(this.userEntity.photo).width(60)
          Image($r("app.media.me_advance")).width(30)
        }.onClick((()=>{
          this.photoParam.showFlag = true
          this.photoParam.value = this.userEntity.photo
        }))

      }.rowBlcok()

      Row(){
        Row(){
          SvgImgLabel({commands:SVG_UNTITLED})
          Text("用户名称").fontSize(20)
            .margin({left:10})
        }


        Row(){
          Text(this.userEntity.userName)
          Image($r("app.media.me_advance")).width(30)

        }.onClick(()=>{
          this.userPanelParam.showFlag = true
          this.userPanelParam.value = this.userEntity.userName
        })

      }.rowBlcok()

      Row(){
        Row(){
          SvgImgLabel({commands:SVG_EDIT})
          Text("昵称").fontSize(20)
            .margin({left:10})
        }


        Row(){
          Text(this.userEntity.niceName)
          Image($r("app.media.me_advance")).width(30)
        }.onClick(()=>{
          this.nicePanelParam.showFlag = true
          this.nicePanelParam.value = this.userEntity.niceName
        })

      }.rowBlcok()

      Row(){
        Row(){
          SvgImgLabel({commands:SVG_EMAIL})
          Text("邮箱").fontSize(20)
            .margin({left:10})
        }


        Row(){
          Text(this.userEntity.email)
          Image($r("app.media.me_advance")).width(30)
        }.onClick(()=>{
          this.emailPanelParam.showFlag = true
          this.emailPanelParam.value = this.userEntity.email
        })

      }.rowBlcok()


      Row(){
        Row(){
          SvgImgLabel({commands:SVG_MOBILE})
          Text("电话号码").fontSize(20)
            .margin({left:10})
        }


        Row(){
          Text(this.userEntity.mobile)
          Image($r("app.media.me_advance")).width(30)
        }.onClick(()=>{
          this.mobilePanelParam.showFlag = true
          this.mobilePanelParam.value = this.userEntity.mobile
        })

      }.rowBlcok()


      Row(){
        Row(){
          SvgImgLabel({commands:SVG_DEVICE})
          Text("设备编码").fontSize(20)
            .margin({left:10})
        }


        Row(){
          Text(this.userEntity.dvcUuid)
          Image($r("app.media.me_advance")).width(30)
        }.onClick(()=>{
          this.devicePanelParam.showFlag = true
          this.devicePanelParam.value = this.userEntity.dvcUuid
        })

      }.rowBlcok()

      PanelM({panelParm:this.userPanelParam})

      PanelM({panelParm:this.nicePanelParam})

      PanelM({panelParm:this.emailPanelParam})

      PanelM({panelParm:this.mobilePanelParam})

      PanelM({panelParm:this.devicePanelParam})

      PanelPhoto({panelParm:this.photoParam})

    }
    .height('100%')
    .width('100%')
    .backgroundColor("#AAA")
  }
}

@Extend(Row) function rowBlcok(){
  .width("100%")
  .padding(10)
  .justifyContent(FlexAlign.SpaceBetween)
  .backgroundColor("#FFF")
  .border({width:{bottom:1},color:"#AAA"})
}