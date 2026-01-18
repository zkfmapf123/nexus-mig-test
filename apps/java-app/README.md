# Java App

Nexus에서 `com.testnexus:hello-utils` 패키지를 다운받아 테스트하는 앱입니다.

## 사전 준비

1. `packages/java-package`가 Nexus에 업로드되어 있어야 합니다.
2. Nexus에 maven-group (또는 maven-hosted) repository가 설정되어 있어야 합니다.

## 설정

### 1. pom.xml에서 NEXUS_URL 수정

```xml
<repositories>
    <repository>
        <id>nexus</id>
        <name>Nexus Repository</name>
        <url>http://<NEXUS_URL>/repository/maven-group/</url>
    </repository>
</repositories>
```

### 2. ~/.m2/settings.xml에 인증 정보 추가 (필요한 경우)

```xml
<settings>
  <servers>
    <server>
      <id>nexus</id>
      <username>USERNAME</username>
      <password>PASSWORD</password>
    </server>
  </servers>
</settings>
```

## 실행

```bash
# 의존성 다운로드 및 컴파일
mvn compile

# 앱 실행
mvn exec:java
```

또는 JAR로 빌드 후 실행:

```bash
mvn package
java -jar target/java-app-1.0.0.jar
```

## 예상 결과

```
========================================
  Java App - Nexus 다운로드 테스트
========================================

📦 com.testnexus:hello-utils 패키지 테스트:

  HelloUtils.sayHello("World"): Hello, World! from Nexus 🚀
  HelloUtils.add(10, 20): 30
  HelloUtils.getTimestamp(): 2024-01-01T00:00:00.000Z

✅ Nexus에서 패키지 다운로드 및 실행 성공!
```
