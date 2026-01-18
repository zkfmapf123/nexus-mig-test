#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
RESULT_FILE="$ROOT_DIR/.test-results"

# 결과 파일 초기화
rm -f "$RESULT_FILE"
touch "$RESULT_FILE"

echo "========================================"
echo "  전체 Nexus 테스트 실행"
echo "========================================"
echo ""

echo "🟢 [1/3] NPM 테스트 시작..."
echo "----------------------------------------"
bash "$SCRIPT_DIR/test-npm.sh"
echo ""

echo "🟡 [2/3] Python 테스트 시작..."
echo "----------------------------------------"
bash "$SCRIPT_DIR/test-python.sh"
echo ""

echo "🔴 [3/3] Java 테스트 시작..."
echo "----------------------------------------"
bash "$SCRIPT_DIR/test-java.sh"
echo ""

# 결과 로드
source "$RESULT_FILE" 2>/dev/null

# 기본값 설정
NPM_UPLOAD=${NPM_UPLOAD:-"❌"}
NPM_DOWNLOAD=${NPM_DOWNLOAD:-"❌"}
PYPI_UPLOAD=${PYPI_UPLOAD:-"❌"}
PYPI_DOWNLOAD=${PYPI_DOWNLOAD:-"❌"}
MAVEN_UPLOAD=${MAVEN_UPLOAD:-"❌"}
MAVEN_DOWNLOAD=${MAVEN_DOWNLOAD:-"❌"}

# 결과 테이블 출력
echo "========================================"
echo "  📊 테스트 결과 요약"
echo "========================================"
echo ""
echo "┌──────────┬──────────┬──────────┐"
echo "│  Type    │  Upload  │ Download │"
echo "├──────────┼──────────┼──────────┤"
printf "│  npm     │    %s    │    %s    │\n" "$NPM_UPLOAD" "$NPM_DOWNLOAD"
echo "├──────────┼──────────┼──────────┤"
printf "│  pypi    │    %s    │    %s    │\n" "$PYPI_UPLOAD" "$PYPI_DOWNLOAD"
echo "├──────────┼──────────┼──────────┤"
printf "│  maven   │    %s    │    %s    │\n" "$MAVEN_UPLOAD" "$MAVEN_DOWNLOAD"
echo "└──────────┴──────────┴──────────┘"
echo ""

# 전체 결과 판정
ALL_PASS=true
for result in "$NPM_UPLOAD" "$NPM_DOWNLOAD" "$PYPI_UPLOAD" "$PYPI_DOWNLOAD" "$MAVEN_UPLOAD" "$MAVEN_DOWNLOAD"; do
    if [ "$result" = "❌" ]; then
        ALL_PASS=false
        break
    fi
done

if [ "$ALL_PASS" = true ]; then
    echo "🎉 모든 테스트 통과!"
else
    echo "⚠️  일부 테스트 실패 - 위 로그를 확인하세요"
fi
echo "========================================"

# 결과 파일 삭제
rm -f "$RESULT_FILE"
