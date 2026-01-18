# Test 

## Test Folder Architecture

```sh
|- apps         ## download 할 간단 app
|- packages     ## nexus 에 올릴 packages (npm, pypi, maven)
```

## Nexus Version Migraion 요구사항 / 조건

- Nexus 버전을 (3.26.1 -> 3.88.0) 으로 마이그레이션
- 관련해서 DB 구조가 달라짐 (H2 로 수정됨)
- 2가지 조건이 충족해야 함
    - blob storage 가 동일해야 하고
    - 내부 database (H2) 에 metadata가 있어야 함

## 가정 1.) Nexus Proxy를 사용해서 구성 (안됨)

- 해당 구성은 결과적으로 근본적인 해결이 되지 않음
- nexus 3.26.1 -> 3.88.0 으로 마이그레이션시 
- 3.88.0 에서 Repository를 Proxy로 구성
- Proxy Repository는 Cache 형태로만 사용 됨 (즉, 실제 데이터는 3.26.1 에서 가져옴)
- 3.26.1 를 삭제하면 데이터 유실이 발생한다
    

## 가정 2.) Nexus API 를 사용해서 Migration

### 1. 일단 테스트 하기전에 ec2에 간단하게 폴더생성

```sh

## ec2 에 구성
sudo mkdir -p /opt/data/nexus /opt/data/nexus-data/data
sudo chmod -R 777 /opt/data/nexus /opt/data/nexus-data/data

## uncloud 를 사용해서 배포
uc run --name nexus-old --machine machine-e00w \
  -v /opt/data/nexus:/sonatype-work \
  -v /opt/data/nexus-data/data:/nexus-data \
  -u "200:200" \
  -p 80:8081@host \
  sonatype/nexus3:3.26.1

# nexus-new를 machine-jdmt에 배포
uc run --name nexus-new --machine machine-jdmt \
  -v /opt/data/nexus:/sonatype-work \
  -v /opt/data/nexus-data/data:/nexus-data \
  -u "200:200" \
  -p 80:8081@host \
  sonatype/nexus3:3.88.0
```

### 2. Nexus 3.26.1 에서 repository 확인하기

- S3 Blob Storage 생성 후 import / download 되는지 확인

![1](./public/1.png)

- npm-hosted, pypi-hosted, maven-hosted 가 생성되는지 확인

![2](./public/2.png)

### 3. 3.26.1 버전 nexus에서 package import / download 테스트

- *-hosted package import 

```sh

## import + download 테스트
./scripts/all-import-download.sh ## .env 파일 필요

```

![3](./public/3.png)
![4](./public/4.png)

### 4. 3.88.0 버전 nexus에 REST API 사용해서 import 하기 (일단 3.88.0 에 Repository 만들기)

- 동일하게 S3 Blob Storage 생성 + Repository 생성

![5](./public/5.png)

### 5. 3.26.1 버전의 Nexus Repo를 3.88.0 버전의 신규 Nexus Repo로 이동 (메타데이터 동기화를 위해서...)

```sh
  ## 당연히 실패되어야 함
 ./scripts/download-test.sh ## .env 에서 신규 nexus url 로 수정
```

![6](./public/6.png)


```sh
./scripts/sync-nexus.sh \
  --repo npm-hosted \
  --old-url http://54.180.250.105 \
  --new-url http://3.39.252.179 \
  --username admin \
  --password 'YOUR_PASSWORD'

./scripts/sync-nexus.sh \
  --repo maven-hosted \
  --old-url http://54.180.250.105 \
  --new-url http://3.39.252.179 \
  --username admin \
  --password 'YOUR_PASSWORD'

./scripts/sync-nexus.sh \
  --repo pypi-hosted \
  --old-url http://54.180.250.105 \
  --new-url http://3.39.252.179 \
  --username admin \
  --password 'YOUR_PASSWORD'

## 결과
========================================
  Nexus Repository Sync
========================================

📦 Repository:  npm-hosted (npm)
📤 Old Nexus:   http://54.180.250.105
📥 New Nexus:   http://3.39.252.179
👤 Username:    admin

[1/3] 패키지 목록 조회 중...
   발견된 컴포넌트: 1개

[2/3] 패키지 다운로드 및 업로드 중...

  📦 @test-nexus/hello-utils@1.0.0
     ✓ hello-utils-1.0.0.tgz

[3/3] 완료

========================================
  📊 동기화 결과
========================================

  총 컴포넌트:  1

✅ Sync 완료!
========================================
========================================
  Nexus Repository Sync
========================================

📦 Repository:  maven-hosted (maven)
📤 Old Nexus:   http://54.180.250.105
📥 New Nexus:   http://3.39.252.179
👤 Username:    admin

[1/3] 패키지 목록 조회 중...
   발견된 컴포넌트: 1개

[2/3] 패키지 다운로드 및 업로드 중...

  📦 com.testnexus:hello-utils:1.0.0
     ✓ hello-utils-1.0.0.jar
     ✓ hello-utils-1.0.0.jar.md5
     ✓ hello-utils-1.0.0.jar.sha1
     ✓ hello-utils-1.0.0.pom
     ✓ hello-utils-1.0.0.pom.md5
     ✓ hello-utils-1.0.0.pom.sha1

[3/3] 완료

========================================
  📊 동기화 결과
========================================

  총 컴포넌트:  1

✅ Sync 완료!
========================================
========================================
  Nexus Repository Sync
========================================

📦 Repository:  pypi-hosted (pypi)
📤 Old Nexus:   http://54.180.250.105
📥 New Nexus:   http://3.39.252.179
👤 Username:    admin

[1/3] 패키지 목록 조회 중...
   발견된 컴포넌트: 1개

[2/3] 패키지 다운로드 및 업로드 중...

  📦 test-nexus-hello-utils==1.0.0
     ✓ test_nexus_hello_utils-1.0.0-py3-none-any.whl
     ✓ test_nexus_hello_utils-1.0.0.tar.gz

[3/3] 완료

========================================
  📊 동기화 결과
========================================

  총 컴포넌트:  1

✅ Sync 완료!
========================================

```

