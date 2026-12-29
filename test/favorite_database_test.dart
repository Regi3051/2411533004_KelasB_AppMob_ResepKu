// Unit test FavoriteDatabase dengan SQLite versi komputer (sqflite_common_ffi).
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:resepku/data/favorite_database.dart';
import 'package:resepku/models/favorite.dart';
import 'package:resepku/models/recipe.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const rendang = Recipe(
  id: 1,
  name: 'Rendang',
  cuisine: 'Indonesian',
  difficulty: 'Hard',
  prepTimeMinutes: 30,
  cookTimeMinutes: 180,
  servings: 6,
  caloriesPerServing: 450,
  rating: 4.9,
  image: '',
  ingredients: ['Daging sapi', 'Santan', 'Cabai'],
  instructions: ['Tumis bumbu.', 'Masak dengan santan hingga kering.'],
);

const soto = Recipe(
  id: 2,
  name: 'Soto Padang',
  cuisine: 'Indonesian',
  difficulty: 'Medium',
  prepTimeMinutes: 20,
  cookTimeMinutes: 60,
  servings: 4,
  caloriesPerServing: 300,
  rating: 4.7,
  image: '',
  ingredients: ['Daging sapi', 'Bihun'],
);

final favRendang = Favorite(recipe: rendang, savedAt: DateTime(2026, 10, 1));
final favSoto = Favorite(recipe: soto, savedAt: DateTime(2026, 10, 2));

void main() {
  sqfliteFfiInit(); // SQLite versi komputer

  late FavoriteDatabase db;

  // Database di memori: setiap test mulai dari kosong
  setUp(
    () => db = FavoriteDatabase(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    ),
  );

  tearDown(() => db.close());

  test('insert lalu getAll, yang terbaru di atas', () async {
    await db.insert(favRendang);
    await db.insert(favSoto);

    final all = await db.getAll();
    expect(all.map((f) => f.recipe.name), ['Soto Padang', 'Rendang']);
  });

  test('resep tersimpan utuh, termasuk bahan dan langkah', () async {
    await db.insert(favRendang);

    final saved = (await db.getAll()).single;
    expect(saved.recipe.ingredients, rendang.ingredients);
    expect(saved.recipe.instructions, hasLength(2));
    expect(saved.savedAt, DateTime(2026, 10, 1));
    expect(saved.cookedCount, 0);
  });

  test('insert id yang sama mengganti baris lama', () async {
    await db.insert(favRendang);
    await db.insert(favRendang.copyWith(note: 'versi baru'));

    final all = await db.getAll();
    expect(all, hasLength(1));
    expect(all.single.note, 'versi baru');
  });

  test('updateNote dan delete', () async {
    await db.insert(favRendang);
    await db.updateNote(1, 'Kurangi santan');
    expect((await db.getAll()).first.note, 'Kurangi santan');

    await db.delete(1);
    expect(await db.getAll(), isEmpty);
  });

  test('deleteAll menghapus seluruh baris favorit', () async {
    await db.insert(favRendang);
    await db.insert(favSoto);
    expect(await db.getAll(), hasLength(2));

    await db.deleteAll();
    expect(await db.getAll(), isEmpty);
  });

  test('incrementCooked menambah hitungan secara bertahap', () async {
    await db.insert(favRendang);
    await db.insert(favSoto);

    await db.incrementCooked(1);
    await db.incrementCooked(1);

    final all = await db.getAll();
    final savedRendang = all.firstWhere((f) => f.recipe.id == 1);
    final savedSoto = all.firstWhere((f) => f.recipe.id == 2);
    expect(savedRendang.cookedCount, 2);
    expect(savedSoto.cookedCount, 0);
  });

  test('migrasi versi 1 ke 3 tidak menghapus data dan mengisi default', () async {
    final dir = await Directory.systemTemp.createTemp('resepku_test_v1');
    final path = p.join(dir.path, 'lama_v1.db');

    // 1. Tabel versi 1 dibuat manual, tanpa kolom note dan cooked_count
    final old = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) => db.execute(
          'CREATE TABLE favorites (id INTEGER PRIMARY KEY, name TEXT NOT NULL, '
          'data TEXT NOT NULL, saved_at INTEGER NOT NULL)',
        ),
      ),
    );
    final row = favRendang.toMap();
    await old.insert('favorites', {
      for (final column in ['id', 'name', 'data', 'saved_at']) column: row[column],
    });
    await old.close();

    // 2. File yang sama dibuka oleh FavoriteDatabase versi 3 -> onUpgrade v1->v2->v3
    final upgraded = FavoriteDatabase(factory: databaseFactoryFfi, path: path);
    final all = await upgraded.getAll();
    expect(all.single.recipe.name, 'Rendang');
    expect(all.single.note, '');
    expect(all.single.cookedCount, 0);

    await upgraded.updateNote(1, 'Pedas');
    await upgraded.incrementCooked(1);
    final updated = (await upgraded.getAll()).single;
    expect(updated.note, 'Pedas');
    expect(updated.cookedCount, 1);

    await upgraded.close();
    await dir.delete(recursive: true);
  });

  test('migrasi versi 2 ke 3 mempertahankan catatan dan menambah cooked_count', () async {
    final dir = await Directory.systemTemp.createTemp('resepku_test_v2');
    final path = p.join(dir.path, 'lama_v2.db');

    // 1. Tabel versi 2 dibuat manual dengan kolom note, tanpa cooked_count
    final old = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, version) => db.execute(
          'CREATE TABLE favorites (id INTEGER PRIMARY KEY, name TEXT NOT NULL, '
          "data TEXT NOT NULL, note TEXT NOT NULL DEFAULT '', saved_at INTEGER NOT NULL)",
        ),
      ),
    );
    final row = favRendang.copyWith(note: 'Kurangi garam').toMap();
    await old.insert('favorites', {
      for (final column in ['id', 'name', 'data', 'note', 'saved_at'])
        column: row[column],
    });
    await old.close();

    // 2. Dibuka oleh FavoriteDatabase versi 3 -> hanya blok if (oldVersion < 3)
    final upgraded = FavoriteDatabase(factory: databaseFactoryFfi, path: path);
    final all = await upgraded.getAll();
    expect(all.single.recipe.name, 'Rendang');
    expect(all.single.note, 'Kurangi garam');
    expect(all.single.cookedCount, 0);

    await upgraded.incrementCooked(1);
    expect((await upgraded.getAll()).single.cookedCount, 1);

    await upgraded.close();
    await dir.delete(recursive: true);
  });
}
