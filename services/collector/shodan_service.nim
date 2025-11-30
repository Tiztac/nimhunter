import asyncdispatch, httpbeast, json, strutils, times, logging
import logger

var logger = newLogger("file.log", LogLevel.Debug)

# لاگر اختصاصی این بخش

const
  shodanAPIBase = "https://api.shodan.io/shodan/host/search"
  apiKey = "Your_Shodan_API_Key"
  maxRetries = 3
  retryDelayMs = 3000

# ساختار داده برای پاسخ Shodan
type
  ShodanMatch = object
    ip_str*: string
    port*: int
    org*: string
    data*: string
    timestamp*: string

# پارس کردن نتیجه JSON پاسخ Shodan
proc parseShodanResponse(jsonResponse: string): seq[ShodanMatch] =
  try:
    let data = parseJson(jsonResponse)
    var results: seq[ShodanMatch] = @[]

    if data.hasKey("matches"):
      for item in data["matches"]:
        let rec = ShodanMatch(
          ip_str: item.getOrDefault("ip_str", ""),
          port: item.getOrDefault("port", 0),
          org: item.getOrDefault("org", ""),
          data: item.getOrDefault("data", ""),
          timestamp: item.getOrDefault("timestamp", "")
        )
        results.add(rec)
    return results
  except JsonParsingError as e:
    logger.error("JSON parse error in Shodan response: " & $e)
    return @[]

# تابع async برای ارسال درخواست به Shodan با Retry و مدیریت خطا
proc queryShodan*(query: string): Future[seq[ShodanMatch]] {.async.} =
  var retryCount = 0
  var url = &"{shodanAPIBase}?key={apiKey}&query={query}"

  while retryCount < maxRetries:
    try:
      var client = newAsyncHttpClient()
      let resp = await client.get(url)
      if resp.status == 200:
        let bodyStr = resp.body.toString()
        logger.info("Shodan query successful: " & query)
        return parseShodanResponse(bodyStr)
      elif resp.status == 429:
        logger.warn("Shodan rate limited, retrying after delay...")
        await sleepAsync(retryDelayMs)
        retryCount.inc()
      else:
        logger.warn("Shodan response status not OK: " & $resp.status)
        return @[]
    except OSError as e:
      logger.error("Network error querying Shodan: " & $e)
      retryCount.inc()
      await sleepAsync(retryDelayMs)

  logger.error("Failed to query Shodan after retries: " & query)
  return @[]

# این تابع توسط main.nim در بخش collector برای جستجوی Shodan فراخوانی می‌شود
