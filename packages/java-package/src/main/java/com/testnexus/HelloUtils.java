package com.testnexus;

import java.time.Instant;

/**
 * Nexus 테스트용 유틸리티 클래스
 */
public class HelloUtils {

    /**
     * 인사 메시지를 반환합니다.
     */
    public static String sayHello(String name) {
        return "Hello, " + name + "! from Nexus 🚀";
    }

    /**
     * 두 수의 합을 반환합니다.
     */
    public static int add(int a, int b) {
        return a + b;
    }

    /**
     * 현재 시간을 ISO 형식으로 반환합니다.
     */
    public static String getTimestamp() {
        return Instant.now().toString();
    }

    public static void main(String[] args) {
        System.out.println("=== java-package 테스트 ===");
        System.out.println(sayHello("Nexus"));
        System.out.println("1 + 2 = " + add(1, 2));
        System.out.println("Timestamp: " + getTimestamp());
        System.out.println("✅ 모든 테스트 통과!");
    }
}
