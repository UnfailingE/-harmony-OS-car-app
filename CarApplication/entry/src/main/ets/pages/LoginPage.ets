/**
 * 登录页面
 */
import { SvgImgTile, SVG_UNTITLED } from '../components/SvgIcon';
import { HTTP_BASE, LoginEntity, LoginResponseEntity } from '../model/Entity';
import { http } from '@kit.NetworkKit';

const NEXT_PAGE = 'pages/Index'
@Entry
@Component
struct LoginPage {
  @State message: string = '登录页面';
  @State loginEntity:LoginEntity = {
    userName:'',
    password:''
  }
  @StorageLink('userUuid') userUuid:string = ''

  aboutToAppear(): void {
    if(this.userUuid !== ''){
      this.changNextPage()
    }
  }

  changNextPage(){

    this.getUIContext()
      .getRouter()
      .replaceUrl({
        url:NEXT_PAGE
      })
  }

  loginAction(){
    //句柄
    let httpRequest:http.HttpRequest = http.createHttp()
    httpRequest.request(`${HTTP_BASE}/api/user/loginJson`,{
      method:http.RequestMethod.POST,
      header:{
        'Content-Type': 'application/json'
      },
      extraData:this.loginEntity
    }).then((data)=>{
      console.info(`http loginJson success result:${JSON.stringify(data.result)}`)
      let result:LoginResponseEntity  = JSON.parse(data.result.toString()) as LoginResponseEntity
      if(result.success){
        this.userUuid = result.token
        this.changNextPage()
      }else{
        this.getUIContext().getPromptAction().showToast({message:result.msg})
      }
    }).catch((err:ESObject)=>{
      console.error(`http loginJson success fail:${JSON.stringify(err)}`)
    })
  }

  build() {
    Column() {
      SvgImgTile({commands:SVG_UNTITLED})

      Column(){
        Text("通鸿汽车")
          .fontSize(30)
          .fontWeight(FontWeight.Medium)
          .fontColor("#ffc36870")

        Row(){
          Text("用户名称")
          TextInput({placeholder:"请输入用户名称",text:this.loginEntity.userName})
            .width("80%")
            .onChange((val)=>{
              this.loginEntity.userName = val;
            })

        }.width("100%").padding(10).justifyContent(FlexAlign.SpaceBetween)

        Row(){
          Text("用户密码")
          TextInput({placeholder:"请输入用户密码",text:this.loginEntity.password})
            .width("80%")
            .type(InputType.Password)
            .onChange((val)=>{
              this.loginEntity.password = val;
            })



        }.width("100%").padding(10).justifyContent(FlexAlign.SpaceBetween)

        Row(){
          Button("登录").width("100%")
            .onClick(()=>{
              // this.getUIContext().getRouter().replaceUrl({url:NEXT_PAGE})
              this.loginAction()
            })
        }.width("100%").padding(10).justifyContent(FlexAlign.Center)


        Row(){
          Text("用户注册")
            .fontSize(13)
            .fontColor("#AAA")
            .onClick(()=>{
              this.getUIContext().getRouter().pushUrl({
                url:"pages/RegisterPage"
              })
            })
          Text("忘记密码")
            .fontSize(13)
            .fontColor("#AAA")
            .onClick(()=>{
              this.getUIContext().getRouter().pushUrl({
                url:"pages/FoGetPage"
              })
            })
        }.width("100%").padding(10).justifyContent(FlexAlign.SpaceAround)


      }.height(250)
      .width($r("app.string.width_screen"))
      .justifyContent(FlexAlign.SpaceBetween)

      Row().height(100)
    }
    .height($r("app.string.width_screen"))
    .width($r("app.string.height_screen"))
    .justifyContent(FlexAlign.SpaceAround)
  }
}