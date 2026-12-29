/// Data JSON contoh menyerupai respons https://dummyjson.com/recipes.
const recipesJson = '''
{
  "recipes": [
    {
      "id": 1,
      "name": "Classic Margherita Pizza",
      "ingredients": ["Pizza dough", "Tomato sauce", "Fresh mozzarella cheese", "Fresh basil leaves"],
      "instructions": ["Preheat the oven to 475°F.", "Roll out the pizza dough and spread tomato sauce.", "Bake for 12-15 minutes."],
      "prepTimeMinutes": 20,
      "cookTimeMinutes": 15,
      "servings": 4,
      "difficulty": "Easy",
      "cuisine": "Italian",
      "caloriesPerServing": 300,
      "rating": 4.6,
      "image": "https://cdn.dummyjson.com/recipe-images/1.webp"
    },
    {
      "id": 2,
      "name": "Vegetarian Stir-Fry",
      "ingredients": ["Tofu, cubed", "Broccoli florets", "Carrots, sliced", "Soy sauce"],
      "instructions": ["Heat sesame oil in a wok.", "Stir-fry vegetables and tofu with soy sauce."],
      "prepTimeMinutes": 15,
      "cookTimeMinutes": 20,
      "servings": 3,
      "difficulty": "Medium",
      "cuisine": "Asian",
      "caloriesPerServing": 250,
      "rating": 4.7,
      "image": "https://cdn.dummyjson.com/recipe-images/2.webp"
    },
    {
      "id": 3,
      "name": "Chocolate Chip Cookies",
      "ingredients": ["All-purpose flour", "Butter", "Brown sugar", "Chocolate chips"],
      "instructions": ["Mix dry and wet ingredients.", "Bake at 350°F for 10 minutes."],
      "prepTimeMinutes": 15,
      "cookTimeMinutes": 10,
      "servings": 24,
      "difficulty": "Easy",
      "cuisine": "American",
      "caloriesPerServing": 150,
      "rating": 4.9,
      "image": "https://cdn.dummyjson.com/recipe-images/3.webp"
    }
  ],
  "total": 3,
  "skip": 0,
  "limit": 3
}
''';
