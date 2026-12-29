import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:resepku/main.dart';
import 'package:resepku/providers/favorite_provider.dart';
import 'package:resepku/providers/settings_provider.dart';
import 'package:resepku/services/recipe_service.dart';
import 'package:resepku/widgets/recipe_grid_card.dart';
import 'package:resepku/widgets/recipe_tile.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'fakes.dart';
import 'fixtures.dart';

http.Client okClient() => MockClient(
  (request) async => http.Response(
    recipesJson,
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  ),
);

void usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

// Penyimpanan favorit di memori (fakes.dart), sehingga test tidak membutuhkan
// SQLite. SettingsProvider membaca SharedPreferences tiruan dari setUp.
Widget buildApp(
  http.Client client, {
  MemoryFavoriteStore? store,
  SettingsProvider? settings,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (context) => settings ?? SettingsProvider()),
      ChangeNotifierProvider(
        create: (context) =>
            FavoriteProvider(store ?? MemoryFavoriteStore())..load(),
      ),
      Provider(create: (context) => RecipeService(client: client)),
    ],
    child: const ResepKuApp(),
  );
}

void main() {
  setUp(() {
    // SharedPreferences di memori, kosong pada awal setiap test
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('Home memuat resep dari API dan tanpa overflow pada 360 dp', (
    tester,
  ) async {
    usePhoneSize(tester);
    await tester.pumpWidget(buildApp(okClient()));
    await tester.pumpAndSettle();

    expect(find.text('Classic Margherita Pizza'), findsOneWidget);
    expect(find.text('2411533004  •  Regi Heksa Ananda'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Halaman detail menampilkan porsi dan langkah memasak', (
    tester,
  ) async {
    usePhoneSize(tester);
    await tester.pumpWidget(buildApp(okClient()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Classic Margherita Pizza'));
    await tester.pumpAndSettle();

    expect(find.text('Porsi'), findsOneWidget);
    expect(find.text('Total kalori: 1200 kkal'), findsOneWidget);
    expect(find.text('Bahan'), findsOneWidget);
    expect(find.text('Langkah'), findsOneWidget);
  });

  testWidgets('Pilihan grid dibaca dari SharedPreferences saat aplikasi dibuka', (
    tester,
  ) async {
    usePhoneSize(tester);
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({
          SettingsProvider.keyGrid: true,
        });
    final settings = SettingsProvider();
    await settings.load(); // seperti di main, sebelum runApp

    await tester.pumpWidget(buildApp(okClient(), settings: settings));
    await tester.pumpAndSettle();

    expect(find.byType(RecipeGridCard), findsWidgets);
    expect(find.byType(RecipeTile), findsNothing);
  });

  testWidgets('Favorit dan catatan yang tersimpan tampil saat aplikasi dibuka', (
    tester,
  ) async {
    usePhoneSize(tester);
    final store = MemoryFavoriteStore([sampleFavorite(note: 'Tambah keju')]);

    await tester.pumpWidget(buildApp(okClient(), store: store));
    await tester.pumpAndSettle();

    expect(find.text('1'), findsOneWidget); // badge dari data tersimpan
    await tester.tap(find.byTooltip('Favorit saya'));
    await tester.pumpAndSettle();

    expect(find.text('Classic Margherita Pizza'), findsOneWidget);
    // textContaining: subtitle boleh berisi teks lain, misalnya jumlah dimasak
    expect(find.textContaining('Tambah keju'), findsOneWidget);
    expect(find.text('Dimasak 0 kali'), findsOneWidget);
  });

  testWidgets('Urutan favorit berubah ke Nama A–Z dan tersimpan', (
    tester,
  ) async {
    usePhoneSize(tester);
    final store = MemoryFavoriteStore([
      sampleFavorite(index: 1, savedAt: DateTime(2026, 10, 3)), // Vegetarian
      sampleFavorite(index: 0, savedAt: DateTime(2026, 10, 1)), // Classic
    ]);
    final settings = SettingsProvider();
    await settings.load();

    await tester.pumpWidget(
      buildApp(okClient(), store: store, settings: settings),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Favorit saya'));
    await tester.pumpAndSettle();

    // Awalnya terbaru disimpan: Vegetarian di atas Classic
    final vegBefore = tester.getTopLeft(find.text('Vegetarian Stir-Fry')).dy;
    final classicBefore = tester
        .getTopLeft(find.text('Classic Margherita Pizza'))
        .dy;
    expect(vegBefore, lessThan(classicBefore));

    await tester.tap(find.byTooltip('Urutkan favorit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nama A–Z'));
    await tester.pumpAndSettle();

    // Setelah Nama A–Z: Classic di atas Vegetarian
    final classicAfter = tester
        .getTopLeft(find.text('Classic Margherita Pizza'))
        .dy;
    final vegAfter = tester.getTopLeft(find.text('Vegetarian Stir-Fry')).dy;
    expect(classicAfter, lessThan(vegAfter));
    expect(settings.favoriteSort, FavoriteSort.name);
  });

  testWidgets('Hapus semua favorit di Pengaturan dengan konfirmasi dan SnackBar', (
    tester,
  ) async {
    usePhoneSize(tester);
    final store = MemoryFavoriteStore([
      sampleFavorite(index: 0),
      sampleFavorite(index: 1, savedAt: DateTime(2026, 10, 2)),
    ]);

    await tester.pumpWidget(buildApp(okClient(), store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Pengaturan'));
    await tester.pumpAndSettle();

    expect(find.text('2 resep tersimpan'), findsOneWidget);
    await tester.tap(find.text('Hapus semua favorit'));
    await tester.pumpAndSettle();

    expect(find.text('Hapus semua favorit?'), findsOneWidget);
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(find.text('Semua resep favorit telah dihapus'), findsOneWidget);
    expect(find.text('Belum ada resep favorit tersimpan'), findsOneWidget);
    expect(await store.getAll(), isEmpty);
  });

  testWidgets('Tombol Sudah dimasak menambah jumlah dimasak', (tester) async {
    usePhoneSize(tester);
    final store = MemoryFavoriteStore([sampleFavorite(cookedCount: 0)]);

    await tester.pumpWidget(buildApp(okClient(), store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Favorit saya'));
    await tester.pumpAndSettle();

    expect(find.text('Dimasak 0 kali'), findsOneWidget);
    await tester.tap(find.text('Sudah dimasak'));
    await tester.pumpAndSettle();

    expect(find.text('Dimasak 1 kali'), findsOneWidget);
    expect((await store.getAll()).single.cookedCount, 1);
  });

  testWidgets('Mode gelap dibaca dari SharedPreferences saat aplikasi dibuka', (
    tester,
  ) async {
    usePhoneSize(tester);
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({
          SettingsProvider.keyDark: true,
        });
    final settings = SettingsProvider();
    await settings.load();

    await tester.pumpWidget(buildApp(okClient(), settings: settings));
    await tester.pumpAndSettle();

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);
  });

  testWidgets('Hapus favorit dari DetailPage mengurangi badge dan mengosongkan Favorit', (
    tester,
  ) async {
    usePhoneSize(tester);
    final store = MemoryFavoriteStore([sampleFavorite(note: 'Pedas')]);

    await tester.pumpWidget(buildApp(okClient(), store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Favorit saya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Classic Margherita Pizza'));
    await tester.pumpAndSettle();

    expect(find.text('Bahan'), findsOneWidget);
    expect(find.text('Langkah'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite));
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.textContaining('Belum ada resep favorit.'), findsOneWidget);
    expect(await store.getAll(), isEmpty);
  });
}
