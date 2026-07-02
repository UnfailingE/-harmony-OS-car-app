import { InputSvg } from '../components/InputSvg'
import { SVG_EMAIL, SVG_PASSWD_V1, SVG_PASSWD_V2, SVG_VERIFY_CODE } from '../components/SvgIcon'
import { http } from '@kit.NetworkKit'
import { AjaxEntity, HTTP_BASE } from '../model/Entity'
const TIME_OUT = 60
const REG_EMAIL = '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$'
const REG_PASSWD= '^.{6,}$'
const REG_VERIFY = '^.{4}$'
@Entry
@Component
struct RegisterPage {
  @State email:string = ''
  @State verifyCode:string = ''
  @State passwd:string = ''
  @State confirm:string = ''
  @State verifyCodeSend:string = ''
  @State numCode:number = 0

  timing(){
    setTimeout(()=>{
      if(this.numCode > 0 ){
        this.timing()
      }
      this.numCode --
    },1000)
  }

  getVerifyCode(){
    //句柄
    let httpRequest:http.HttpRequest = http.createHttp()
    httpRequest.request(`${HTTP_BASE}/api/user/getVerifyCode`,{
      method:http.RequestMethod.POST,

      extraData:`email=${this.email}`
    }).then((data)=>{
      console.info(`http getVerifyCode success result:${JSON.stringify(data.result)}`)
      let rst:ESObject = JSON.parse(data.result.toString()) as ESObject
      this.verifyCodeSend = rst['code']
      // this.getUIContext().getPromptAction().showToast({message:this.verifyCodeSend})


    }).catch((err:ESObject)=>{
      console.error(`http getVerifyCode fail:${JSON.stringify(err)}`)
    })
  }

  forgetPasswdByEmail(){
    //句柄
    let httpRequest:http.HttpRequest = http.createHttp()
    httpRequest.request(`${HTTP_BASE}/api/user/forgetPasswdByEmail`,{
      method:http.RequestMethod.POST,

      extraData:`email=${this.email}&password=${this.passwd}`
    }).then((data)=>{
      console.info(`http forgetPasswdByEmail success result:${JSON.stringify(data.result)}`)
      let rst:AjaxEntity = JSON.parse(data.result.toString()) as AjaxEntity
      this.getUIContext().getPromptAction().showToast({message:rst.msg})


    }).catch((err:ESObject)=>{
      console.error(`http forgetPasswdByEmail fail:${JSON.stringify(err)}`)
    })
  }

  build() {
    Column() {
      Row(){
        Image($r("app.media.top_left"))
          .width(30)
          .onClick(()=>{
            this.getUIContext().getRouter().back()
          })
        Text("忘记密码").fontSize(20)
        Row()
      }.width("100%").padding(10).justifyContent(FlexAlign.SpaceBetween)
      .border({width:{bottom:1}})
      .backgroundColor("#ffb5d690")

      InputSvg({
        commands:SVG_EMAIL,
        placeholder:'请输入邮箱',
        inputType:InputType.Email,
        text:this.email,
        onChange:(val)=>{
          this.email = val;
        }
      })

      Row(){
        InputSvg({
          commands:SVG_VERIFY_CODE,
          placeholder:'请输入验证码',
          text:this.verifyCode,
          onChange:(val)=>{
            this.verifyCode = val;
          },
          widthInput:"80%"
        })
        if(this.numCode > 0){
          Row(){
            Text(this.numCode+"")
          }.flexGrow(1).justifyContent(FlexAlign.Center)

        }else{
          Text("获取验证码").fontSize(13)
            .onClick(()=>{
              let reg = new RegExp(REG_EMAIL)
              if(!reg.test(this.email)){
                this.getUIContext().getPromptAction().showToast({message:"邮箱格式错误"})
                return
              }
              this.numCode = TIME_OUT
              this.timing()
              this.getVerifyCode()
            })
        }


      }.width("100%")
      .backgroundColor("#FFF")
      .justifyContent(FlexAlign.SpaceBetween)

      InputSvg({
        commands:SVG_PASSWD_V1,
        placeholder:'请输入密码',
        inputType:InputType.Password,
        text:this.passwd,
        onChange:(val)=>{
          this.passwd = val;
        }
      })

      InputSvg({
        commands:SVG_PASSWD_V2,
        placeholder:'请输入确认密码',
        inputType:InputType.Password,
        text:this.confirm,
        onChange:(val)=>{
          this.confirm = val;
        }
      })

      Row(){
        Button("确认").width("100%").onClick(()=>{
          let reg = new RegExp(REG_EMAIL)
          if(!reg.test(this.email)){
            this.getUIContext().getPromptAction().showToast({message:"邮箱格式错误"})
            return
          }

          reg = new RegExp(REG_VERIFY)
          if(!reg.test(this.verifyCode)){
            this.getUIContext().getPromptAction().showToast({message:"验证码格式错误"})
            return
          }

          if(this.verifyCode !== this.verifyCodeSend){
            this.getUIContext().getPromptAction().showToast({message:"验证码错误"})
            return
          }


          reg = new RegExp(REG_PASSWD)
          if(!reg.test(this.passwd)){
            this.getUIContext().getPromptAction().showToast({message:"密码格式错误"})
            return
          }

          if(this.passwd !== this.confirm){
            this.getUIContext().getPromptAction().showToast({message:"确认密码不一至"})
            return
          }

          this.forgetPasswdByEmail()


        })
      }.width("100%").padding(10)

    }
    .height('100%')
    .width('100%')
    .backgroundColor("#EEE")
  }
}