# proxy_manager.nim
# مدیریت پراکسی‌ها و چرخش User-Agent / IP
import json

var proxies: seq[string] = @[]

proc loadProxies(path: string) =
  # TODO: بارگذاری از فایل یا config
  echo "loadProxies: ", path
