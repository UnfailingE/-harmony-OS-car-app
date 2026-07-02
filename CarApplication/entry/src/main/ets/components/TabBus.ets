import { CarInfoEntity } from "../model/Entity"

@Component
export struct TabBus{
  @StorageProp("carInfoEntity") carInfoEntity:CarInfoEntity = new CarInfoEntity()
  build() {
    Column(){
      Row(){
        Text("方向灯")
        Row(){
          if(this.carInfoEntity.direction === 1){
            Image($r("app.media.light_left1")).width(30)
          }else{
            Image($r("app.media.light_left0")).width(30)
          }

          if(this.carInfoEntity.direction === 2){
            Image($r("app.media.light_right1")).width(30)
          }else{
            Image($r("app.media.light_right0")).width(30)
          }
        }.width(300).justifyContent(FlexAlign.SpaceBetween)
      }.rowBlock()

      Divider()

      Row(){
        Text("开关灯")

        Row(){
          if(this.carInfoEntity.lightFlag > 0){
            Image($r("app.media.light_open")).width(30)
          }else{
            Image($r("app.media.light_close")).width(30)
          }

        }.width(300).justifyContent(FlexAlign.Center)
      }.rowBlock()

      Column(){
        Row(){
          Text("油量")
        }.width("100%").padding(10)
        .border({width:{bottom:1}})
        .justifyContent(FlexAlign.Center)//end title

        Stack(){
          Image($r("app.media.power")).width("100%")
          Progress({value:this.carInfoEntity.petrol,total:120,style:ProgressStyle.Ring})
            .width("90%").rotate({angle:180})
            .style({strokeWidth:10}).color("#ff00ff0d").backgroundColor("#00F")
          Text(this.carInfoEntity.petrol + " L")
            .fontSize(30)
            .fontColor("#FFF")
            .fontWeight(FontWeight.Bold)
        }//end Stack
      }.width(300).height(335)
      .border({width:1,radius:10})

    }.columnBlock()
  }
}

@Extend(Column) function columnBlock(){
  .width("100%").height("100%").backgroundColor("#FAA")
}

@Extend(Row) function rowBlock(){
  .width("100%").padding(10).justifyContent(FlexAlign.SpaceBetween)
}