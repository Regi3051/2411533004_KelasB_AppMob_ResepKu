import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:resepku/models/recipe.dart';
import 'package:resepku/services/recipe_service.dart';

void main() {
  group('Recipe.fromJson', () {
    test('membaca rating int sebagai double dan mengisi nilai default', () {
      final recipe = Recipe.fromJson({
        'id': 99,
        'name': 'Nasi Goreng Spesial',
        'rating': 5,
      });

      expect(recipe.id, 99);
      expect(recipe.name, 'Nasi Goreng Spesial');
      expect(recipe.rating, 5.0);
      expect(recipe.rating, isA<double>());
      expect(recipe.cuisine, '-');
      expect(recipe.difficulty, '-');
      expect(recipe.prepTimeMinutes, 0);
      expect(recipe.cookTimeMinutes, 0);
      expect(recipe.servings, 1);
      expect(recipe.caloriesPerServing, 0);
      expect(recipe.image, '');
      expect(recipe.ingredients, isEmpty);
      expect(recipe.instructions, isEmpty);
    });
  });

  group('RecipeService (MockClient)', () {
    test('fetchRecipes mengembalikan List<Recipe> dari respons sukses', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/recipes');
        expect(request.url.queryParameters['limit'], '50');
        return http.Response(
          jsonEncode({
            'recipes': [
              {
                'id': 1,
                'name': 'Classic Margherita Pizza',
                'cuisine': 'Italian',
                'difficulty': 'Easy',
                'prepTimeMinutes': 20,
                'cookTimeMinutes': 15,
                'servings': 4,
                'caloriesPerServing': 300,
                'rating': 4.6,
                'image': 'https://cdn.dummyjson.com/recipe-images/1.webp',
                'ingredients': ['Pizza dough', 'Tomato sauce'],
                'instructions': ['Preheat oven', 'Bake pizza'],
              },
              {
                'id': 7,
                'name': 'Tomato Basil Bruschetta',
                'cuisine': 'Italian',
                'difficulty': 'Easy',
                'prepTimeMinutes': 10,
                'cookTimeMinutes': 5,
                'servings': 4,
                'caloriesPerServing': 150,
                'rating': 5,
                'image': 'https://cdn.dummyjson.com/recipe-images/7.webp',
                'ingredients': ['Baguette', 'Tomatoes'],
                'instructions': ['Toast bread', 'Add topping'],
              },
            ],
            'total': 50,
            'skip': 0,
            'limit': 50,
          }),
          200,
        );
      });

      final service = RecipeService(client: client);
      final recipes = await service.fetchRecipes();

      expect(recipes.length, 2);
      expect(recipes.first.name, 'Classic Margherita Pizza');
      expect(recipes.first.instructions.length, 2);
      expect(recipes.last.rating, 5.0);
      service.close();
    });

    test('fetchRecipes melempar RecipeServiceException saat status 404', () async {
      final client = MockClient((_) async => http.Response('Not Found', 404));
      final service = RecipeService(client: client);

      await expectLater(
        service.fetchRecipes(),
        throwsA(
          isA<RecipeServiceException>().having(
            (e) => e.message,
            'message',
            contains('404'),
          ),
        ),
      );
      service.close();
    });

    test('searchRecipes meng-encode query dengan benar', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/recipes/search');
        expect(request.url.queryParameters['q'], 'chicken pasta');
        return http.Response(jsonEncode({'recipes': []}), 200);
      });
      final service = RecipeService(client: client);
      final results = await service.searchRecipes('chicken pasta');
      expect(results, isEmpty);
      service.close();
    });

    test('addRecipe mengirim POST JSON dan mem-parse respons parsial', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/recipes/add');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['name'], 'Rendang');
        expect(body['cuisine'], 'Indonesian');
        expect(body['cookTimeMinutes'], 180);
        return http.Response(
          jsonEncode({
            'id': 51,
            'name': 'Rendang',
            'cuisine': 'Indonesian',
            'cookTimeMinutes': 180,
          }),
          200,
        );
      });
      final service = RecipeService(client: client);
      final created = await service.addRecipe(
        name: 'Rendang',
        cuisine: 'Indonesian',
        cookTimeMinutes: 180,
      );
      expect(created.id, 51);
      expect(created.name, 'Rendang');
      expect(created.difficulty, '-');
      service.close();
    });

    test('updateRecipe mengirim PUT dan deleteRecipe mengirim DELETE', () async {
      final client = MockClient((request) async {
        if (request.method == 'PUT') {
          expect(request.url.path, '/recipes/1');
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode({'id': 1, 'name': body['name']}),
            200,
          );
        }
        expect(request.method, 'DELETE');
        expect(request.url.path, '/recipes/1');
        return http.Response(
          jsonEncode({'id': 1, 'isDeleted': true}),
          200,
        );
      });
      final service = RecipeService(client: client);
      final updated = await service.updateRecipe(1, name: 'Pizza Spesial');
      expect(updated.name, 'Pizza Spesial');
      final deleted = await service.deleteRecipe(1);
      expect(deleted['isDeleted'], isTrue);
      service.close();
    });
  });
}
