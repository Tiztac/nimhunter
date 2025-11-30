# async_utils.nim
# توابع کمکی برای کار با async (تبدیل‌ها، timeoutها و ...)
import asyncdispatch, times

proc sleepMillis(ms: int) {.async.} =
  await sleep(ms) # ms بر حسب میلی‌ثانیه است اگر نیاز بود تبدیل کن
