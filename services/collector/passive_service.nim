import asyncdispatch, httpbeast, json, strutils, logging, times, sequtils
import logger

var logger = newLogger("file.log", LogLevel.Debug)

# لاگر اختصاصی این بخش

const
  userAgent = "NimHunter-PassiveModule/1.0"
  maxRetries = 3
  retryDelayMs = 2500

# تابع async عمومی برای ارسال درخواست GET با مدیریت خطا و Retry
proc asyncHttpGet*(url: string, headers: TableRef[string, string] = initTable[
    string, string]()): Future[string] {.async.} =
  var retryCount = 0
  var lastError: string = ""
  # همیشه User-Agent را در هدرها قرار می‌دهیم
  if not headers.hasKey("User-Agent"):
    headers["User-Agent"] = userAgent

  while retryCount < maxRetries:
    try:
      var client = newAsyncHttpClient()
      let response = await client.get(url, headers = headers)
      if response.status == 200:
        logger.info("GET success: " & url)
        return response.body.toString()
      else:
        logger.warn("GET request status " & $response.status & " for " & url)
        retryCount.inc()
        await sleepAsync(retryDelayMs)
    except OSError as e:
      logger.error("Network error in GET for " & url & ": " & $e)
      lastError = $e
      retryCount.inc()
      await sleepAsync(retryDelayMs)
  logger.error("Exceeded retries for GET: " & url & " last error: " & lastError)
  return ""

# تابع اصلی برای جمع‌آوری Passive Data از منابع مختلف (مثال: یک API فرضی)
proc collectPassiveData*(sourceUrl: string): Future[seq[JsonNode]] {.async.} =
  let rawJson = await asyncHttpGet(sourceUrl)
  if rawJson.len == 0:
    return @[]

  try:
    let parsed = parseJson(rawJson)
    # فرضیه: داده‌ها در یک آرایه به نام "results" هستند
    if parsed.hasKey("results"):
      return parsed["results"].toSeq()
    else:
      logger.warn("No results key found in passive data response")
      return @[]
  except JsonParsingError as e:
    logger.error("JSON parse error in passive_service: " & $e)
    return @[]

# یک تابع نمونه برای اجرای چند منبع به صورت موازی و ادغام نتایج
proc collectMultiplePassiveSources*(urls: seq[string]): Future[seq[
    JsonNode]] {.async.} =
  var combinedResults: seq[JsonNode] = @[]
  for url in urls:
    let data = await collectPassiveData(url)
    combinedResults.add(data)
  return combinedResults.flatten()

# این توابع توسط main.nim در بخش collector فراخوانی می‌شوند
