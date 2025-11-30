#!/bin/bash

PROJECT_DIR=~/Tools/nimhunter/services/collector

echo "[*] حذف imports بلااستفاده (مثل os) در logger.nim..."
sed -i '/import os/d' $PROJECT_DIR/logger.nim

echo "[*] حذف تعریف logger دوم در فایل‌های سرویس..."

for f in $PROJECT_DIR/*.nim; do
  echo "اصلاح فایل: $f"
  # حذف خطوط اضافی تعریف var logger غیر اول
  awk '
  BEGIN { count=0 }
  /var\s+logger\s*=/ {
    count++
    if (count>1) next
  }
  { print }
  ' $f > $f.tmp && mv $f.tmp $f
done

echo "[*] اطمینان از اینکه در main.nim یک logger اصلی وجود دارد..."
if ! grep -q "var logger = newLogger" $PROJECT_DIR/main.nim; then
  echo "var logger = newLogger(\"main.log\", LogLevel.Info)" >> $PROJECT_DIR/main.nim
  echo "تعریف logger اصلی اضافه شد به main.nim"
fi

echo "[*] فرمت اتوماتیک کد با nimpretty..."
find $PROJECT_DIR -name "*.nim" -exec nimpretty --indent:2 {} \;

echo "[*] کامپایل و اجرای پروژه..."
nim c -r $PROJECT_DIR/main.nim
