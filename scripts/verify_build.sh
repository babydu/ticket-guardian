#!/bin/bash

set -e

echo "======================================"
echo "票夹管家 - 构建验证脚本"
echo "======================================"
echo ""

export PATH="/opt/flutter/bin:$PATH"

echo "[1/6] 检查 Flutter 版本..."
flutter --version

echo ""
echo "[2/6] 获取依赖..."
flutter pub get

echo ""
echo "[3/6] 分析代码..."
flutter analyze

echo ""
echo "[4/6] 构建 debug APK..."
flutter build apk --debug

echo ""
echo "[5/6] 检查构建产物..."
if [ -f "build/app/outputs/flutter-apk/app-debug.apk" ]; then
    echo "APK 构建成功: build/app/outputs/flutter-apk/app-debug.apk"
    ls -lh build/app/outputs/flutter-apk/app-debug.apk
else
    echo "错误: APK 文件未找到"
    exit 1
fi

echo ""
echo "[6/6] 清理构建..."
flutter clean

echo ""
echo "======================================"
echo "验证完成!"
echo "======================================"
