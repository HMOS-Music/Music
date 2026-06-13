import { ToastUtil } from '@pura/harmony-utils'
import { cellphoneLogin, sendCaptcha } from '../../api/loginApi'

@Component
export struct PhoneEmailLogin {
  @Consume('pageInfos') pageInfos: NavPathStack
  @State phone: string = ''
  @State captcha: string = ''
  @State isLogging: boolean = false
  @State isSending: boolean = false
  @State countdown: number = 0
  @State errorMsg: string = ''

  aboutToDisappear() {
    this.countdown = 0
  }

  private startCountdown() {
    this.countdown = 60
    const timer = setInterval(() => {
      this.countdown--
      if (this.countdown <= 0) {
        clearInterval(timer)
      }
    }, 1000)
  }

  private async handleSendCaptcha() {
    if (this.phone.length !== 11) {
      this.errorMsg = '请输入11位手机号码'
      return
    }
    this.errorMsg = ''
    this.isSending = true
    try {
      const errMsg = await sendCaptcha(this.phone)
      if (errMsg) {
        this.errorMsg = errMsg
      } else {
        ToastUtil.showToast('验证码已发送')
        this.startCountdown()
      }
    } finally {
      this.isSending = false
    }
  }

  private async handleLogin() {
    if (this.phone.length !== 11) {
      this.errorMsg = '请输入正确的手机号码'
      return
    }
    if (this.captcha.length < 4) {
      this.errorMsg = '请输入验证码'
      return
    }
    this.errorMsg = ''
    this.isLogging = true
    try {
      const msg = await cellphoneLogin(this.phone, this.captcha)
      if (msg) {
        this.errorMsg = msg
      } else {
        ToastUtil.showToast('登录成功')
        this.pageInfos.pop()
      }
    } catch (e) {
      this.errorMsg = '登录失败: ' + e.message
    } finally {
      this.isLogging = false
    }
  }

  build() {
    NavDestination() {
      Column() {
        // 标题区
        Column({ space: 8 }) {
          Text('手机验证码登录')
            .fontSize(26)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.reverse'))
          Text('输入手机号获取验证码完成登录')
            .fontSize(14)
            .fontColor(Color.Gray)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({ top: 24, bottom: 32 })

        // 手机号
        Column({ space: 6 }) {
          Row({ space: 10 }) {
            Text('+86')
              .fontSize(16)
              .fontColor($r('app.color.reverse'))
              .padding({ right: 6 })
            TextInput({ placeholder: '请输入手机号码', text: this.phone })
              .type(InputType.PhoneNumber)
              .maxLength(11)
              .layoutWeight(1)
              .fontSize(16)
              .backgroundColor(Color.Transparent)
              .border({ width: 0 })
              .onChange((value: string) => {
                this.phone = value
                this.errorMsg = ''
              })
          }
          .width('100%')
          .height(48)
          .padding({ left: 16, right: 16 })
          .backgroundColor($r('app.color.main'))
          .borderRadius(12)
        }
        .width('100%')

        Blank().height(16)

        // 验证码
        Column({ space: 6 }) {
          Row({ space: 10 }) {
            TextInput({ placeholder: '请输入验证码', text: this.captcha })
              .type(InputType.Number)
              .maxLength(6)
              .layoutWeight(1)
              .fontSize(16)
              .height(48)
              .padding({ left: 16, right: 16 })
              .backgroundColor($r('app.color.main'))
              .borderRadius(12)
              .border({ width: 0 })
              .onChange((value: string) => {
                this.captcha = value
                this.errorMsg = ''
              })

            Button(this.isSending ? '发送中' : (this.countdown > 0 ? `${this.countdown}s` : '获取验证码'))
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .height(48)
              .padding({ left: 16, right: 16 })
              .fontColor(Color.White)
              .backgroundColor(this.countdown > 0 || this.isSending ? Color.Gray : Color.Red)
              .borderRadius(12)
              .enabled(this.countdown === 0 && !this.isSending)
              .onClick(() => { this.handleSendCaptcha() })
          }
          .width('100%')
        }
        .width('100%')

        // 错误提示
        if (this.errorMsg) {
          Text(this.errorMsg)
            .fontSize(13)
            .fontColor($r('app.color.app_red'))
            .width('100%')
            .padding({ top: 12, left: 4, right: 4 })
        }

        Blank().height(24)

        // 登录按钮
        Button(this.isLogging ? '登录中...' : '登录')
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.White)
          .width('100%')
          .height(50)
          .backgroundColor(Color.Red)
          .borderRadius(12)
          .enabled(!this.isLogging)
          .onClick(() => { this.handleLogin() })

        Blank().height(16)

        // 其他登录方式
        Row({ space: 6 }) {
            Text('无法收到验证码？试试')
              .fontSize(13)
              .fontColor(Color.Gray)
          Text('扫码登录')
              .fontSize(13)
              .fontColor(Color.Red)
              .fontWeight(FontWeight.Medium)
            .onClick(() => {
              this.pageInfos.replacePathByName('QrCodeLogin', null)
            })
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)

        Blank()
      }
      .width('100%')
      .height('100%')
      .padding({ left: 28, right: 28 })
    }
    .title('手机验证码登录')
    .hideTitleBar(false)
    .backgroundColor($r('app.color.background'))
  }
}
