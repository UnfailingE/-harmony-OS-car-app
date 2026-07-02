import { UserInfoEntity } from "../model/Entity"

/**
 * 我的页面
 */
@Component
export struct TabMe{
  @StorageLink('trnstnFlag') trnstnFlag:number = 0
  @StorageLink('userUuid') userUuid:string = ''
  @StorageLink("userEntity") userEntity:UserInfoEntity = new UserInfoEntity()
  build() {
    Column(){
      Row(){
        Row(){
          if(this.userEntity.photo === ''){
            Image($r("app.media.me_user")).width(80)
          }else{
            Image(this.userEntity.photo).width(80)
          }

          Column(){
            Text(this.userEntity.niceName)
            Row(){
              Text("帐号：")
              Text(this.userEntity.userName)
            }.margin({top:10})
          }.width(200)
          .alignItems(HorizontalAlign.Start)
          .margin({left:5})
        }

        Row(){
          Image($r("app.media.QRcode")).width(30)
          Image($r("app.media.me_advance")).width(30)
            .onClick(()=>{
              this.getUIContext().getRouter().pushUrl({url:"pages/UserInfoPage"})
            })
        }

      }.rowBlock()

      Column(){
        Row(){
          Row(){
            Image($r("app.media.me_test")).width(30)
            Text("学习计划").margin({left:5})
          }
          Image($r("app.media.me_advance")).width(30)
        }.rowBlock()

        Divider()

        Row(){
          Row(){
            Image($r("app.media.me_test")).width(30)
            Text("评测记录").margin({left:5})
          }
          Image($r("app.media.me_advance")).width(30)
        }.rowBlock()

        Divider()

        Row(){
          Row(){
            Image($r("app.media.me_record")).width(30)
            Text("学习记录").margin({left:5})
          }
          Image($r("app.media.me_advance")).width(30)
        }.rowBlock()

        Divider()

        Row(){
          Row(){
            Image($r("app.media.me_certificate")).width(30)
            Text("证书").margin({left:5})
          }
          Image($r("app.media.me_advance")).width(30)
        }.rowBlock()
      }//end Column card
      .width("100%")
      .height(200).backgroundColor("#FFF")


      Column(){
        Row(){
          Row(){
            Image($r("app.media.me_agreement")).width(30)
            Text("机构注册与服务协议").margin({left:5})
          }
          Image($r("app.media.me_advance")).width(30)
        }.rowBlock()

        Divider()

        Row(){
          Row(){
            Image($r("app.media.me_agreement")).width(30)
            Text("违规信息处置规范").margin({left:5})
          }
          Image($r("app.media.me_advance")).width(30)
        }.rowBlock()

        Divider()

        Row(){
          Row(){
            Image($r("app.media.me_agreement")).width(30)
            Text("隐私政策").margin({left:5})
          }
          Image($r("app.media.me_advance")).width(30)
        }.rowBlock()

        Divider()

        Row(){
          Row(){
            Image($r("app.media.me_problem")).width(30)
            Text("常见问题").margin({left:5})
          }
          Image($r("app.media.me_advance")).width(30)
        }.rowBlock()


      }//end Column card
      .width("100%")
      .height(200).backgroundColor("#FFF")

      Column(){
        Row(){
          Button("注销").width("100%")
            .onClick(()=>{
              this.userUuid = ''
              this.getUIContext().getRouter().replaceUrl({url:"pages/LoginPage"})
            })
        }.rowBlock().backgroundColor("")

        Row(){
          Button("帮助").width("100%")
            .onClick(()=>{
              this.trnstnFlag = 0
              this.getUIContext().getRouter().replaceUrl({url:"pages/TrnstnPage"})
            })
        }.rowBlock().backgroundColor("")

      }//end Column card
      .width("100%")
      .height(140)
      .justifyContent(FlexAlign.SpaceAround)

    }.width("100%")
    .height("100%").backgroundColor("#FEF")
    .justifyContent(FlexAlign.SpaceBetween)
  }// end build
}

@Extend(Row) function rowBlock(){
  .width("100%")
  .padding(10)
  .justifyContent(FlexAlign.SpaceBetween)
  .backgroundColor("#FFF")
}