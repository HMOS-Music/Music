import { DialogUtil, ToastUtil } from "@pura/harmony-utils"
import { getLoginStatus, logOut } from "../../api/loginApi"
import { getUserSubCount } from "../../api/userApi"
import { getLikeList } from "../../api/songApi"
import Constants from "../constants/Constants"
import { StorageConstants } from "../constants/StorageConstants"
import { User, User_INITIAL } from "../entities/User"
import { initUserInfo } from "../functions/app/appInit"
import { SettingsPage } from "../../pages/settings/SettingsPage"

@Component
export struct Me {
  @StorageProp(StorageConstants.IS_LOGGED) isLogged: boolean = false
  @StorageProp(StorageConstants.USER) user: User = User_INITIAL
  @StorageProp(StorageConstants.VALID_API_URL) isValidAPI: boolean = true
  @StorageProp(StorageConstants.COOKIE) cookie: string = ''
  @StorageProp(StorageConstants.APP_LOADING) appLoading: boolean = true
  @StorageProp('bottomRectHeight') bottomRectHeight: number = 0
  @State isRefreshing: boolean = false
  @State subCountLoaded: boolean = false
  @State myPlaylistCount: number = 0
  @State mySubPlaylistCount: number = 0
  @State myArtistCount: number = 0
  @State likedCount: number = 0
  @Prop breakpoint: string = 'sm'
  @StorageLink('isShowSettings') isShowSettings: boolean = false
  @Consume('pageInfos') pageInfos: NavPathStack

  private settingsSheetOptions: SheetOptions = {
    preferType: SheetType.CENTER,
    height: SheetSize.LARGE,
    dragBar: false,
    showClose: false,
    scrollSizeMode: ScrollSizeMode.FOLLOW_DETENT,
    backgroundColor: $r('app.color.background'),
    onDisappear: () => { this.isShowSettings = false }
  }

  async aboutToAppear(): Promise<void> {
    if(this.isValidAPI && this.cookie && !this.isLogged) {
      await getLoginStatus(this.cookie)
    }
    if (this.isLogged) {
      await this.loadSubCount()
    }
  }

  async loadSubCount() {
    try {
      const result = await getUserSubCount()
      this.myPlaylistCount = result.createdPlaylistCount || 0
      this.mySubPlaylistCount = result.subPlaylistCount || 0
      this.myArtistCount = result.artistCount || 0
      // 同时加载喜欢的歌曲数
      const likeResult = await getLikeList()
      this.likedCount = likeResult.length
    } catch (e) {
      // 静默失败
    }
    this.subCountLoaded = true
  }

  private async handleRefresh() {
    this.isRefreshing = true
    try {
      await initUserInfo()
      await this.loadSubCount()
      ToastUtil.showToast('刷新成功')
    } catch(e) {
      ToastUtil.showToast('刷新失败')
    } finally {
      this.isRefreshing = false
    }
  }

  build() {
    Scroll() {
      Column({ space: 12 }) {
        // 用户信息卡片
        Column() {
          if (this.isLogged) {
            this.ProfileCard()
          } else if(this.appLoading) {
            Row() {
              LoadingProgress().width(40)
            }
            .width('100%')
            .height(90)
            .justifyContent(FlexAlign.Center)
          } else {
            this.NotLoggedCard()
          }
        }
        .width('100%')
        .borderRadius(16)
        .backgroundColor($r('app.color.main'))
        .padding({ top: 20, bottom: 20, left: 20, right: 20 })

        // 功能列表
        Column({ space: 2 }) {
          if (this.isLogged) {
            this.MenuItem(
              $r('app.media.ic_public_favor_filled'),
              '我的喜欢',
              this.subCountLoaded ? `${this.likedCount} 首` : '收藏的歌曲',
              () => {
                if(this.pageInfos.size() === 0) {
                  this.pageInfos.pushPathByName('FavoritesPage', null, this.breakpoint === 'lg' ? false : true)
                } else {
                  this.pageInfos.replacePath({ name: 'FavoritesPage', param: null }, { launchMode: LaunchMode.MOVE_TO_TOP_SINGLETON })
                }
              }
            )

            Divider().strokeWidth(0.5).color(Color.Gray).opacity(0.3).margin({ left: 48 })
          }

          this.MenuItem(
            $r('app.media.ic_public_folder_filled'),
            $r('app.string.LocalSongs'),
            '管理本地音乐文件',
            () => {
              if(this.pageInfos.size() === 0) {
                this.pageInfos.pushPathByName('LocalSongPage', null, this.breakpoint === 'lg' ? false : true)
              } else {
                this.pageInfos.replacePath({ name: 'LocalSongPage', param: null }, { launchMode: LaunchMode.MOVE_TO_TOP_SINGLETON })
              }
            }
          )

          Divider().strokeWidth(0.5).color(Color.Gray).opacity(0.3).margin({ left: 48 })

          this.MenuItem(
            $r('app.media.ic_public_settings_filled'),
            $r('app.string.settings'),
            '应用设置与偏好',
            () => { this.isShowSettings = true }
          )
        }
        .width('100%')
        .borderRadius(16)
        .backgroundColor($r('app.color.main'))
        .padding({ top: 4, bottom: 4 })

      }
      .width('100%')
      .constraintSize({ minWidth: 200, maxWidth: 500 })
      .backgroundColor($r('app.color.background'))
      .padding({ left: 16, right: 16, bottom: px2vp(this.bottomRectHeight) + Constants.HEIGHT_MINI + 20 })
    }
    .width('100%')
    .height('100%')
    .align(Alignment.Top)
    .scrollBar(BarState.Off)
    .bindSheet(this.isShowSettings, this.SettingsSheet(), this.settingsSheetOptions)
  }

