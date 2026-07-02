import { CarInfoEntity } from "../model/Entity"


@Component
export struct  TabTire{
  @StorageProp("carInfoEntity") carInfoEntity:CarInfoEntity = new CarInfoEntity()
  build() {
    Stack(){
      Image($r("app.media.car")).width("70%")

      Column(){
        Row(){
          Text(`${this.carInfoEntity.tireTopLeft} kpa`)
          Text(`${this.carInfoEntity.tireTopRight} kpa`)
        }.width("100%").justifyContent(FlexAlign.SpaceBetween)


        Row(){
          Text(`${this.carInfoEntity.tireAfterLeft} kpa`)
          Text(`${this.carInfoEntity.tireAfterRight} kpa`)
        }.width("100%").justifyContent(FlexAlign.SpaceBetween)

      }.width("100%").height(400).justifyContent(FlexAlign.SpaceBetween)
    }.width("100%").height("100%")
    .background("#ff9edbd2")
  }
}