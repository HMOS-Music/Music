import { Song } from "../common/entities/Song"
import commonRequest from "../common/utils/request/RequestUtil"

/**
 * 推荐资源
 */
export interface RecommendResourceItem {
  id: number
  name: string
  picUrl: string
  playCount: number
  copywriter: string
}

interface RecommendResourceResponse {
  recommend: RecommendResourceItem[]
}

/**
 * 获取首页推荐资源
 */
export const getRecommendResource = async (): Promise<RecommendResourceItem[]> => {
  const response = await commonRequest<RecommendResourceResponse>({
    url: '/recommend/resource',
    params: { timestamp: new Date().getTime() }
  })
  return response.recommend || []
}

/**
 * 新歌推荐项
 */
export interface NewSongItem {
  id: number
  name: string
  picUrl: string
  song: Song
}

interface NewSongResponse {
  result: NewSongItem[]
}

/**
 * 获取新歌推荐
 */
export const getPersonalizedNewsong = async (): Promise<NewSongItem[]> => {
  const response = await commonRequest<NewSongResponse>({
    url: '/personalized/newsong',
    params: { timestamp: new Date().getTime() }
  })
  return response.result || []
}