### 6. 신규 nexus에서 donwload 잘 되는지 확인

```sh
 ./scripts/download-test.sh
========================================
  Nexus 다운로드 테스트 (업로드 생략)
========================================

📋 설정 정보:
   NEXUS_URL: 3.39.252.179
   NEXUS_USERNAME: admin

🟢 [1/3] NPM 다운로드 테스트...
----------------------------------------

added 1 package in 480ms

> node-app@1.0.0 start
> node index.js

========================================
  Node.js App - Nexus 다운로드 테스트
========================================

📦 @test-nexus/hello-utils 패키지 테스트:

  sayHello("World"): Hello, World! from Nexus 🚀
  add(10, 20): 30
  getTimestamp(): 2026-01-18T07:41:29.723Z

✅ Nexus에서 패키지 다운로드 및 실행 성공!
✅ NPM 다운로드 성공!

🟡 [2/3] Python 다운로드 테스트...
----------------------------------------
Looking in indexes: http://admin:****@3.39.252.179/repository/pypi-hosted/simple/
Collecting test-nexus-hello-utils==1.0.0 (from -r requirements.txt (line 1))
  Downloading http://3.39.252.179/repository/pypi-hosted/packages/test-nexus-hello-utils/1.0.0/test_nexus_hello_utils-1.0.0-py3-none-any.whl (1.8 kB)
Installing collected packages: test-nexus-hello-utils
Successfully installed test-nexus-hello-utils-1.0.0
========================================
  Python App - Nexus 다운로드 테스트
========================================

📦 test-nexus-hello-utils 패키지 테스트:

  say_hello('World'): Hello, World! from Nexus 🚀
  add(10, 20): 30
  get_timestamp(): 2026-01-18T16:41:32.077606

✅ Nexus에서 패키지 다운로드 및 실행 성공!
✅ Python 다운로드 성공!

🔴 [3/3] Maven 다운로드 테스트...
----------------------------------------
========================================
  Java App - Nexus 다운로드 테스트
========================================

📦 com.testnexus:hello-utils 패키지 테스트:

  HelloUtils.sayHello("World"): Hello, World! from Nexus 🚀
  HelloUtils.add(10, 20): 30
  HelloUtils.getTimestamp(): 2026-01-18T07:41:35.137401Z

✅ Nexus에서 패키지 다운로드 및 실행 성공!
✅ Maven 다운로드 성공!

========================================
  📊 다운로드 테스트 결과
========================================

┌──────────┬──────────┐
│  Type    │ Download │
├──────────┼──────────┤
│  npm     │    ✅    │
├──────────┼──────────┤
│  pypi    │    ✅    │
├──────────┼──────────┤
│  maven   │    ✅    │
└──────────┴──────────┘

🎉 모든 다운로드 테스트 통과!
========================================
```

## 정리 (패키지 매니저별 API 차이)

| 항목 | npm | pypi | maven |
|------|-----|------|-------|
| 스코프 | `@scope/name` | 없음 | `groupId` |
| 파일 | `.tgz` | `.whl`, `.tar.gz` | `.jar`, `.pom` |
| 경로 | `@scope/name/-/name-ver.tgz` | `packages/name/ver/file` | `group/path/name/ver/file` |
| 메타데이터 | `package.json` 내장 | 별도 필요 | `.pom` 필수 |

### npm

```sh
## POST /service/rest/v1/components + npm.asset
npm-hosted/
└── @test-nexus/
    └── hello-utils/
        └── -/
            └── hello-utils-1.0.0.tgz
```

### pypi

```sh
## POST /service/rest/v1/components + pypi.asset
pypi-hosted/
└── packages/
    └── test-nexus-hello-utils/
        └── 1.0.0/
            ├── test_nexus_hello_utils-1.0.0-py3-none-any.whl
            └── test_nexus_hello_utils-1.0.0.tar.gz
```

### maven

```sh
## PUT /repository/{repo}/{path} (파일별 직접 업로드)
maven-hosted/
└── com/
    └── testnexus/
        └── hello-utils/
            └── 1.0.0/
                ├── hello-utils-1.0.0.jar
                ├── hello-utils-1.0.0.pom
                ├── hello-utils-1.0.0.jar.md5
                └── hello-utils-1.0.0.jar.sha1
```