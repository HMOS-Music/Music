import Constants from "../../common/constants/Constants"

@Component
export struct PrivacyPage {
  build() {
    NavDestination() {
      Scroll() {
        Column({ space: 16 }) {
          Text('最后更新日期：2026年6月13日')
            .fontSize(13)
            .fontColor(Color.Gray)
            .width('100%')

          Text('感谢您使用"音乐"应用。我们深知隐私对您的重要性，并致力于保护您的个人信息。本隐私政策旨在向您说明我们如何收集、使用、存储和共享您的信息。')
            .fontSize(15)
            .lineHeight(24)
            .width('100%')

          Text('一、我们收集的信息')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .width('100%')

          Text('1.1 账户信息\n当您登录网易云音乐账号时，我们会获取您的用户昵称、头像和用户ID，用于展示个人资料和同步您的歌单、收藏等数据。\n\n1.2 播放数据\n我们会记录您的播放历史、收藏歌曲和歌单信息，以便为您提供个性化的音乐推荐和便捷的播放体验。\n\n1.3 设备信息\n我们会收集设备型号、操作系统版本和屏幕尺寸等信息，用于适配不同设备的显示效果。')
            .fontSize(15)
            .lineHeight(24)
            .width('100%')

          Text('二、信息的使用方式')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .width('100%')

          Text('2.1 提供服务\n我们使用收集的信息来提供、维护和改进我们的音乐播放服务，包括但不限于：音乐搜索、歌单管理、个性化推荐等功能。\n\n2.2 改善体验\n我们使用播放数据和设备信息来优化应用性能、适配不同屏幕尺寸，并为您提供更好的用户体验。\n\n2.3 不用于广告\n我们不会将您的个人信息用于任何广告目的，也不会基于您的数据进行用户画像分析以投放定向广告。')
            .fontSize(15)
            .lineHeight(24)
            .width('100%')

          Text('三、数据存储与安全')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .width('100%')

          Text('3.1 本地存储\n您的播放历史、歌单缓存和设置偏好等数据主要存储在您的设备本地。您可以在应用设置中随时清理这些数据。\n\n3.2 安全措施\n我们采用业界通行的安全技术和措施来保护您的个人信息，防止未经授权的访问、使用或泄露。\n\n3.3 数据传输\n应用与服务器之间的数据传输采用加密协议，确保您的数据在传输过程中的安全。')
            .fontSize(15)
            .lineHeight(24)
            .width('100%')

          Text('四、第三方服务')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .width('100%')

          Text('4.1 网易云音乐API\n本应用通过第三方API获取音乐数据。当您登录时，您的登录凭证（Cookie）会用于与API进行身份验证。这些数据仅用于获取音乐内容。\n\n4.2 无第三方SDK\n本应用未集成任何第三方分析、广告或追踪SDK。')
            .fontSize(15)
            .lineHeight(24)
            .width('100%')

          Text('五、您的权利')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .width('100%')

          Text('5.1 访问和更正\n您可以随时在应用内查看和更正您的个人信息（如昵称、头像等）。\n\n5.2 数据删除\n您可以在应用设置中清除缓存数据、播放历史和本地存储的数据。退出登录将清除本地保存的登录凭证。\n\n5.3 撤回同意\n您可以通过卸载应用来完全停止所有数据收集。')
            .fontSize(15)
            .lineHeight(24)
            .width('100%')

          Text('六、儿童隐私')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .width('100%')

          Text('本应用不面向13岁以下的儿童。我们不会故意收集儿童的个人信息。如果您是家长或监护人，并发现您的孩子向我们提供了个人信息，请与我们联系，我们将及时删除。')
            .fontSize(15)
            .lineHeight(24)
            .width('100%')

          Text('七、政策更新')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .width('100%')

          Text('我们可能会不时更新本隐私政策。更新后，我们会在应用内显著位置展示更新后的政策。建议您定期查看本政策以了解最新变化。')
            .fontSize(15)
            .lineHeight(24)
            .width('100%')

          Text('八、联系我们')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .width('100%')

          Text('如果您对本隐私政策有任何疑问、意见或建议，请通过以下方式联系我们：\n\nGitHub: https://github.com/HMOS-Music/Music\n\n我们将尽快回复您的请求。')
            .fontSize(15)
            .lineHeight(24)
            .width('100%')

          // 底部留白
          Blank().height(40)
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 16, bottom: 16 })
      }
      .height('100%')
      .width('100%')
      .scrollBar(BarState.Off)
    }
    .title('隐私政策')
    .backgroundColor($r('app.color.background'))
  }
}
