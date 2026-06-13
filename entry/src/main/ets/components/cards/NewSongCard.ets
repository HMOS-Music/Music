import { Song } from "../../common/entities/Song"
import { getArtists } from "../../common/functions/common/convert"
import Constants from "../../common/constants/Constants"

@Component
export struct NewSongCard {
  @Prop song: Song = {
    id: 0,
    name: '',
    artists: [],
    album: { id: 0, name: '', picUrl: '', size: 0, artists: [] },
    duration: 0,
    alias: [],
    fee: 0
  }
  @Prop picUrl: string = ''
  artists: string = ''

  aboutToAppear(): void {
    this.artists = getArtists(this.song.artists)
  }

  build() {
    Column({ space: 8 }) {
      Image(this.picUrl ? this.picUrl + '?param=200y200' : '')
        .width(120)
        .aspectRatio(1)
        .borderRadius(10)

      Column({ space: 3 }) {
        Text(this.song.name)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.reverse'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width(120)

        Text(this.artists)
          .fontSize(11)
          .fontColor(Color.Gray)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width(120)
      }
    }
    .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.95 })
  }
}
