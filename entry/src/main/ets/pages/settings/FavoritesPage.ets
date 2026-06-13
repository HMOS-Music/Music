import { ToastUtil } from "@pura/harmony-utils"
import { getLikeList, getSongDetail } from "../../api/songApi"
import { Song } from "../../common/entities/Song"
import { SongCard } from "../../components/cards/SongCard"
import PlayQueueUtils from "../../common/utils/play/PlayQueueUtils"
import { PlayQueue } from "../../common/model/PlayQueue"
import { playQueue } from "../../common/functions/play/playControl"
import { PLAYMODE } from "../../common/model/Enum"

@Component
export struct FavoritesPage {
  @Consume('pageInfos') pageInfos: NavPathStack
  @StorageProp('bottomRectHeight') bottomRectHeight: number = 0
  @State likedSongs: Song[] = []
  @State likedCount: number = 0
  @State isLoading: boolean = true

  async aboutToAppear(): Promise<void> {
    await this.loadLikedSongs()
  }

  async loadLikedSongs() {
    this.isLoading = true
    try {
      const ids = await getLikeList()
      this.likedCount = ids.length
      if (ids.length > 0) {
        this.likedSongs = await getSongDetail(ids)
      }
    } catch (e) {
      this.likedSongs = []
    }
    this.isLoading = false
  }

  private async playSong(songIndex: number) {
    try {
      if (this.likedSongs.length === 0) return
      const queue: PlayQueue[] = []
      for (let i = 0; i < this.likedSongs.length; i++) {
        const item = this.likedSongs[i]
        queue.push({
          playmode: PLAYMODE.PLAYLIST,
          song: item,
          fileName: '',
          picUrl: item.album ? item.album.picUrl : ''
        })
      }
      await PlayQueueUtils.cleanQueue()
      await PlayQueueUtils.queueAdd_array(queue)
      playQueue(songIndex)
    } catch (e) {
      ToastUtil.showToast('播放失败')
    }
  }

  @Builder
  HeaderCard() {
    Row({ space: 12 }) {
      Stack() {
        Column()
          .width(52)
          .height(52)
          .borderRadius(12)
          .linearGradient({
            direction: GradientDirection.Bottom,
            colors: [['#FF6A6A', 0], ['#FF4444', 1]]
          })
        Image($r('app.media.ic_public_favor_filled'))
          .width(26)
          .height(26)
          .fillColor(Color.White)
      }

      Column({ space: 2 }) {
        Text('我喜欢的音乐')
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.reverse'))
        Text(`${this.likedCount} 首歌曲`)
          .fontSize(13)
          .fontColor(Color.Gray)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Image($r('app.media.ic_public_refresh'))
        .width(20)
        .height(20)
        .fillColor(Color.Gray)
        .onClick(async () => {
          await this.loadLikedSongs()
          ToastUtil.showToast('已刷新')
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.main'))
    .borderRadius(14)
  }

  @Builder
  LoadingView() {
    Column({ space: 12 }) {
      LoadingProgress()
        .width(28)
        .height(28)
        .color($r('app.color.app_red'))
      Text('加载中...')
        .fontSize(13)
        .fontColor(Color.Gray)
    }
    .width('100%')
    .padding({ top: 80, bottom: 80 })
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  EmptyView() {
    Column({ space: 14 }) {
      Image($r('app.media.ic_public_favor_filled'))
        .width(48)
        .height(48)
        .fillColor(Color.Gray)
        .opacity(0.25)
      Text('还没有喜欢的歌曲')
        .fontSize(15)
        .fontColor(Color.Gray)
      Text('去发现页收藏你喜欢的音乐吧')
        .fontSize(12)
        .fontColor(Color.Gray)
        .opacity(0.6)
    }
    .width('100%')
    .padding({ top: 80, bottom: 80 })
    .justifyContent(FlexAlign.Center)
  }

  build() {
    NavDestination() {
      Column({ space: 12 }) {
        this.HeaderCard()

        if (this.isLoading) {
          this.LoadingView()
        } else if (this.likedSongs.length === 0) {
          this.EmptyView()
        } else {
          List({ space: 0 }) {
            ForEach(this.likedSongs, (song: Song, index: number) => {
              ListItem() {
                SongCard({
                  playmode: PLAYMODE.PLAYLIST,
                  song: song,
                  sid: index,
                  picUrl: song.album?.picUrl ?? '',
                  index: index + 1,
                  listPlayAction: () => { this.playSong(index) }
                })
              }
            })

            ListItem() {
              Column()
                .width('100%')
                .height(px2vp(this.bottomRectHeight) + 16)
            }
          }
          .width('100%')
          .layoutWeight(1)
          .divider({ strokeWidth: 0.5, color: 'rgba(0,0,0,0.04)' })
          .scrollBar(BarState.Off)
        }
      }
      .width('100%')
      .height('100%')
      .padding({ left: 12, right: 12, top: 12 })
      .backgroundColor($r('app.color.background'))
    }
    .title('我的喜欢')
    .backgroundColor($r('app.color.background'))
  }
}

