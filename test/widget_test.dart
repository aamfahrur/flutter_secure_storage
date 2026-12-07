import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage_demo/secure_storage_page.dart';
import 'package:flutter_secure_storage_demo/token_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  group('TokenStore', () {
    test('save lalu read mengembalikan nilai yang sama', () async {
      final store = TokenStore();
      await store.save('abc123');

      expect(await store.read(), 'abc123');
      expect(await store.exists(), isTrue);
    });

    test('read mengembalikan null jika kosong', () async {
      expect(await TokenStore().read(), isNull);
    });

    test('delete menghapus token', () async {
      final store = TokenStore();
      await store.save('abc123');
      await store.delete();

      expect(await store.read(), isNull);
      expect(await store.exists(), isFalse);
    });

    test('clearAll menghapus semua data', () async {
      FlutterSecureStorage.setMockInitialValues({
        'auth_token': 'x',
        'lain': 'y',
      });
      final store = TokenStore();
      await store.clearAll();

      expect(await store.read(), isNull);
    });
  });

  group('SecureStoragePage', () {
    testWidgets('menampilkan Kosong lalu Tersimpan setelah menyimpan', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: SecureStoragePage()));
      await tester.pumpAndSettle();
      expect(find.text('Kosong'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'token-rahasia');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      expect(find.text('Tersimpan'), findsOneWidget);
      // Nilai disamarkan sampai tombol mata ditekan.
      expect(find.text('token-rahasia'), findsNothing);

      await tester.tap(find.byIcon(Icons.visibility));
      await tester.pump();
      expect(find.text('token-rahasia'), findsOneWidget);
    });

    testWidgets('memuat token yang sudah tersimpan saat dibuka', (
      tester,
    ) async {
      FlutterSecureStorage.setMockInitialValues({'auth_token': 'lama'});

      await tester.pumpWidget(const MaterialApp(home: SecureStoragePage()));
      await tester.pumpAndSettle();

      expect(find.text('Tersimpan'), findsOneWidget);
    });
  });
}
