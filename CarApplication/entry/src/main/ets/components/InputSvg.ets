import { SvgImgLabel } from "./SvgIcon"

@Component
export struct InputSvg{
  @Prop commands:string
  @Prop placeholder:string
  @Prop text:string
  @Prop widthInput?:string = ''
  onChange:(val:string)=>void = (val:string)=>{}
  @Prop inputType:InputType
  build() {
    Row(){
      SvgImgLabel({commands:this.commands})
      TextInput({placeholder:this.placeholder,text:this.text})
        .type(this.inputType)
        .width("90%")
        .onChange((val)=>{
          this.onChange(val)
        }).margin({left:5})
        .backgroundColor("#FFF")
    }.width(this.widthInput?this.widthInput:"100%")
    .padding({top:10,bottom:0,left:10,right:10})
    .border({width:{bottom:1}})
    .backgroundColor("#FFF")

  }
}