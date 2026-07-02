import { http } from '@kit.NetworkKit';
import { BASE_PROMPT, DEEP_SEEK_URL, RequestBody, TOKEN } from '../model/Entity';

@Component
export struct TabAi {
  @State message: string = ''
  @State listMsg: string[] = ['你好，我是小艺，可以帮你分析用车、灯光控制和系统演示问题。']
  @State roleList: string[] = ['assistant']
  // 请求中标记：用于禁用发送按钮，避免同一时间连续发送多条请求。
  @State isLoading: boolean = false

  // 调用 DeepSeek 的主流程：先把用户问题显示到列表里，再等待接口返回助手回复。
  submitDeepSeekTask(): void {
    let question = this.message.trim()
    // 空消息不发送；接口还没返回时也不重复发送，避免消息顺序混乱。
    if (question.length === 0 || this.isLoading) {
      return
    }

    // 先更新本地聊天记录，让用户点击发送后能马上看到自己的问题。
    this.listMsg.push(question)
    this.roleList.push('user')
    this.message = ''
    this.isLoading = true

    const requestBody: RequestBody = {
      model: 'deepseek-chat',
      messages: [
        { role: 'system', content: BASE_PROMPT },
        { role: 'user', content: question }
      ],
      max_tokens: 1024,
      temperature: 0.7
    }

    // 每次发送时创建一个 HTTP 请求对象，用完后由系统回收。
    let httpRequest = http.createHttp();
    httpRequest.request(`${DEEP_SEEK_URL}`, {
      method: http.RequestMethod.POST,
      header: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${TOKEN}`
      },
      extraData: JSON.stringify(requestBody),
      connectTimeout: 30000,
      readTimeout: 60000
    }).then((data) => {
      // DeepSeek 返回的是 JSON 字符串，需要解析出 choices[0].message.content。
      console.info(`deepseek-chat info success : ${JSON.stringify(data.result)}`)
      let rst: ESObject = JSON.parse(data.result.toString())
      let list: Array<ESObject> = rst['choices'] as Array<ESObject>
      if (list.length > 0) {
        this.listMsg.push(list[0]['message']['content'])
        this.roleList.push('assistant')
      }
      this.isLoading = false
    }).catch((err: ESObject) => {
      // 网络、Key、接口地址任一处异常都会进入这里，并给用户一条可见提示。
      this.isLoading = false
      this.listMsg.push('请求失败，请检查网络或 DeepSeek 配置。')
      this.roleList.push('assistant')
      console.error(`deepseek-chat info fail : ${JSON.stringify(err)}`)
    })
  }

  @Builder
  chatBubble(content: string, role: string) {
    Row() {
      if (role === 'user') {
        Blank()
        Column() {
          Text(content)
            .fontSize(15)
            .fontColor('#FFFFFF')
            .lineHeight(22)
            .padding(12)
            .backgroundColor('#2563EB')
            .border({ radius: 14 })
        }
        .width('78%')
        .alignItems(HorizontalAlign.End)
      } else {
        Column() {
          Text(content)
            .fontSize(15)
            .fontColor('#111827')
            .lineHeight(22)
            .padding(12)
            .backgroundColor('#FFFFFF')
            .border({ radius: 14, width: 1, color: '#E5E7EB' })
        }
        .width('78%')
        .alignItems(HorizontalAlign.Start)
        Blank()
      }
    }
    .width('100%')
    .margin({ bottom: 12 })
  }

  build() {
    Column() {
      Row() {
        Column() {
          Text('小艺')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#111827')
          Text('基于DeepSeek的智能车载助手')
            .fontSize(12)
            .fontColor('#6B7280')
            .margin({ top: 5 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text(this.isLoading ? '思考中' : '在线')
          .fontSize(12)
          .fontColor(this.isLoading ? '#D97706' : '#16A34A')
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
          .backgroundColor(this.isLoading ? '#FEF3C7' : '#DCFCE7')
          .border({ radius: 12 })
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 18, bottom: 14 })
      .backgroundColor('#FFFFFF')

      List() {
        ForEach(this.listMsg, (item: string, index: number) => {
          ListItem() {
            this.chatBubble(item, this.roleList[index])
          }
        })
      }
      .width('100%')
      .layoutWeight(1)
      .padding({ left: 16, right: 16, top: 16 })

      Row() {
        TextInput({ text: this.message, placeholder: '输入你的问题...' })
          .height(44)
          .layoutWeight(1)
          .fontSize(15)
          .backgroundColor('#F9FAFB')
          .border({ radius: 22, width: 1, color: '#E5E7EB' })
          .padding({ left: 14, right: 14 })
          .onChange((val: string) => {
            this.message = val
          })

        Button(this.isLoading ? '...' : '发送')
          .width(72)
          .height(44)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .backgroundColor(this.isLoading ? '#93C5FD' : '#2563EB')
          .border({ radius: 22 })
          .margin({ left: 10 })
          .enabled(!this.isLoading)
          .onClick(() => {
            this.submitDeepSeekTask()
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 16 })
      .backgroundColor('#FFFFFF')
    }
    .height('100%')
    .width('100%')
    .backgroundColor('#F3F6FB')
  }
}
