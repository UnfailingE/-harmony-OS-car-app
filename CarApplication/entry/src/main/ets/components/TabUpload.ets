import { request } from "@kit.BasicServicesKit";
import fs from '@ohos.file.fs';
import { HTTP_BASE } from "../model/Entity";
import { TabAi } from "./TabAI";

@Component
export struct TabUpload {
  @State filePath: string = ''
  @State fileContents: string = ''
  @State index: number = 0
  @State activePage: string = 'home'
  @State pageOpacity: number = 1
  @State uploadCardScale: number = 1
  @State aiCardScale: number = 1
  // 上传状态锁：用户连续点击时，只允许一个上传任务运行，避免双击闪退。
  @State isUploading: boolean = false

  // 保存当前上传任务对象，页面离开时可以把引用清空，避免旧任务影响新页面。
  @State uploadTask: request.UploadTask | null = null;

  // 上传完成后的统一处理。这里会访问 this，所以外部调用时要用箭头函数包一层。
  upCompleteCallback(taskStates: Array<request.TaskState>) {
    this.getUIContext().getPromptAction().showToast({ message: "文件上传成功!" })
    console.info(`uploadFile success:${JSON.stringify(taskStates)}`)
  }

  progressCallback(uploadedSize: number, totalSize: number) {
    console.info("uploadFile totalSize:" + totalSize + "  uploadedSize:" + uploadedSize)
    if (uploadedSize !== totalSize) {
      return
    }
    // this.uploadTask?.on('complete', this.upCompleteCallback);
  }

  showToast(message: string): void {
    this.getUIContext().getPromptAction().showToast({ message: message })
  }

