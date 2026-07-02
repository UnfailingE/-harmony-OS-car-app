//http协议基础地址
export const HTTP_BASE = 'http://124.221.87.73:8090'

export const WS_BASE = 'ws://124.221.87.73:8090'
@Observed
export class PanelParm{
  showFlag:boolean = false
  name:string|Resource = ''
  value?:string|Resource = ''
  placeholder:string|Resource = ''
  title:string|Resource = ''

}

export class LoginEntity{
  userName:string = ''
  password:string = ''
}
export class AjaxEntity{
  msg:string = ''
  success:boolean = false
  description:string = ''
}

export class LoginResponseEntity extends AjaxEntity {
  token:string = ''
}

export class UserInfoEntity{
  userUuid:string = ''
  userName:string = ''
  email:string = ''
  mobile:string = ''
  niceName:string = ''
  photo:string = ''
  dvcUuid:string = ''
  assignment(value:UserInfoEntity){
    this.userUuid = value.userUuid
    this.userName = value.userName
    this.email = value.email
    this.mobile = value.mobile
    this.photo = value.photo
    this.dvcUuid = value.dvcUuid
    this.niceName = value.niceName
  }
}

export class CarInfoEntity{
  direction:number = 0
  electNum:number = 40
  gear:number = 0
  lightFlag:number =0
  petrol:number = 0
  speedNum:number = 0
  tireAfterLeft:number = 0
  tireAfterRight:number = 0
  tireTopLeft:number = 0
  tireTopRight:number = 0

  assignment(value:CarInfoEntity){
    this.direction = value.direction
    this.electNum = value.electNum
    this.gear = value.gear
    this.lightFlag = value.lightFlag
    this.petrol = value.petrol
    this.speedNum = value.speedNum
    this.tireAfterLeft = value.tireAfterLeft
    this.tireAfterRight = value.tireAfterRight
    this.tireTopLeft = value.tireTopLeft
    this.tireTopRight = value.tireTopRight
  }
}

// 基础系统提示词（不含健康数据）
export const BASE_PROMPT = '你是车载语音助手，擅长解答车辆控制等问题，回答简洁专业。回答控制在200字以内。';
export const DEEP_SEEK_URL = 'https://api.deepseek.com/chat/completions'
export const TOKEN = 'sk-0eeba9d0fc9142ff89b95017412507d1'

export type  ROLE_TYPE =  'user'|'system'
export interface  ChatMessage {
  role:    ROLE_TYPE ,
  content: string

}

export interface RequestBody {
  model:       string;
  messages:    ChatMessage[];
  max_tokens:  number;
  temperature: number;
}
