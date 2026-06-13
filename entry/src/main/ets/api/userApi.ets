import { User } from "../common/entities/User";
import commonRequest from "../common/utils/request/RequestUtil";

interface UserDetail {
  userId: number
  nickname: string
  avatarUrl: string
  backgroundUrl: string
  gender: number
  signature: string
  birthday: number
  province: number
  city: number
  detailDescription: string
  avatarDetail: object
  vipType: number
}

interface UserAccount {
  id: number
  userName: string
  vipType: number
  createTime: number
}

interface SubCount {
  programCount: number
  mvCount: number
  artistCount: number
  newProgramCount: number
  createdPlaylistCount: number
  subPlaylistCount: number
}

interface SubCountResult {
  code: number
  count: number
  programCount: number
  mvCount: number
  artistCount: number
  newProgramCount: number
  createdPlaylistCount: number
  subPlaylistCount: number
}

interface UserLevel {
  info: string
  progress: number
  userId: number
}

interface UserLevelResult {
  code: number
  data: UserLevel
  full: boolean
}

interface PlayRecordSong {
  id: number
  name: string
  ar: object[]
  al: object
  dt: number
}

interface PlayRecordItem {
  playCount: number
  score: number
  song: PlayRecordSong
}

interface RecordData {
  weekData: PlayRecordItem[]
  allData: PlayRecordItem[]
}

interface PlayRecordResult {
  code: number
  weekData: PlayRecordItem[]
  allData: PlayRecordItem[]
}

interface UserDetailResult {
  profile: UserDetail
}

interface UpdateCodeResult {
  code: number
}

/**
 * 获取用户详情
 */
export const getUserDetail = async (uid: number): Promise<UserDetail> => {
  const response = await commonRequest<UserDetailResult>({
    url: '/user/detail',
    params: { uid, timestamp: new Date().getTime() }
  })
  return response.profile
}

/**
 * 获取账号信息
 */
export const getUserAccount = async (): Promise<UserAccount> => {
  const response = await commonRequest<UserAccount>({
    url: '/user/account',
    params: { timestamp: new Date().getTime() }
  })
  return response
}

/**
 * 获取用户订阅数量
 */
export const getUserSubCount = async (): Promise<SubCountResult> => {
  const response = await commonRequest<SubCountResult>({
    url: '/user/subcount',
    params: { timestamp: new Date().getTime() }
  })
  return response
}

/**
 * 获取用户等级信息
 */
export const getUserLevel = async (): Promise<UserLevelResult> => {
  const response = await commonRequest<UserLevelResult>({
    url: '/user/level',
    params: { timestamp: new Date().getTime() }
  })
  return response
}

/**
 * 获取用户播放记录
 * @param uid 用户ID
 * @param type 0-所有时间, 1-最近一周
 */
export const getUserRecord = async (uid: number, type: number = 0): Promise<PlayRecordResult> => {
  const response = await commonRequest<PlayRecordResult>({
    url: '/user/record',
    params: { uid, type, timestamp: new Date().getTime() }
  })
  return response
}

/**
 * 更新用户信息
 */
interface UpdateProfileParams {
  nickname?: string
  signature?: string
  gender?: number
  birthday?: number
  province?: number
  city?: number
  timestamp: number
}

export const updateUserProfile = async (
  nickname?: string,
  signature?: string,
  gender?: number,
  birthday?: number,
  province?: number,
  city?: number
): Promise<boolean> => {
  const params: UpdateProfileParams = { timestamp: new Date().getTime() }
  if (nickname) params.nickname = nickname
  if (signature) params.signature = signature
  if (gender !== undefined) params.gender = gender
  if (birthday) params.birthday = birthday
  if (province) params.province = province
  if (city) params.city = city

  const response = await commonRequest<UpdateCodeResult>({
    url: '/user/update',
    params: params
  })
  return response.code === 200
}
