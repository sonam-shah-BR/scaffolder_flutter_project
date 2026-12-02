import 'package:flutter_test/flutter_test.dart';
import 'package:hello_scaffold/config.dart';

void main() {
  test('defaults to the documented TaskNest server', () {
    expect(apiBaseUrl().toString(), 'https://api.tasknest.example.com/v1');
  });

  test('accepts another https address', () {
    expect(
      apiBaseUrl('https://staging.example.com/v1').toString(),
      'https://staging.example.com/v1',
    );
  });

  test('accepts plain http only for a local development server', () {
    expect(apiBaseUrl('http://localhost:8080/v1').host, 'localhost');
    expect(apiBaseUrl('http://10.0.2.2:8080/v1').host, '10.0.2.2');
  });

  test('refuses plain http to a remote server', () {
    expect(() => apiBaseUrl('http://api.example.com/v1'), throwsArgumentError);
  });

  test('refuses an address that is not absolute', () {
    expect(() => apiBaseUrl('api.example.com/v1'), throwsArgumentError);
  });

  test('refuses an empty address', () {
    expect(() => apiBaseUrl(''), throwsArgumentError);
  });
}
