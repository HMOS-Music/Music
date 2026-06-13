import Constants from '../../common/constants/Constants'

/**
 * 登录页面
 */

@Component
export struct LoginPage {
  @Consume('pageInfos') pageInfos: NavPathStack

  build() {
    NavDestination() {
      Column() {
        // Logo区域
        Column({ space: 12 }) {
          Image($r('app.media.appIcon'))
            .width(80)
            .aspectRatio(1)
            .borderRadius(20)

          Text('音乐')
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.reverse'))

          Text('登录网易云音乐账号，发现更多好音乐')
            .fontSize(14)
            .fontColor(Color.Gray)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .height(200)
        .justifyContent(FlexAlign.Center)

        // 登录方式
        Column({ space: 16 }) {
          // 手机验证码登录
          Button() {
            Row({ space: 12 }) {
              Image($r('app.media.ic_celiakeyboard_default'))
                .width(24)
                .aspectRatio(1)
                .fillColor(Color.Orange)
              Column({ space: 2 }) {
                Text('手机验证码登录')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.reverse'))
                Text('使用短信验证码快速登录')
                  .fontSize(12)
                  .fontColor(Color.Gray)
              }
              .alignItems(HorizontalAlign.Start)
              Blank()
              Image($r('app.media.ic_public_arrow_right'))
                .width(18)
                .aspectRatio(1)
                .fillColor(Color.Gray)
            }
            .width('100%')
            .padding({ left: 18, right: 18 })
          }
          .height(64)
          .backgroundColor($r('app.color.main'))
          .borderRadius(14)
          .onClick(() => {
            this.pageInfos.replacePathByName('PhoneEmailLogin', null)
          })

          // 二维码登录
          Button() {
            Row({ space: 12 }) {
              Image($r('app.media.ic_public_input_code'))
                .width(24)
                .aspectRatio(1)
                .fillColor(Color.Red)
              Column({ space: 2 }) {
                Text('二维码登录')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.reverse'))
                Text('使用网易云音乐App扫码登录')
                  .fontSize(12)
                  .fontColor(Color.Gray)
              }
              .alignItems(HorizontalAlign.Start)
              Blank()
              Image($r('app.media.ic_public_arrow_right'))
                .width(18)
                .aspectRatio(1)
                .fillColor(Color.Gray)
            }
            .width('100%')
            .padding({ left: 18, right: 18 })
          }
          .height(64)
          .backgroundColor($r('app.color.main'))
          .borderRadius(14)
          .onClick(() => {
            this.pageInfos.replacePathByName('QrCodeLogin', null)
          })
        }
        .width('100%')
        .padding({ left: 24, right: 24 })
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)

        // 底部提示
        Text('登录即表示同意《隐私政策》')
          .fontSize(12)
          .fontColor(Color.Gray)
          .padding({ bottom: 40 })
      }
      .height('100%')
      .width('100%')
    }
    .title('登录')
    .hideTitleBar(false)
    .backgroundColor($r('app.color.background'))
  }
}
