@Component
export struct TabLight {
  @State powerOn: boolean = true
  @State autoAdjust: boolean = true
  @State humanSense: boolean = true
  @State lightLevel: number = 65
  @State sceneMode: string = 'office'
  @State ambientLux: number = 420
  @State energyToday: number = 0.42
  @State abnormal: boolean = false
  // 灯光圆环的缩放比例，用来做开关灯和场景切换时的轻微动画。
  @State lightHaloScale: number = 1

  aboutToAppear(): void {
    this.lightHaloScale = 1
  }

  aboutToDisappear(): void {
    // 离开灯光页时恢复默认演示数据，下一次进入页面能从稳定状态开始。
    this.powerOn = true
    this.autoAdjust = true
    this.humanSense = true
    this.lightLevel = 65
    this.sceneMode = 'office'
    this.ambientLux = 420
    this.energyToday = 0.42
    this.abnormal = false
    this.lightHaloScale = 1
  }

  // 切换预设场景：办公、睡眠、阅读会对应不同亮度、光照和能耗展示。
  applyScene(mode: string): void {
    // 第一段动画负责更新数据并让灯光圆环轻微放大，提示用户场景已切换。
    animateTo({ duration: 220, curve: Curve.EaseInOut }, () => {
      this.sceneMode = mode
      this.lightHaloScale = 1.04
      if (mode === 'office') {
        this.lightLevel = 75
        this.ambientLux = 520
        this.energyToday = 0.48
        this.abnormal = false
      } else if (mode === 'sleep') {
        this.lightLevel = 20
        this.ambientLux = 80
        this.energyToday = 0.18
        this.abnormal = false
      } else {
        this.lightLevel = 55
        this.ambientLux = 360
        this.energyToday = 0.36
        this.abnormal = false
      }
    })
    // 第二段动画把圆环恢复到正常大小，避免界面停留在放大状态。
    animateTo({ duration: 180, curve: Curve.EaseOut }, () => {
      this.lightHaloScale = 1
    })
  }

  @Builder
  metricCard(title: string, value: string, subText: string) {
    Column() {
      Text(title)
        .fontSize(12)
        .fontColor('#64748B')
      Text(value)
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#0F172A')
        .margin({ top: 6 })
      Text(subText)
        .fontSize(11)
        .fontColor('#94A3B8')
        .margin({ top: 4 })
    }
    .alignItems(HorizontalAlign.Start)
    .width('31%')
    .padding(12)
    .border({ radius: 8 })
    .backgroundColor('#FFFFFF')
  }

