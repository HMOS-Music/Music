import { DialogUtil, ToastUtil} from "@pura/harmony-utils";
import Constants from "../constants/Constants";
import { getTopList } from "../../api/topListApi";
import { TopListItemCard } from "../../components/cards/TopListItemCard";
import { StorageConstants } from "../constants/StorageConstants";
import { getPersonalizedList } from "../../api/playListApi";
import { PersonalizedCard } from "../../components/cards/PersonalizedCard";
import { IndexRecommend } from "./IndexRecommend";
import { PersonalizedSkeletion } from "../../components/skeleton/Skeleton";
import RelationalStoreUtils from "../utils/data/RelationalStoreUtils";
import { FileCard } from "../../components/cards/FileCard";
import { PickerUtil } from "@pura/picker_utils";
import FileUtils from "../utils/file/FileUtils";
import { PersonalListItem, TopListItem } from "../entities/Recommend";
import { LocalSong } from "../entities/Song";
import { PlayList, Creator } from "../entities/PlayList";
import { PlayListPageParam } from "../model/PageParams";
import { NewSongCard } from "../../components/cards/NewSongCard";
import { getRecommendResource, RecommendResourceItem, getPersonalizedNewsong, NewSongItem } from "../../api/recommendApi";
import PlayQueueUtils from "../utils/play/PlayQueueUtils";
import { PlayQueue } from "../model/PlayQueue";
import { playQueue } from "../functions/play/playControl";
import { PLAYMODE } from "../model/Enum";

@Component
export struct Explore {
  @StorageProp(StorageConstants.BOTTOM_RECT_HEIGHT) bottomRectHeight: number = 0
  @StorageProp(StorageConstants.TOP_RECT_HEIGHT) topRectHeight: number = 0
  @StorageProp(StorageConstants.IS_LOGGED) @Watch('getContent') isLogged: boolean = false
  @StorageProp(StorageConstants.VALID_API_URL) validApiUrl: boolean = true
  @StorageLink(StorageConstants.TOPLISTS) topList: Array<TopListItem> = []
  @StorageLink(StorageConstants.PERSONALIZED_LIST) personalizedList: Array<PersonalListItem> = []
  @StorageProp(StorageConstants.BREAKPOINT_WIDTH) breakpoint: string = 'sm'
  @State localSongs: LocalSong[] = []
  @State isLoadingPersonalized: boolean = false
  @State isRefreshing: boolean = false
  @State lastRefreshTime: number = 0
  @State recommendResources: RecommendResourceItem[] = []
  @State newSongs: NewSongItem[] = []
  @State isLoadingNewSong: boolean = true
  @Prop currentHour: number = 0
  @Consume('pageInfos') pageInfos: NavPathStack
  private refreshCooldown: number = 5000

  aboutToAppear() {
    this.getContent()
    this.refreshLocalSongs()
  }

  private async refreshLocalSongs() {
    this.localSongs = (await RelationalStoreUtils.getSongs(10))
  }

  async getContent() {
    this.getTopLists()
    this.getRecommendResources()
    this.getPersonalizedList()
    this.getNewSongs()
  }

  private async getTopLists() {
    if(this.topList.length == 0 && this.validApiUrl) {
      this.topList = await getTopList()
    }
  }

  private async getPersonalizedList() {
    if(this.isLogged && this.personalizedList.length == 0 && this.validApiUrl) {
      this.isLoadingPersonalized = true
      this.personalizedList = await getPersonalizedList()
      this.isLoadingPersonalized = false
    }
  }

  private async getRecommendResources() {
    if (this.validApiUrl && this.recommendResources.length === 0) {
      try {
        this.recommendResources = await getRecommendResource()
      } catch (e) {
        // ignore
      }
    }
  }

  private async getNewSongs() {
    if (this.validApiUrl && this.newSongs.length === 0) {
      this.isLoadingNewSong = true
      try {
        this.newSongs = await getPersonalizedNewsong()
      } catch (e) {
        // ignore
      }
      this.isLoadingNewSong = false
    }
  }

  private playNewSong(songIndex: number) {
    if (this.newSongs.length === 0) return
    const queue: PlayQueue[] = []
    for (let i = 0; i < this.newSongs.length; i++) {
      const item = this.newSongs[i]
      queue.push({
        playmode: PLAYMODE.PLAYLIST,
        song: item.song,
        fileName: '',
        picUrl: item.picUrl
      })
    }
    PlayQueueUtils.cleanQueue()
    PlayQueueUtils.queueAdd_array(queue)
    playQueue(songIndex)
  }

