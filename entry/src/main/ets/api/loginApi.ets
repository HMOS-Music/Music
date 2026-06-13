import { AxiosError, AxiosResponse } from '@ohos/axios'
import { LogUtil } from "@pura/harmony-utils"
import { User, User_INITIAL } from "../common/entities/User"
import PreferencesUtils from "../common/utils/data/PreferencesUtils"
import { StorageConstants } from "../common/constants/StorageConstants"
import commonRequest from "../common/utils/request/RequestUtil"
import { extractCookie } from "../common/functions/common/convert"

interface LoginResponse {
  code: number
  cookie: string
  token: string
  account: object
  profile: object
  message?: string
}

interface CaptchaSentResponse {
  code: number
  data?: boolean
  message?: string
}

interface ApiErrorBody {
  code: number
  message: string
}

function getErrorMsg(e: Error): string {
  let msg: string = '请求错误'
  let axiosErr: AxiosError<ApiErrorBody> = e as AxiosError<ApiErrorBody>
  if (axiosErr.response) {
    let res: AxiosResponse<ApiErrorBody> = axiosErr.response
    if (res.data.code) {
      msg = res.data.message ?? JSON.stringify(res.data)
    } else {
      msg = JSON.stringify(res.data)
    }
  } else if (axiosErr.message) {
    msg = axiosErr.message
  }
  return msg
}

/**
 * 发送验证码
 */
export const sendCaptcha = async (phone: string, ctcode?: string): Promise<string> => {
  try {
    const code: string = ctcode ?? '86'
    const url = `/captcha/sent?phone=${phone}&ctcode=${code}&timestamp=${new Date().getTime()}`
    const response = await commonRequest<CaptchaSentResponse>({
      url: url
    })
    if (response.code === 200) {
      return ''
    }
    return response.message ?? ('服务器返回: code=' + response.code)
  } catch (e) {
    return '网络请求失败: ' + getErrorMsg(e)
  }
}

/**
 * 手机验证码登录
 */
export const cellphoneLogin = async (phone: string, captcha: string): Promise<string> => {
  try {
    const url = `/login/cellphone?phone=${encodeURIComponent(phone)}&captcha=${encodeURIComponent(captcha)}`
    const response = await commonRequest<LoginResponse>({
      url: url
    })
    if (response.code === 200 && response.cookie) {
      const cookie = extractCookie(response.cookie) + '; os=pc'
      AppStorage.setOrCreate(StorageConstants.COOKIE, cookie)
      await getLoginStatus(cookie)
      return ''
    }
    let msg = response.message ?? ('code=' + response.code)
    if (response.code === 400) {
      msg = msg + '\n建议使用二维码登录'
    }
    return msg
  } catch (e) {
    return '登录失败: ' + getErrorMsg(e)
  }
}

/**
 * 获取登录状态
 * @param cookie
 */
export const getLoginStatus = async (cookie: string): Promise<boolean> => {
  try {
    const response = await commonRequest<User>({
      url: '/login/status',
      params: { timestamp: new Date().getTime() }
    })
    if (response.data.account.id && response.data.profile.nickname) {
      PreferencesUtils.putPreferenceValue(StorageConstants.USER_PREF, StorageConstants.USER, response)
      PreferencesUtils.putPreferenceValue(StorageConstants.USER_PREF, StorageConstants.COOKIE, cookie)
      AppStorage.setOrCreate(StorageConstants.VIP_TYPE, response.data.account.vipType)
      AppStorage.setOrCreate(StorageConstants.VALID_COOKIE, true)
      AppStorage.setOrCreate(StorageConstants.USER, response)
      AppStorage.setOrCreate(StorageConstants.IS_LOGGED, true)
      return true
    } else {
      Promise.all([
        PreferencesUtils.putPreferenceValue(StorageConstants.USER_PREF, StorageConstants.USER, User_INITIAL),
        PreferencesUtils.putPreferenceValue(StorageConstants.USER_PREF, StorageConstants.COOKIE, ''),
        PreferencesUtils.putPreferenceValue(StorageConstants.USER_PREF, StorageConstants.USER_PLAYLISTS, []),
        PreferencesUtils.putPreferenceValue(StorageConstants.USER_PREF, StorageConstants.USER_SUB_ALBUM, []),
        // DJ radio list removed
      ])
      AppStorage.setOrCreate(StorageConstants.VALID_COOKIE, false)
      AppStorage.setOrCreate(StorageConstants.COOKIE, '')
      AppStorage.setOrCreate(StorageConstants.IS_LOGGED, false)
      AppStorage.setOrCreate(StorageConstants.USER_PLAYLISTS, [])
      return false
    }
  } catch (error) {
    LogUtil.error('获取登录状态失败: ', error.message)
    return false
  }
}

interface LogOutResponse {
  code: number
}

/**
 * 退出登录
 */
export const logOut = async (): Promise<boolean> => {
  const response = await commonRequest<LogOutResponse>({
    url: '/logout',
    params: { timestamp: new Date().getTime() }
  })
  if(response.code === 200) {
    Promise.all([
      PreferencesUtils.putPreferenceValue(StorageConstants.USER_PREF, StorageConstants.USER, User_INITIAL),
      PreferencesUtils.putPreferenceValue(StorageConstants.USER_PREF, StorageConstants.COOKIE, ''),
      PreferencesUtils.putPreferenceValue(StorageConstants.USER_PREF, StorageConstants.USER_PLAYLISTS, []),
      PreferencesUtils.putPreferenceValue(StorageConstants.USER_PREF, StorageConstants.USER_SUB_ALBUM, [])
    ])
    AppStorage.setOrCreate(StorageConstants.VALID_COOKIE, false)
    AppStorage.setOrCreate(StorageConstants.COOKIE, '')
    AppStorage.setOrCreate(StorageConstants.IS_LOGGED, false)
    AppStorage.setOrCreate(StorageConstants.USER_PLAYLISTS, [])
    return true
  }
  return false
}