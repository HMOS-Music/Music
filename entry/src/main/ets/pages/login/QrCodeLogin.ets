import { ToastUtil } from '@pura/harmony-utils';
import { checkQrLogin, getQrCode } from '../../api/qrCodeApi';

@Component
export struct QrCodeLogin {
  @Consume('pageInfos') pageInfos: NavPathStack
  @State qrCode: string[] = []
  @State statusText: string = '等待扫码'
  @State isLoading: boolean = true
  @State isExpired: boolean = false
  private timer: number = -1

  async aboutToAppear() {
    try {
      this.qrCode = await getQrCode()
      this.isLoading = false
      this.startPolling()
    } catch (e) {
      this.statusText = '获取二维码失败'
      this.isLoading = false
    }
  }

  aboutToDisappear() {
    this.stopPolling()
  }

  private startPolling() {
    this.stopPolling()
    this.timer = setInterval(async () => {
      await this.checkStatus()
    }, 3000)
  }

  private stopPolling() {
    if (this.timer !== -1) {
      clearInterval(this.timer)
      this.timer = -1
    }
  }

  private async checkStatus() {
    try {
      const result = await checkQrLogin(this.qrCode[0])
      if (result) {
        this.stopPolling()
        ToastUtil.showToast('登录成功')
        this.pageInfos.pop()
      }
    } catch (e) {
      let msg: string = (e as Error).message ?? ''
      if (msg.includes('800') || msg.includes('过期') || msg.includes('404')) {
        this.stopPolling()
        this.isExpired = true
        this.statusText = '二维码已过期'
        ToastUtil.showToast('二维码已过期')
      }
    }
  }

  private async refreshQrCode() {
    this.isExpired = false
    this.isLoading = true
    try {
      this.qrCode = await getQrCode()
      this.statusText = '等待扫码'
      this.isLoading = false
      this.startPolling()
    } catch (e) {
      this.statusText = '获取二维码失败'
      this.isLoading = false
    }
  }

  build() {
    NavDestination() {
      Column() {
        if (this.isLoading) {
          Column({ space: 16 }) {
            LoadingProgress().width(40)
            Text('正在生成二维码...')
              .fontColor($r('app.color.reverse'))
          }
          .height('100%')
          .justifyContent(FlexAlign.Center)
        } else {
          Column({ space: 24 }) {
            Text('请使用网易云音乐App扫码登录')
              .fontSize(16)
              .fontColor($r('app.color.reverse'))
              .textAlign(TextAlign.Center)

            if (this.qrCode.length > 0 && !this.isExpired) {
              Column({ space: 16 }) {
                Image(this.qrCode[1])
                  .width(220)
                  .aspectRatio(1)
                  .borderRadius(12)

                Row({ space: 6 }) {
                  if (this.statusText.includes('成功') || this.statusText.includes('授权')) {
                    LoadingProgress().width(18)
                  }
                  Text(this.statusText)
                    .fontSize(14)
                    .fontColor(Color.Gray)
                }
              }
              .alignItems(HorizontalAlign.Center)
            }

            if (this.isExpired) {
              Column({ space: 16 }) {
                Text('二维码已过期')
                  .fontSize(15)
                  .fontColor(Color.Red)
                Button('刷新二维码')
                  .fontSize(15)
                  .fontColor(Color.White)
                  .backgroundColor(Color.Red)
                  .borderRadius(12)
                  .height(44)
                  .padding({ left: 24, right: 24 })
                  .onClick(() => { this.refreshQrCode() })
              }
              .alignItems(HorizontalAlign.Center)
            }

            Text('扫描二维码后自动完成登录')
              .fontSize(12)
              .fontColor(Color.Gray)
          }
          .width('100%')
          .padding({ left: 24, right: 24 })
          .justifyContent(FlexAlign.Center)
          .layoutWeight(1)
        }
      }
      .height('100%')
      .width('100%')
    }
    .title('扫码登录')
    .hideTitleBar(false)
    .backgroundColor($r('app.color.background'))
  }
}
