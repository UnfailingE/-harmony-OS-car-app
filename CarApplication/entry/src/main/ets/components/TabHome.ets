import { CarInfoEntity } from "../model/Entity"

@Component
export struct TabHome{
  @StorageLink("carInfoEntity") carInfoEntity:CarInfoEntity = new CarInfoEntity()
  build() {
    Column(){
      Column(){
        Row(){
          Text("电量")
        }.width("100%").padding(10).justifyContent(FlexAlign.Center)
        .border({width:{bottom:1},color:"#AAA"})

        Stack(){
          Image($r("app.media.power")).width(210)

          Progress({value:this.carInfoEntity.electNum,total:120,type:ProgressType.ScaleRing})
            .width(210).rotate({angle:180})

          Text(this.carInfoEntity.electNum+" %").fontColor("#FFF")
            .fontSize(25)
        }
      }.width("90%")
      .height(260)
      .border({width:1,radius:10})
      .backgroundColor("#FFF")
    }.width("100%").height("100%")
    .backgroundColor("#EFE")

    .justifyContent(FlexAlign.SpaceEvenly)
  }
}