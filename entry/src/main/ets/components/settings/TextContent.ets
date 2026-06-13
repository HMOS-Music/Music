import { AppConstants } from "../../common/constants/AppConstants"
import Constants from "../../common/constants/Constants"

@Component
export struct VersionCard {
  @Consume('settingsPageInfos') settingsPageInfos: NavPathStack

  build() {
    ListItem() {
      Button() {
        Row() {
          Text($r('app.string.About'))
            .fontSize(Constants.FONT_SIZE_COMMON)
            .fontWeight(Constants.FONT_WEIGHT_BOLD)
          Image($r('app.media.ic_public_arrow_right'))
            .width(Constants.FONT_SIZE_TITLE)
            .fillColor(Color.Gray)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
      }
      .height(Constants.HEIGHT_SETTINGS_ITEM)
      .backgroundColor(Color.Transparent)
      .padding(Constants.PADDING_EDGE_DEFAULT)
      .gesture(
        LongPressGesture({
        }).onAction(() => {
          this.settingsPageInfos.pushDestinationByName('DebugPage', null)
        })
      )
      .onClick(() => {
        this.settingsPageInfos.pushPathByName('AboutPage', null)
      })
    }
  }
}