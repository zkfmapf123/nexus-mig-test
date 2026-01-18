package com.testnexus.app;

import com.testnexus.HelloUtils;

/**
 * Nexus에서 패키지를 다운받아 테스트하는 Java 앱
 */
public class App {
    public static void main(String[] args) {
        System.out.println("========================================");
        System.out.println("  Java App - Nexus 다운로드 테스트");
        System.out.println("========================================\n");

        System.out.println("📦 com.testnexus:hello-utils 패키지 테스트:\n");
        System.out.println("  HelloUtils.sayHello(\"World\"): " + HelloUtils.sayHello("World"));
        System.out.println("  HelloUtils.add(10, 20): " + HelloUtils.add(10, 20));
        System.out.println("  HelloUtils.getTimestamp(): " + HelloUtils.getTimestamp());

        System.out.println("\n✅ Nexus에서 패키지 다운로드 및 실행 성공!");
    }
}
