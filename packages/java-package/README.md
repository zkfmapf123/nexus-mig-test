# com.testnexus:hello-utils

Nexus 테스트용 Java (Maven) 패키지입니다.

## 로컬 테스트

```bash
mvn compile exec:java -Dexec.mainClass="com.testnexus.HelloUtils"
```

또는 빌드 후 실행:

```bash
mvn package
java -cp target/hello-utils-1.0.0.jar com.testnexus.HelloUtils
```

## Nexus에 업로드

### 1. pom.xml에서 NEXUS_URL 수정

```xml
<distributionManagement>
    <repository>
        <id>nexus</id>
        <name>Nexus Releases</name>
        <url>http://<NEXUS_URL>/repository/maven-hosted/</url>
    </repository>
</distributionManagement>
```

### 2. ~/.m2/settings.xml에 인증 정보 추가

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

### 3. 배포

```bash
mvn deploy
```

## 제공 메서드

- `HelloUtils.sayHello(name)` - 인사 메시지 반환
- `HelloUtils.add(a, b)` - 두 수의 합 반환
- `HelloUtils.getTimestamp()` - 현재 시간 반환
