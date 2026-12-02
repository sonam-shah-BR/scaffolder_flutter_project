import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_scaffold/token_store.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('reads nothing before a token is written', () async {
    expect(await SecureTokenStore().read(), isNull);
  });

  test('reads back the token it wrote', () async {
    final store = SecureTokenStore();

    await store.write('abc.def.ghi');

    expect(await SecureTokenStore().read(), 'abc.def.ghi');
  });

  test('reads nothing after the token is deleted', () async {
    final store = SecureTokenStore();
    await store.write('abc.def.ghi');

    await store.delete();

    expect(await store.read(), isNull);
  });
}
