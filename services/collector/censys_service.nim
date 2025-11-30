import asyncdispatch, httpbeast, json, strutils, logging, times
import logger

var logger = newLogger("file.log", LogLevel.Debug)

# لاگر اختصاصی این بخش

const
  censysAPIBase = "https://search.censys.io/api/v2"
  apiID = "Your_Censys_API_ID"
  apiSecret = "Your_Censys_API_Secret"
  maxRetries = 3
  retryDelayMs = 3000

type
  # ساختار داده برای نتیجه جستجو (نمونه ساده)
  CensysSearchResult = object
    total: int
    query: string
    results: JsonNode

# ایجاد header Authorization با تکنیک Basic Auth برای Censys
proc getAuthHeader(): string =
  let credentials = apiID & ":" & apiSecret
  let encoded = credentials.toBase64()
  return "Basic " & encoded

# ارسال درخواست جستجو به Censys با مدیریت خطا و چند تلاش
proc censysSearch*(query: string): Future[CensysSearchResult] {.async.} =
  var retryCount = 0
  let url = &"$censysAPIBase/hosts/search?q={query}"
  let authHeader = getAuthHeader()

  while retryCount < maxRetries:
    try:
      var client = newAsyncHttpClient()
      let resp = await client.get(url, headers = {"Authorization": authHeader})
      if resp.status == 200:
        logger.info("Censys search API success: " & query)
        let bodyStr = resp.body.toString()
        let data = parseJson(bodyStr)
        return CensysSearchResult(
          total: data["metadata"]["total"].getInt(),
          query: query,
          results: data["results"]
        )
      elif resp.status == 429:
        logger.warn("Rate limited by Censys API, retrying...")
        await sleepAsync(retryDelayMs)
        retryCount.inc()
      else:
        logger.warn("Unexpected Censys response status: " & $resp.status)
        return CensysSearchResult(total: 0, query: query, results: nil)
    except OSError as e:
      logger.error("Network error on Censys request: " & $e)
      retryCount.inc()
      await sleepAsync(retryDelayMs)

  logger.error("Failed to query Censys API after retries: " & query)
  return CensysSearchResult(total: 0, query: query, results: nil)

# در صورت نیاز می‌توان توابع کمکی برای مدیریت داده ها، فیلترها و pagination اضافه کرد