  private refreshContent = async () => {
    this.isRefreshing = true
    const currentTime = new Date().getTime()
    if (currentTime - this.lastRefreshTime < this.refreshCooldown) {
      ToastUtil.showToast('操作过于频繁，请5秒后再试')
      this.isRefreshing = false
      return
    }
    if (this.validApiUrl) {
      try {
        await this.refreshLocalSongs()
        await getTopList().then(data => { this.topList = data }).catch(() => {})
        await getRecommendResource().then(data => { this.recommendResources = data }).catch(() => {})
        await getPersonalizedNewsong().then(data => { this.newSongs = data }).catch(() => {})
        if (this.isLogged) {
          await getPersonalizedList().then(data => { this.personalizedList = data }).catch(() => {})
        }
        this.lastRefreshTime = currentTime
        ToastUtil.showToast('刷新成功')
      } catch (e) {
        ToastUtil.showToast('刷新失败')
      }
    }
    this.isRefreshing = false
  }

  build() {
    Refresh({ refreshing: this.isRefreshing }) {
      Scroll() {
        Column({ space: 20 }) {
          // 快捷入口
          IndexRecommend({ isLogged: this.isLogged })

          // 推荐资源（非登录也可见）
          if(this.validApiUrl && this.recommendResources.length > 0) {
            Column({ space: 12 }) {
              this.SectionTitle('热门推荐', () => {})
              List({ space: 12 }) {
                ForEach(this.recommendResources.slice(0, 6), (item: RecommendResourceItem) => {
                  ListItem() {
                    Column({ space: 6 }) {
                      Image(item.picUrl + '?param=200y200')
                        .width('100%')
                        .aspectRatio(1)
                        .borderRadius(8)
                      Text(item.name)
                        .fontSize(12)
                        .fontColor($r('app.color.reverse'))
                        .maxLines(2)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .width('100%')
                    }
                    .width(110)
                    .onClick(() => {
                      const creator: Creator = { userId: 0, nickname: '推荐', avatarUrl: '' }
                      const playlist: PlayList = {
                        id: item.id,
                        name: item.name,
                        playCount: item.playCount,
                        coverImgUrl: item.picUrl,
                        trackCount: 0,
                        userId: 0,
                        subscribedCount: 0,
                        subscribed: false,
                        creator: creator,
                        description: ''
                      }
                      const param: PlayListPageParam = {
                        playList: playlist,
                        isShowHeart: false,
                        useTimestamp: false
                      }
                      this.pageInfos.pushPathByName('PlayListPage', param,
                        this.breakpoint === 'lg' && this.pageInfos.size() === 0 ? false : true)
                    })
                  }
                })
              }
              .listDirection(Axis.Horizontal)
              .scrollBar(BarState.Off)
              .width('100%')
            }
            .padding({ left: 16, right: 16 })
          }

          // 推荐歌单（需登录）
          if(this.validApiUrl && (this.isLogged || this.isLoadingPersonalized)) {
            Column({ space: 12 }) {
              this.SectionTitle('推荐歌单', () => {})
              if(this.isLoadingPersonalized || this.isRefreshing) {
                this.SkeletonRow()
              } else {
                this.HorizontalCardList(this.personalizedList)
              }
            }
            .padding({ left: 16, right: 16 })
          }

          // 新歌推荐
          if(this.validApiUrl && this.newSongs.length > 0) {
            Column({ space: 12 }) {
              this.SectionTitle('新歌推荐', () => {})
              Scroll() {
                Row({ space: 12 }) {
                  ForEach(this.newSongs.slice(0, 12), (item: NewSongItem, index: number) => {
                    NewSongCard({ song: item.song, picUrl: item.picUrl })
                      .onClick(() => { this.playNewSong(index) })
                  })
                }
              }
              .scrollable(ScrollDirection.Horizontal)
              .scrollBar(BarState.Off)
              .width('100%')
            }
            .padding({ left: 16, right: 16 })
          }

          // 排行榜
          if(this.validApiUrl) {
            Column({ space: 12 }) {
              this.SectionTitle('排行榜', () => {
                this.pageInfos.pushPathByName('TopListPage', null,
                  this.breakpoint === 'lg' && this.pageInfos.size() === 0 ? false : true)
              })
              List({ space: 12 }) {
                ForEach(this.topList.slice(0, 8), (item: TopListItem) => {
                  ListItem() {
                    TopListItemCard({ topListItem: item, breakpoint: this.breakpoint })
                  }
                })
              }
              .listDirection(Axis.Horizontal)
              .scrollBar(BarState.Off)
              .width('100%')
            }
            .padding({ left: 16, right: 16 })
          }

          // 本地曲库
          Column({ space: 12 }) {
            this.SectionTitle('本地曲库', () => {
              this.pageInfos.pushPathByName('LocalSongPage', null)
            })
            if(this.localSongs.length === 0) {
              this.LocalEmpty()
            } else {
              List({ space: 12 }) {
                ForEach(this.localSongs, (item: LocalSong) => {
                  ListItem() {
                    FileCard({ localSong: item }).width(180)
                  }
                })
              }
              .listDirection(Axis.Horizontal)
              .scrollBar(BarState.Off)
              .width('100%')
            }
          }
          .padding({ left: 16, right: 16 })

          // 底部留白
          Blank().height(px2vp(this.bottomRectHeight) + 80)
        }
        .width('100%')
      }
      .height('100%')
      .width('100%')
      .scrollBar(BarState.Off)
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    }
    .onRefreshing(this.refreshContent)
    .height('100%')
    .width('100%')
  }

