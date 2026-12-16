import transitTest from './Transit.test'
import localUnitTest from './LocalUnit.test';

export default function testsuite() {
  localUnitTest();
  transitTest()
}