  @Builder
  sceneCard(title: string, mode: string, sceneDesc: string) {
    Column() {
      Text(title)
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.sceneMode === mode ? '#FFFFFF' : '#1E293B')
      Text(sceneDesc)
        .fontSize(11)
        .fontColor(this.sceneMode === mode ? '#DBEAFE' : '#64748B')
        .margin({ top: 6 })
    }
    .alignItems(HorizontalAlign.Start)
    .width('31%')
    .height(72)
    .padding(12)
    .border({ radius: 8 })
    .backgroundColor(this.sceneMode === mode ? '#2563EB' : '#FFFFFF')
    .onClick(() => {
      this.applyScene(mode)
    })
  }

  build() {
    Scroll() {
      Column() {
        Row() {
          Column() {
            Text('智能灯光调光系统')
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#0F172A')
            Text('光照感应 · 人体感应 · 场景模式')
              .fontSize(12)
              .fontColor('#64748B')
              .margin({ top: 6 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Toggle({ type: ToggleType.Switch, isOn: this.powerOn })
            .selectedColor('#2563EB')
            .onChange((checked: boolean) => {
              // 开关灯时同步改变状态和圆环缩放，让“灯光变化”更容易被看见。
              animateTo({ duration: 220, curve: Curve.EaseInOut }, () => {
                this.powerOn = checked
                this.lightHaloScale = checked ? 1.03 : 0.96
              })
              animateTo({ duration: 180, curve: Curve.EaseOut }, () => {
                this.lightHaloScale = 1
              })
            })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        Stack() {
          Circle()
            .width(210)
            .height(210)
            .fill(this.powerOn ? '#DBEAFE' : '#E5E7EB')
          Circle()
            .width(150)
            .height(150)
            .fill(this.powerOn ? '#60A5FA' : '#CBD5E1')
            .opacity(this.powerOn ? this.lightLevel / 100 : 0.35)
          Column() {
            Text(this.powerOn ? `${this.lightLevel}%` : 'OFF')
              .fontSize(34)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.powerOn ? '#0F172A' : '#64748B')
            Text('当前亮度')
              .fontSize(12)
              .fontColor('#64748B')
              .margin({ top: 4 })
          }
        }
        .width('100%')
        .height(240)
        .margin({ top: 18 })
        .scale({ x: this.lightHaloScale, y: this.lightHaloScale })

        Column() {
          Row() {
            Text('亮度调节')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#111827')
            Text('步进 5%')
              .fontSize(12)
              .fontColor('#2563EB')
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)

          Slider({
            value: this.lightLevel,
            min: 0,
            max: 100,
            step: 5,
            style: SliderStyle.OutSet
          })
            .blockColor('#2563EB')
            .selectedColor('#60A5FA')
            .trackColor('#E2E8F0')
            .margin({ top: 14 })
            .onChange((value: number) => {
              // 滑杆步进是 5%，对应需求里的“亮度调节精度≤5%”演示。
              animateTo({ duration: 120, curve: Curve.EaseOut }, () => {
                this.lightLevel = value
                this.powerOn = value > 0
              })
            })
        }
        .width('100%')
        .padding(16)
        .border({ radius: 8 })
        .backgroundColor('#FFFFFF')

        Row() {
          this.sceneCard('办公', 'office', '高亮冷白')
          this.sceneCard('睡眠', 'sleep', '低亮暖光')
          this.sceneCard('阅读', 'reading', '柔和护眼')
        }
        .width('100%')
        .margin({ top: 12 })
        .justifyContent(FlexAlign.SpaceBetween)

        Column() {
          Row() {
            Column() {
              Text('光照感应自动调光')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor('#111827')
              Text(`环境光 ${this.ambientLux} lx`)
                .fontSize(11)
                .fontColor('#64748B')
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Toggle({ type: ToggleType.Switch, isOn: this.autoAdjust })
              .selectedColor('#22C55E')
              .onChange((checked: boolean) => {
                // 自动调光开启后，根据环境光模拟一个更合适的亮度值。
                animateTo({ duration: 180, curve: Curve.EaseInOut }, () => {
                  this.autoAdjust = checked
                  if (checked) {
                    this.lightLevel = this.ambientLux > 450 ? 45 : 70
                  }
                })
              })
          }
          .width('100%')
          .padding({ top: 12, bottom: 12 })
          .justifyContent(FlexAlign.SpaceBetween)

          Divider().color('#E5E7EB')

          Row() {
            Column() {
              Text('人体感应启停')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor('#111827')
              Text(this.humanSense ? '检测到人员，保持照明' : '手动常亮模式')
                .fontSize(11)
                .fontColor('#64748B')
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Toggle({ type: ToggleType.Switch, isOn: this.humanSense })
              .selectedColor('#22C55E')
              .onChange((checked: boolean) => {
                animateTo({ duration: 180, curve: Curve.EaseInOut }, () => {
                  this.humanSense = checked
                })
              })
          }
          .width('100%')
          .padding({ top: 12, bottom: 12 })
          .justifyContent(FlexAlign.SpaceBetween)
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
        .border({ radius: 8 })
        .backgroundColor('#FFFFFF')
        .margin({ top: 12 })

        Row() {
          this.metricCard('今日能耗', `${this.energyToday.toFixed(2)} kWh`, '实时估算')
          this.metricCard('响应时间', '≤100ms', '前端演示目标')
          this.metricCard('调光精度', '5%', '滑杆步进')
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .margin({ top: 12 })

        Row() {
          Column() {
            Text(this.abnormal ? '异常提醒' : '系统状态正常')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.abnormal ? '#B91C1C' : '#166534')
            Text(this.abnormal ? '检测到能耗波动，请检查 LED 驱动模块' : '传感器在线，低功耗策略已启用')
              .fontSize(12)
              .fontColor(this.abnormal ? '#DC2626' : '#16A34A')
              .margin({ top: 6 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Button(this.abnormal ? '恢复' : '模拟异常')
            .fontSize(12)
            .height(34)
            .backgroundColor(this.abnormal ? '#16A34A' : '#EF4444')
            .onClick(() => {
              // 赛事演示时可手动触发异常提醒，方便展示能耗/硬件状态告警能力。
              animateTo({ duration: 180, curve: Curve.EaseInOut }, () => {
                this.abnormal = !this.abnormal
              })
            })
        }
        .width('100%')
        .padding(16)
        .border({ radius: 8 })
        .backgroundColor(this.abnormal ? '#FEF2F2' : '#F0FDF4')
        .margin({ top: 12, bottom: 24 })
      }
      .width('100%')
      .padding(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F1F5F9')
  }
}
