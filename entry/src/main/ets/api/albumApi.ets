import {
  Album,
  AlbumInfoResult,
  AlbumSearchResult } from "../common/entities/Album";
import commonRequest from "../common/utils/request/RequestUtil";

/**
 * 获取专辑信息和歌曲
 * @param id
 * @returns
 */
export const getAlbumInfo = async (id: number): Promise<AlbumInfoResult> =>
  commonRequest({
    url: '/album',
    params: { id }
})

/**
 * 搜索专辑
 * @param keyword
 * @returns Album[]
 */
export const searchAlbums = async (keywords: string): Promise<Album[]> => {
  const result = await commonRequest<AlbumSearchResult>({
    url: '/search',
    params: { keywords, type: 10 }
  })
  return result.result.albums ?? []
}