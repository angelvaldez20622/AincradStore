export interface response<T = any> {
  status: boolean
  data: T
  message: string
  status_code: number
}