  @Builder SectionTitle(title: string, action: () => void) {
    Row({ space: 6 }) {
      Text(title)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.reverse'))
      Blank()
      Image($r('app.media.ic_public_arrow_right'))
        .width(18)
        .aspectRatio(1)
        .fillColor(Color.Gray)
    }
    .width('100%')
    .onClick(action)
  }

  @Builder HorizontalCardList(items: PersonalListItem[]) {
    if(items.length > 0) {
      List({ space: 12 }) {
        ForEach(items.slice(0, 8), (item: PersonalListItem) => {
          ListItem() {
            PersonalizedCard({ item: item })
          }
        }, (item: PersonalListItem) => item.id.toString())
      }
      .listDirection(Axis.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
    } else {
      Text('登录后查看推荐内容')
        .fontSize(14)
        .fontColor(Color.Gray)
        .padding({ left: 16 })
    }
  }

  @Builder SkeletonRow() {
    Row({ space: 12 }) {
      ForEach(Constants.ARRAY_LENGTH_10, (item: number) => {
        PersonalizedSkeletion()
      })
    }
    .width('100%')
  }

  @Builder LocalEmpty() {
    Column({ space: 16 }) {
      Text('上传本机歌曲')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.reverse'))
      Text('支持 .mp3 .flac 格式\n文件名格式：歌手 - 歌名')
        .fontSize(12)
        .fontColor(Color.Gray)
        .textAlign(TextAlign.Center)
      Button('选择文件上传')
        .fontSize(14)
        .fontColor(Color.White)
        .backgroundColor(Color.Red)
        .borderRadius(10)
        .height(40)
        .padding({ left: 20, right: 20 })
        .onClick(this.handleUpload)
    }
    .width('100%')
    .padding(24)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor($r('app.color.main'))
    .borderRadius(12)
  }

  private getGreeting(hour: number): string {
    if (hour >= 5 && hour < 7) return '清晨好'
    if (hour >= 7 && hour < 9) return '早上好'
    if (hour >= 9 && hour < 11) return '上午好'
    if (hour >= 11 && hour < 13) return '中午好'
    if (hour >= 13 && hour < 18) return '下午好'
    if (hour >= 18 && hour < 24) return '晚上好'
    if (hour >= 0 && hour < 5) return '夜已深, 注意休息'
    return '探索您喜爱的内容'
  }

  private handleUpload = async () => {
    DialogUtil.showPrimaryDialog({
      title: '上传文件',
      message: '支持上传本机音频文件至本地曲库\n' +
        '支持格式为.mp3 .flac\n\n' +
        '* 文件名格式：歌手 - 歌名.flac* \n\n' +
        '文件名格式不正确会导致无法识别\n',
      primaryButton: "取消",
      secondaryButton: {
        value: '上传',
        action: () => {
          PickerUtil.selectDocument({
            maxSelectNumber: 99,
            fileSuffixFilters: ['音频 | .mp3,.flac,.MP3,.FLAC']
          }).then((uris) => {
            FileUtils.saveFilesToDirectory(uris).then(async (result) => {
              if(result) {
                ToastUtil.showToast(`上传 ${result} 个文件`)
                this.refreshLocalSongs()
              }
            })
          })
        }
      }
    })
  }
}
