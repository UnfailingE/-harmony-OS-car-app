/**
 * 过声页面
 */
/**
 * 下一个页页
 */
const NEXT_PAGE = 'pages/LoginPage'
//最后的索引
const END_INDEX = 3

PersistentStorage.persistProp<number>("trnstnFlag",0)
PersistentStorage.persistProp<string>("userUuid",'')

@Entry
@Component
struct TrnstnPage {

  @StorageLink('trnstnFlag') trnstnFlag:number = 0

  //就绪方法
  aboutToAppear(): void {

    if(this.trnstnFlag === 1){
      this.changNextPage()
    }
  }

  array:Resource[] = [
    $r("app.media.logo"),
    $r("app.media.logo1"),
    $r("app.media.logo2"),
    $r("app.media.logo3"),

  ]

  changNextPage(){
    this.trnstnFlag = 1
    this.getUIContext()
      .getRouter()
      .replaceUrl({
        url:NEXT_PAGE
      })
  }

  build() {
    Stack({alignContent:Alignment.BottomEnd}){
      Swiper() {
        ForEach(this.array,(item:Resource)=>{
          Image(item)
        })
      }// end Swiper
      .height($r("app.string.width_screen"))
      .width($r("app.string.height_screen"))
      .indicator(new DotIndicator()
        .itemWidth($r("app.float.width_item"))
        .itemHeight($r("app.float.height_item"))
        .color($r("app.color.swiper_normal"))
        .selectedItemWidth($r("app.float.width_select"))
        .selectedItemHeight($r("app.float.height_item"))
        .selectedColor($r("app.color.swiper_select"))
      )
      .autoPlay(true)
      .onAnimationEnd((index:number)=>{
        if(index === END_INDEX){
          setTimeout(()=>{
            this.changNextPage()
          },1000)
        }

      })
      Text($r("app.string.persistent_tip"))
        .fontColor($r("app.color.swiper_select"))
        .fontSize($r("app.float.font_size_title"))
        .fontWeight(FontWeight.Bold)
        .margin($r("app.float.margin_normal"))
        .onClick(()=>{
          this.changNextPage()
        })// end onClick

    }// end Stack
  }// end build
}// end struct