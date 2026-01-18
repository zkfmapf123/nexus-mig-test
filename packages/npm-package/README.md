# @test-nexus/hello-utils

Nexus 테스트용 Node.js 패키지입니다.

## 로컬 테스트

```bash
npm test
```

## Nexus에 업로드

### 1. .npmrc 설정 (이 폴더에 생성)

```bash
# .npmrc 파일 생성
cat > .npmrc << EOF
registry=http://<NEXUS_URL>/repository/npm-hosted/
//NEXUS_URL/repository/npm-hosted/:_auth=<BASE64_AUTH>
EOF
```

> `BASE64_AUTH`는 `echo -n "username:password" | base64`로 생성

### 2. 패키지 배포

```bash
npm publish
```

## 제공 함수

- `sayHello(name)` - 인사 메시지 반환
- `add(a, b)` - 두 수의 합 반환
- `getTimestamp()` - 현재 시간 반환