  @Builder ProfileCard() {
    Column({ space: 14 }) {
      Row({ space: 16 }) {
        Image(this.user.data.profile.avatarUrl + '?param=256y256')
          .width(68)
          .aspectRatio(1)
          .borderRadius(34)
          .border({ width: 2, color: Color.White })
          .shadow({ radius: 6, color: 'rgba(0,0,0,0.08)', offsetY: 2 })

        Column({ space: 4 }) {
          Row({ space: 8 }) {
            Text(this.user.data.profile.nickname)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.reverse'))

            if(this.user.data.account.vipType !== 0) {
              Text(this.user.data.account.vipType === 110 ? 'SVIP' : 'VIP')
                .fontSize(10)
                .fontColor(Color.White)
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .backgroundColor(this.user.data.account.vipType === 110 ? Color.Orange : $r('app.color.app_red'))
                .borderRadius(4)
            }
          }

          if (this.subCountLoaded) {
            Row({ space: 12 }) {
              this.StatItem(this.myPlaylistCount.toString(), '创建')
              Text('|').fontSize(11).fontColor(Color.Gray).opacity(0.4)
              this.StatItem(this.mySubPlaylistCount.toString(), '收藏')
              Text('|').fontSize(11).fontColor(Color.Gray).opacity(0.4)
              this.StatItem(this.myArtistCount.toString(), '关注')
            }
          } else {
            Text('点击退出登录')
              .fontSize(11)
              .fontColor(Color.Gray)
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Image($r('app.media.ic_public_refresh'))
          .width(22)
          .aspectRatio(1)
          .fillColor(this.isRefreshing ? Color.Red : Color.Gray)
          .enabled(!this.isRefreshing)
          .onClick(() => { this.handleRefresh() })
      }
      .width('100%')
      .onClick(() => { this.LogOut() })
    }
  }

  @Builder StatItem(count: string, label: string) {
    Column({ space: 1 }) {
      Text(count)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.reverse'))
      Text(label)
        .fontSize(10)
        .fontColor(Color.Gray)
    }
  }

  @Builder NotLoggedCard() {
    Row({ space: 16 }) {
      Image($r('app.media.ic_user_portrait'))
        .width(68)
        .aspectRatio(1)
        .borderRadius(34)
        .opacity(0.6)

      Column({ space: 4 }) {
        Text('未登录')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.reverse'))
        Text('点击登录，发现更多好音乐')
          .fontSize(12)
          .fontColor(Color.Gray)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Image($r('app.media.ic_public_arrow_right'))
        .width(18)
        .aspectRatio(1)
        .fillColor(Color.Gray)
    }
    .width('100%')
    .onClick(() => {
      this.pageInfos.pushPathByName('LoginPage', null,
        this.breakpoint === 'lg' && this.pageInfos.size() === 0 ? false : true)
    })
  }

  @Builder RefreshIcon() {
    if(this.isRefreshing) {
      LoadingProgress().width(22)
    } else {
      Image($r('app.media.ic_public_refresh'))
        .width(22)
        .aspectRatio(1)
        .fillColor(Color.Gray)
        .onClick(() => { this.handleRefresh() })
    }
  }

  @Builder MenuItem(icon: ResourceStr, title: string | ResourceStr, desc: string, action: () => void) {
    Row() {
      Image(icon)
        .width(22)
        .aspectRatio(1)
        .fillColor(Color.Red)
      Column({ space: 2 }) {
        Text(title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.reverse'))
        Text(desc)
          .fontSize(12)
          .fontColor(Color.Gray)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .padding({ left: 12 })

      Image($r('app.media.ic_public_arrow_right'))
        .width(16)
        .aspectRatio(1)
        .fillColor(Color.Gray)
    }
    .width('100%')
    .height(60)
    .padding({ left: 16, right: 16 })
    .borderRadius(12)
    .onClick(action)
  }

  @Builder SettingsSheet() {
    SettingsPage()
  }

  private LogOut() {
    DialogUtil.showPrimaryDialog({
      title: '确认退出',
      message: '退出登录后将清除本地缓存数据',
      primaryButton: "取消",
      secondaryButton: {
        value: '退出',
        fontColor: Color.Red,
        action: async () => {
          let result = await logOut()
          if(result) {
            ToastUtil.showToast('已退出登录')
          } else {
            ToastUtil.showToast('退出登录失败')
          }
        }
      }
    })
  }
}
