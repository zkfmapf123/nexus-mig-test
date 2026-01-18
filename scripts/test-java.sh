#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
RESULT_FILE="$ROOT_DIR/.test-results"

# 결과 초기화
MAVEN_UPLOAD="❌"
MAVEN_DOWNLOAD="❌"

echo "========================================"
echo "  Java (Maven) Nexus 테스트 스크립트"
echo "========================================"

# .env 로드
if [ ! -f "$ROOT_DIR/.env" ]; then
    echo "❌ .env 파일이 없습니다. env.example을 복사하세요:"
    echo "   cp env.example .env"
    exit 1
fi

source "$ROOT_DIR/.env"
export NEXUS_URL NEXUS_USERNAME NEXUS_PASSWORD

echo ""
echo "📋 설정 정보:"
echo "   NEXUS_URL: $NEXUS_URL"
echo "   NEXUS_USERNAME: $NEXUS_USERNAME"
echo ""

# Maven 확인
if ! command -v mvn &> /dev/null; then
    echo "❌ Maven이 설치되어 있지 않습니다"
    echo "   설치: brew install maven"
    exit 1
fi

echo "☕ Maven: $(mvn -v | head -1)"

# ========================================
# 0. Maven 설정
# ========================================
echo "🔧 ~/.m2/settings.xml 설정 중..."
mkdir -p ~/.m2

cat > ~/.m2/settings.xml << EOF
<settings>
  <servers>
    <server>
      <id>nexus</id>
      <username>${NEXUS_USERNAME}</username>
      <password>${NEXUS_PASSWORD}</password>
    </server>
  </servers>
  <mirrors>
    <mirror>
      <id>maven-default-http-blocker</id>
      <mirrorOf>dummy</mirrorOf>
      <name>Dummy</name>
      <url>http://0.0.0.0/</url>
      <blocked>false</blocked>
    </mirror>
  </mirrors>
</settings>
EOF

# ========================================
# 1. 패키지 업로드
# ========================================
echo "========================================"
echo "📤 Step 1: 패키지 업로드"
echo "========================================"

cd "$ROOT_DIR/packages/java-package"

echo "🧹 클린..."
mvn clean -q

echo "🧪 로컬 테스트..."
mvn compile exec:java -Dexec.mainClass="com.testnexus.HelloUtils" -q

echo "🚀 mvn deploy..."
if mvn deploy -q 2>&1 | tee /tmp/mvn-deploy.log; then
    echo "✅ 패키지 업로드 완료!"
    MAVEN_UPLOAD="✅"
else
    if grep -qi "already exists\|conflict\|400\|409" /tmp/mvn-deploy.log; then
        echo "⚠️  이미있음 - 다음으로 넘어갑니다"
        MAVEN_UPLOAD="✅"
    else
        echo "❌ 업로드 실패"
        cat /tmp/mvn-deploy.log
    fi
fi
echo ""

# ========================================
# 2. 앱에서 다운로드
# ========================================
echo "========================================"
echo "📥 Step 2: 앱에서 다운로드"
echo "========================================"

cd "$ROOT_DIR/apps/java-app"

echo "🧹 클린..."
mvn clean -q

echo "📦 의존성 다운로드 및 컴파일..."
if mvn compile -q; then
    echo "🚀 앱 실행..."
    if mvn exec:java -q; then
        MAVEN_DOWNLOAD="✅"
    fi
    echo ""
    echo "========================================"
    echo "✅ Java 테스트 완료!"
    echo "========================================"
else
    echo "❌ mvn compile 실패"
fi

# 결과 저장
echo "MAVEN_UPLOAD=$MAVEN_UPLOAD" >> "$RESULT_FILE"
echo "MAVEN_DOWNLOAD=$MAVEN_DOWNLOAD" >> "$RESULT_FILE"
