/**
 * Nexus에서 패키지를 다운받아 테스트하는 Node.js 앱
 */

const { sayHello, add, getTimestamp } = require('@test-nexus/hello-utils');

console.log('========================================');
console.log('  Node.js App - Nexus 다운로드 테스트');
console.log('========================================\n');

console.log('📦 @test-nexus/hello-utils 패키지 테스트:\n');
console.log('  sayHello("World"):', sayHello('World'));
console.log('  add(10, 20):', add(10, 20));
console.log('  getTimestamp():', getTimestamp());

console.log('\n✅ Nexus에서 패키지 다운로드 및 실행 성공!');
