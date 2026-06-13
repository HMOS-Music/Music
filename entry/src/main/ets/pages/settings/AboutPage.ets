import { AppConstants } from "../../common/constants/AppConstants"
import Constants from "../../common/constants/Constants"
import { StorageConstants } from "../../common/constants/StorageConstants"
import SystemAppUtils from "../../common/utils/system/SystemAppUtils"
import { CommonSettingsCard } from "../../components/cards/SettingsCard"

@Component
export struct AboutPage {
  @StorageProp(StorageConstants.BUNDLE_NAME) bundleName: string = ''
  @Consume('settingsPageInfos') settingsPageInfos: NavPathStack

  build() {
    NavDestination() {
      List({ space: 10 }) {
        ListItem() {
          Column({ space: 20 }) {
            Image($r('app.media.appIcon'))
              .borderRadius(Constants.RADIUS_CARD)
              .width(80)
              .aspectRatio(1)
              .gesture(
                TapGesture({
                  fingers: 1,
                  count: 5
                }).onAction(() => {
                  this.settingsPageInfos.pushPathByName('DebugPage', null)
                })
              )

            Text('音乐')
              .fontWeight(Constants.FONT_WEIGHT_BOLD)
              .fontSize(Constants.FONT_SIZE_TITLE)
              .fontColor($r('app.color.reverse'))
          }
          .width('100%')
        }
        .padding({ bottom: Constants.PADDING_EDGE_TEXT })

        ListItem() {
          Row() {
            Row() {
              Text($r('app.string.version'))
                .textStyle()
            }
            .layoutWeight(1)
            Text(AppConstants.VERSION + ' ' + AppConstants.VER_DESC)
              .textStyle()
          }
          .height(Constants.HEIGHT_SETTINGS_ITEM)
          .width('100%')
          .justifyContent(FlexAlign.SpaceAround)
        }
        .itemStyle()

        ListItemGroup() {
          if(this.bundleName !== AppConstants.BUNDLE_NAME_AG) {
            ListItem() {
              CommonSettingsCard({
                title: 'GitHub',
                action: () => {
                  SystemAppUtils.openInBrowser('https://github.com/HMOS-Music/Music')
                }
              })
            }
          }
          ListItem() {
            CommonSettingsCard({
              title: $r('app.string.privacy_policy'),
              action: () => {
                this.settingsPageInfos.pushPathByName('PrivacyPage', null)
              }
            })
          }
        }
        .itemStyle()
        .divider({ strokeWidth: 0.1, startMargin: 10, endMargin: 10, color: Color.Gray })
      }
      .height('100%')
      .width('100%')
      .scrollBar(BarState.Off)
      .padding(Constants.PADDING_EDGE_DEFAULT)
    }
    .title($r('app.string.About'))
    .backgroundColor($r('app.color.background'))
  }

  @Styles itemStyle() {
    .backgroundColor($r('app.color.main'))
    .padding({ left: Constants.PADDING_EDGE_DEFAULT, right: Constants.PADDING_EDGE_DEFAULT, top: 5, bottom: 5 })
    .margin({ left: Constants.PADDING_EDGE_DEFAULT, right: Constants.PADDING_EDGE_DEFAULT })
    .borderRadius(Constants.RADIUS_CARD)
  }
}

@Extend(Text) function textStyle() {
  .fontSize(16)
  .fontWeight(Constants.FONT_WEIGHT_BOLD)
}