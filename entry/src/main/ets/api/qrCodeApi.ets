import axios, { AxiosResponse } from '@ohos/axios'
import { ToastUtil } from "@pura/harmony-utils"
import { StorageConstants } from "../common/constants/StorageConstants"
import Constants from "../common/constants/Constants"
import { extractCookie } from "../common/functions/common/convert"
import commonRequest from "../common/utils/request/RequestUtil"
import { getLoginStatus } from "./loginApi"

interface GetQrCodeImg {
  qrimg: string
}

interface GetQrCodeKey {
  unikey: string
}

interface GetQrCodeResponse {
  data: GetQrCodeKey
}

interface GetQrCodeImgResponse {
  data: GetQrCodeImg
}

/**
 * 获取登录二维码
 */
export const getQrCode = async(): Promise<string[]> => {
  const ts = new Date().getTime()
  const keyResponse = await commonRequest<GetQrCodeResponse>({
    url: `/login/qr/key?timestamp=${ts}`
  })

  const unikey: string = keyResponse.data.unikey

  const imgResponse = await commonRequest<GetQrCodeImgResponse>({
    url: `/login/qr/create?key=${unikey}&qrimg=true&timestamp=${new Date().getTime()}`
  })

  return [unikey, imgResponse.data.qrimg]
}

/**
 * 检查二维码登录状态（直接请求，绕过拦截器）
 */
interface CheckQrResponse {
  code: number
  message: string
  cookie: string
}
export const checkQrLogin = async (key: string): Promise<boolean> => {
  try {
    const response = await commonRequest<CheckQrResponse>({
      url: `/login/qr/check?key=${key}&timestamp=${new Date().getTime()}`,
      params: { noCookie: true }
    })
    if(response.code === 803) {
      let cookie = response.cookie
      if(cookie) {
        cookie = extractCookie(cookie)
        cookie = cookie + '; os=pc'
        AppStorage.setOrCreate(StorageConstants.COOKIE, cookie)
        const result = await getLoginStatus(cookie)
        return result
      }
    }
    ToastUtil.showToast(response.message)
    return false
  } catch (e) {
    ToastUtil.showToast('检查扫码状态失败: ' + e.message)
    return false
  }
}