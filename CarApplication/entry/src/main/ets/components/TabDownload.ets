import { request } from "@kit.BasicServicesKit";
import fs from '@ohos.file.fs';
import util from '@ohos.util';
import { HTTP_BASE } from "../model/Entity";
//图片BASE64的格式
const BASE64_PRE="data:image/png;base64,"
//BASE64工具类
const base64:util.Base64Helper = new util.Base64Helper();

@Component
export struct TabDownload{
  //文件路径
  @State imgPath:string = ""
  //文件内容Base64
  @State imgContents:string = ""
  //远程文件url
  @State fileUrl:string = "https://q6.itc.cn/q_70/images01/20260630/44698bcd7a7f4e57ad946775b7cd7888.jpeg"
  //文件大小
  @State totalSize:number = 0;

   downloadFile(){
    let context = this.getUIContext().getHostContext()
    let num =  Math.round(Math.random()*100);
    this.imgPath =  context?.cacheDir + "/a" + num+".png"

    request.downloadFile(context, {
      url:this.fileUrl,
      filePath:  this.imgPath
    }, (err, downloadTask) => {
      if (err) {
        console.error('download file fail. Cause: ' + JSON.stringify(downloadTask));
        return;
      }

      //下载进度
      downloadTask.on('progress', (downloadSize: number, totalSize: number)=>{
        console.info("download file totalSize:" + totalSize + "  downloadSize:" + downloadSize)
        if(downloadSize !== totalSize){
          return
        }
        this.totalSize = totalSize

      });
      //下载完成
      downloadTask.on('complete', ()=>{
        console.info('download file task completed.');
        let file = fs.openSync(this.imgPath, fs.OpenMode.READ_WRITE);
        let buf = new ArrayBuffer(this.totalSize);
        //读取文件
        fs.read(file.fd, buf, (err, readLen) => {
          if (err) {
            console.info("read failed with error message: " + err.message + ", error code: " + err.code);
          } else {
            console.info("read file data succeed");
            //将文件内容转换成BASE64字符串
            let uint8Array = new Uint8Array(buf.slice(0, readLen))
            base64.encodeToString(uint8Array).then((val)=>{
              this.imgContents=BASE64_PRE + val;
            })
            fs.closeSync(file);
          }
        });
      });
      //下载文件失败
      downloadTask.on("fail",(err: number)=>{
        console.error(`download file task  fail:${err}`)
      })

    });



  }

  build() {
    Column(){
      Row(){
        Text("下载路径:")
        TextInput({text:this.fileUrl})
          .onChange((vl)=>{
            this.fileUrl = vl
          })
      }
      Button("下载文件").onClick(()=>{
        this.downloadFile()

      })//end butto
        .margin(10)

      Column(){
        Image(this.imgContents).width("90%")
      }.flexGrow(1).justifyContent(FlexAlign.Center)




    }.width("100%").height('100%')

  }
}