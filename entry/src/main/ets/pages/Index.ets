import { Explore } from '../common/view/Explore'
import { BottomBarComponent } from '../components/play/BottomBarComponent';
import Constants from '../common/constants/Constants';
import {
  AlbumParam,
  ArtistParam,
  CommonParam } from '../common/model/PageParams';
import { Me } from '../common/view/Me';
import { StorageConstants } from '../common/constants/StorageConstants';
import BreakpointUtils from '../common/utils/system/BreakpointUtils';
import { EmitterUtil } from '@pura/harmony-utils';
import { EmitterConstants } from '../common/constants/EmitterConstants';
import { PageMap } from '../common/model/PageMap';
import { FloatLyric, FloatLyric_INITIAL } from '../common/model/Settings';
import { lyricsPipManager } from './lyrics/PipLyrics';

@Entry
@Component
struct Index {
  @Provide('pageInfos') pageInfos: NavPathStack = new NavPathStack()
  @StorageProp(StorageConstants.TOP_RECT_HEIGHT) topRectHeight: number = 0
  @StorageProp(StorageConstants.BOTTOM_RECT_HEIGHT) bottomRectHeight: number = 0
  @StorageProp(StorageConstants.VALID_API_URL) validApiUrl: boolean = true
  @StorageProp(StorageConstants.BREAKPOINT_WIDTH) widBp: string = 'sm'
  @StorageProp(StorageConstants.FLOAT_LYRIC_STYLE) floatLyric: FloatLyric = FloatLyric_INITIAL
  @State currentHour: number = 0
  @State tabCurrentIndex: number = 0
  @State index: number = 0
  private tabController: TabsController = new TabsController()
  async aboutToAppear(): Promise<void> {
    BreakpointUtils.register()
    // const isFirstLaunch = await PreferencesUtils.getPreferenceValue<boolean>(StorageConstants.USER_PREF, 'isFirstLaunch', true)
    // if(isFirstLaunch) {
    //   PreferencesUtils.putPreferenceValue(StorageConstants.USER_PREF, 'isFirstLaunch', false)
    // }
    EmitterUtil.onSubscribe(EmitterConstants.PUSH_PAGE, <T extends ArtistParam | AlbumParam>(param: CommonParam<T>) => {
      if(!this.pageInfos.getAllPathName().includes(param.pageName)) {
        this.pageInfos.pushPathByName(param.pageName, param.param, this.pageInfos.size() === 0 && this.widBp === 'lg' ? false : true)
      } else {
        this.pageInfos.replacePath({ name: param.pageName, param: param.param }, { launchMode: LaunchMode.MOVE_TO_TOP_SINGLETON })
      }
    })
  }

  aboutToDisappear(): void {
    BreakpointUtils.unregister()
  }

  onPageShow(): void {
    this.currentHour = new Date().getHours()
    AppStorage.setOrCreate(StorageConstants.IS_IN_FOREGROUND, true)
    if(this.floatLyric.on) lyricsPipManager.startPip()
  }

  onPageHide(): void {
    AppStorage.setOrCreate(StorageConstants.IS_IN_FOREGROUND, false)
  }

  private getMenuItems(): NavigationMenuItem[] {
    let items: NavigationMenuItem[] = []
    if(this.index !== 1) {
      items.push({
        value: 'Search',
        icon: $r('app.media.ic_public_search_filled'),
        action: () => {
          this.pageInfos.clear()
          this.pageInfos.pushPathByName('SearchPage', null, (this.widBp === 'lg') && this.pageInfos.size() === 0 ? false : true)
        }
      })
    }
    if(this.pageInfos.size() > 0 && this.widBp === 'lg') {
      items.push({
        value: 'Clear',
        icon: $r('app.media.ic_public_cancel'),
        action: () => {
          this.pageInfos.clear()
        }
      })
    }
    // if(this.index === 1) {
    //   items.push({
    //     value: 'AddPlayList',
    //     icon: $r('app.media.ic_public_add_norm'),
    //     action: () => {
    //       this.addPlayListDialog.open()
    //     }
    //   })
    // }
    if(this.index === 1) {
      items.push({
        value: 'Settings',
        icon: $r('app.media.ic_public_settings'),
        action: () => {
          AppStorage.setOrCreate('isShowSettings', true)
        }
      })
    }
    return items
  }

  build() {
    Navigation(this.pageInfos) {
      Stack({ alignContent: Alignment.Bottom }) {
        Column() {
          // 顶部Tab栏
          Row() {
            Row() {
              this.TopTabItem(0, $r('app.string.Explore'))
              this.TopTabItem(1, $r('app.string.Me'))
            }
            .layoutWeight(1)

            Button() {
              Image($r('app.media.ic_public_search_filled'))
                .width(22)
                .height(22)
            }
            .backgroundColor(Color.Transparent)
            .width(40)
            .height(40)
            .onClick(() => {
              this.pageInfos.clear()
              this.pageInfos.pushPathByName('SearchPage', null,
                this.widBp === 'lg' && this.pageInfos.size() === 0 ? false : true)
            })
          }
          .height(44)
          .width('100%')
          .alignItems(VerticalAlign.Center)
          .padding({ left: Constants.PADDING_EDGE_DEFAULT })

          // 内容区
          Tabs({ controller: this.tabController, index: this.tabCurrentIndex }) {
            TabContent() { Explore({ currentHour: this.currentHour }) }
            TabContent() { Me({ breakpoint: this.widBp }) }
          }
          .barHeight(0)
          .layoutWeight(1)
          .edgeEffect(EdgeEffect.None)
          .animationDuration(300)
          .onAnimationStart((from, target) => {
            this.index = target
          })
          .onChange((index) => { this.index = index })
          .width('100%')
        }
        .width('100%')
        .height('100%')
        .padding({ top: 8 })

        BottomBarComponent()
          .padding({
            left: Constants.PADDING_EDGE_DEFAULT,
            right: Constants.PADDING_EDGE_DEFAULT,
            bottom: Constants.PADDING_EDGE_DEFAULT + 2
          })
          .backgroundColor(Color.Transparent)
      }
    }
    .height('100%')
    .width('100%')
    .navBarWidth('50%')
    .navBarPosition(NavBarPosition.Start)
    .mode((this.widBp == 'lg' && this.pageInfos.size() > 0) ? NavigationMode.Split : NavigationMode.Stack)
    .enableModeChangeAnimation(true)
    .hideBackButton(true)
    .hideTitleBar(true)
    .backgroundColor($r('app.color.background'))
    .navDestination(PageMap)
    .menus(this.getMenuItems())
    .animation({ duration: 500, curve: Curve.Smooth })
  }

  @Builder TopTabItem(index: number, text: string | ResourceStr) {
    Text(text)
      .fontSize(this.index == index ? 20 : 16)
      .fontWeight(this.index == index ? FontWeight.Bold : FontWeight.Medium)
      .fontColor(this.index == index ? $r('app.color.reverse') : Color.Gray)
      .padding({ right: 20 })
      .onClick(() => {
        this.tabController.changeIndex(index)
      })
  }




}