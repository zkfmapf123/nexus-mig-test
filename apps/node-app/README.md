# Node.js App

Nexus에서 `@test-nexus/hello-utils` 패키지를 다운받아 테스트하는 앱입니다.

## 사전 준비

1. `packages/npm-package`가 Nexus에 업로드되어 있어야 합니다.
2. Nexus에 npm-group (또는 npm-hosted) repository가 설정되어 있어야 합니다.

## 설정

### 1. .npmrc 설정

```bash
cp .npmrc.example .npmrc
```

그리고 `.npmrc`에서 다음을 수정:
- `NEXUS_URL` → 실제 Nexus URL (예: `nexus.example.com:8081`)
- `BASE64_AUTH` → base64 인코딩된 인증 정보

```bash
# BASE64_AUTH 생성
echo -n "username:password" | base64
```

## 실행

```bash
# 의존성 설치 (Nexus에서 다운로드)
npm install

# 앱 실행
npm start
```

## 예상 결과

```
========================================
  Node.js App - Nexus 다운로드 테스트
========================================

📦 @test-nexus/hello-utils 패키지 테스트:

  sayHello("World"): Hello, World! from Nexus 🚀
  add(10, 20): 30
  getTimestamp(): 2024-01-01T00:00:00.000Z

✅ Nexus에서 패키지 다운로드 및 실행 성공!
```