  // 文件上传主流程：防重复点击 -> 写入缓存文件 -> 调用系统上传接口。
  startUpload(): void {
    // 双击保护：如果正在上传，直接提示并返回，不再创建第二个上传任务。
    if (this.isUploading) {
      this.showToast('文件正在上传，请稍候')
      return
    }

    this.isUploading = true
    let context = this.getUIContext().getHostContext()
    this.filePath = "qianbingxu" + this.index++ + ".txt"
    let path = context?.cacheDir + "/" + this.filePath
    let file: fs.File | null = null

    // 写文件属于可能失败的操作，用 try/catch/finally 保证出错时能恢复上传状态并关闭文件。
    try {
      file = fs.openSync(path, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
      fs.writeSync(file.fd, this.fileContents);
    } catch (err) {
      this.isUploading = false
      this.showToast('文件写入失败')
      console.error(`write upload file failed:${JSON.stringify(err)}`)
      return
    } finally {
      if (file !== null) {
        fs.closeSync(file);
      }
    }

    let uploadConfig: request.UploadConfig = {
      url: `${HTTP_BASE}/file/uploadFile`,
      header: { key1: 'Content-Type', key2: 'multipart/form-data' },
      method: 'POST',
      files: [{ filename: this.filePath, name: 'fileName', uri: 'internal://cache/' + this.filePath, type: 'png' }],
      data: [{ name: 'filePath', value: '' }]
    }

    // 上传回调都使用箭头函数，这样 this 仍然指向当前组件，Toast 和状态更新才不会报错。
    request.uploadFile(context, uploadConfig)
      .then((uploadTask: request.UploadTask) => {
        this.uploadTask = uploadTask
        uploadTask.on('progress', (uploadedSize: number, totalSize: number) => {
          this.progressCallback(uploadedSize, totalSize)
        });
        uploadTask.on('complete', (taskStates: Array<request.TaskState>) => {
          this.isUploading = false
          this.upCompleteCallback(taskStates)
        });
        // 当前 request 上传任务的 fail 回调参数是 TaskState 数组，不是普通 number。
        uploadTask.on('fail', (taskStates: Array<request.TaskState>) => {
          this.isUploading = false
          this.showToast('文件上传失败')
          console.error(`upload file task fail:${JSON.stringify(taskStates)}`)
        });
      })
      .catch((err: ESObject) => {
        this.isUploading = false
        console.error(`uploadFile Invoke uploadFile failed, code is ${err.code}, message is ${err.message}`);
      })
  }

  aboutToAppear(): void {
    this.pageOpacity = 1
  }

  aboutToDisappear(): void {
    // 离开首页组件时复位临时 UI 状态，避免下次进入还停留在“上传中”或子页面。
    this.activePage = 'home'
    this.pageOpacity = 1
    this.uploadCardScale = 1
    this.aiCardScale = 1
    this.isUploading = false
    this.uploadTask = null
  }

  openPage(pageName: string): void {
    // 先淡出再切换页面，减少从功能卡片跳到详情页时的生硬感。
    animateTo({ duration: 180, curve: Curve.EaseOut }, () => {
      this.pageOpacity = 0
    })
    animateTo({ duration: 220, curve: Curve.EaseInOut }, () => {
      this.activePage = pageName
      this.pageOpacity = 1
    })
  }

  backHome(): void {
    // 返回功能中心时顺便恢复卡片缩放，避免按压动画残留。
    animateTo({ duration: 200, curve: Curve.EaseInOut }, () => {
      this.activePage = 'home'
      this.pageOpacity = 1
      this.uploadCardScale = 1
      this.aiCardScale = 1
    })
  }

  @Builder
  homeView() {
    Scroll() {
      Column() {
        Column() {
          Text("功能中心")
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor("#111827")
          Text("选择要使用的车载智能服务")
            .fontSize(13)
            .fontColor("#6B7280")
            .margin({ top: 8 })
        }
        .width("100%")
        .alignItems(HorizontalAlign.Start)
        .margin({ bottom: 18 })

        Column() {
          Row() {
            Column() {
              Text("文件上传")
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor("#111827")
              Text("生成缓存文件并上传到后台")
                .fontSize(13)
                .fontColor("#6B7280")
                .margin({ top: 8 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Text("进入")
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor("#2563EB")
          }
          .width("100%")
          .alignItems(VerticalAlign.Center)
        }
        .width("100%")
        .padding(18)
        .border({ radius: 16 })
        .backgroundColor("#FFFFFF")
        .shadow({ radius: 16, color: "#16000000", offsetX: 0, offsetY: 6 })
        .scale({ x: this.uploadCardScale, y: this.uploadCardScale })
        .onTouch((event) => {
          // 按下卡片时轻微缩小，松手恢复，让点击反馈更明显。
          if (event.type === TouchType.Down) {
            animateTo({ duration: 120, curve: Curve.EaseOut }, () => {
              this.uploadCardScale = 0.98
            })
          } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
            animateTo({ duration: 160, curve: Curve.EaseOut }, () => {
              this.uploadCardScale = 1
            })
          }
        })
        .onClick(() => {
          this.openPage('upload')
        })

        Column() {
          Row() {
            Column() {
              Text("AI 对话")
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor("#111827")
              Text("DeepSeek 智能问答助手")
                .fontSize(13)
                .fontColor("#6B7280")
                .margin({ top: 8 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Text("进入")
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor("#7C3AED")
          }
          .width("100%")
          .alignItems(VerticalAlign.Center)
        }
        .width("100%")
        .padding(18)
        .border({ radius: 16 })
        .backgroundColor("#FFFFFF")
        .shadow({ radius: 16, color: "#16000000", offsetX: 0, offsetY: 6 })
        .margin({ top: 14 })
        .scale({ x: this.aiCardScale, y: this.aiCardScale })
        .onTouch((event) => {
          // AI 卡片和上传卡片使用同样的按压反馈，保持首页交互一致。
          if (event.type === TouchType.Down) {
            animateTo({ duration: 120, curve: Curve.EaseOut }, () => {
              this.aiCardScale = 0.98
            })
          } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
            animateTo({ duration: 160, curve: Curve.EaseOut }, () => {
              this.aiCardScale = 1
            })
          }
        })
        .onClick(() => {
          this.openPage('ai')
        })
      }
      .width("100%")
      .padding({ left: 18, right: 18, top: 28, bottom: 28 })
    }
    .width("100%")
    .height("100%")
    .backgroundColor("#F3F6FB")
  }

  @Builder
  uploadView() {
    Scroll() {
      Column() {
        Row() {
          Button("返回")
            .height(34)
            .fontSize(13)
            .backgroundColor("#E5E7EB")
            .fontColor("#374151")
            .onClick(() => {
              this.backHome()
            })

          Blank()
        }
        .width("100%")
        .margin({ bottom: 14 })

        Column() {
          Text("文件上传")
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor("#111827")
          Text("输入内容后生成缓存文件并上传到后台")
            .fontSize(13)
            .fontColor("#6B7280")
            .margin({ top: 8 })
        }
        .width("100%")
        .alignItems(HorizontalAlign.Start)
        .margin({ bottom: 18 })

        Column() {
          Row() {
            Text("文件路径")
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor("#374151")
            Text(this.filePath === '' ? "尚未生成" : this.filePath)
              .fontSize(13)
              .fontColor(this.filePath === '' ? "#9CA3AF" : "#2563EB")
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .width("100%")
          .justifyContent(FlexAlign.SpaceBetween)
          .alignItems(VerticalAlign.Center)
          .margin({ bottom: 14 })

          TextArea({ text: this.fileContents, placeholder: "请输入要上传的文件内容..." })
            .width("100%")
            .height(240)
            .fontSize(15)
            .fontColor("#111827")
            .placeholderColor("#9CA3AF")
            .backgroundColor("#F9FAFB")
            .border({ width: 1, color: "#E5E7EB", radius: 12 })
            .padding(12)
            .onChange((vl) => {
              this.fileContents = vl;
            })
        }
        .width("100%")
        .padding(16)
        .border({ radius: 14 })
        .backgroundColor("#FFFFFF")
        .shadow({ radius: 16, color: "#16000000", offsetX: 0, offsetY: 6 })

        Column() {
          Row() {
            Text("上传状态")
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor("#374151")
            Text(this.filePath === '' ? "等待上传" : "已生成文件")
              .fontSize(13)
              .fontColor(this.filePath === '' ? "#9CA3AF" : "#16A34A")
          }
          .width("100%")
          .justifyContent(FlexAlign.SpaceBetween)
          .margin({ bottom: 16 })

          Button(this.isUploading ? "上传中..." : "上传文件")
            .width("100%")
            .height(48)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .backgroundColor(this.isUploading ? "#93C5FD" : "#2563EB")
            .border({ radius: 24 })
            .enabled(!this.isUploading)
            .onClick(() => {
              this.startUpload()
            });
        }
        .width("100%")
        .padding(16)
        .border({ radius: 14 })
        .backgroundColor("#FFFFFF")
        .shadow({ radius: 16, color: "#16000000", offsetX: 0, offsetY: 6 })
        .margin({ top: 14 })
      }
      .width("100%")
      .padding({ left: 18, right: 18, top: 18, bottom: 28 })
    }
    .width("100%")
    .height("100%")
    .backgroundColor("#F3F6FB")
  }

  @Builder
  aiView() {
    Column() {
      Row() {
        Button("返回")
          .height(34)
          .fontSize(13)
          .backgroundColor("#E5E7EB")
          .fontColor("#374151")
          .onClick(() => {
            this.backHome()
          })

        Blank()
      }
      .width("100%")
      .padding({ left: 16, right: 16, top: 12, bottom: 8 })
      .backgroundColor("#FFFFFF")

      TabAi()
        .layoutWeight(1)
    }
    .width("100%")
    .height("100%")
    .backgroundColor("#F3F6FB")
  }

  build() {
    if (this.activePage === 'upload') {
      Column(){
        this.uploadView()
      }.opacity(this.pageOpacity)
    } else if (this.activePage === 'ai') {
      Column(){
        this.aiView()
      }.opacity(this.pageOpacity)
    } else {
      Column(){
        this.homeView()
      }.opacity(this.pageOpacity)
    }
  }
}
