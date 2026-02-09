import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recipe_provider.dart';
import '../models/recipe.dart';

class EditRecipeScreen extends StatefulWidget {
  static const routeName = '/edit-recipe';
  const EditRecipeScreen({super.key});

  @override
  State<EditRecipeScreen> createState() => _EditRecipeScreenState();
}

class _EditRecipeScreenState extends State<EditRecipeScreen> {
  final _prepTimeFocusNode = FocusNode();
  final _cookingTimeFocusNode = FocusNode();
  final _caloriesFocusNode = FocusNode();
  final _imageUrlController = TextEditingController();
  final _imageUrlFocusNode = FocusNode();
  final _form = GlobalKey<FormState>();

  var _editedRecipe = Recipe(
    id: '',
    title: '',
    imageUrl: '',
    calories: 0,
    prepTime: '',
    cookingTime: '',
    ingredients: [],
    instructions: [],
  );

  var _initValues = {
    'title': '',
    'calories': '',
    'prepTime': '',
    'cookingTime': '',
    'ingredients': '', // Comma separated for simplicity
    'instructions': '', // Pipe separated or new line
  };
  var _isInit = true;
  var _isLoading = false;

  @override
  void initState() {
    _imageUrlFocusNode.addListener(_updateImageUrl);
    super.initState();
  }

  @override
  void didChangeDependencies() {
    if (_isInit) {
      final recipeId = ModalRoute.of(context)?.settings.arguments as String?;
      if (recipeId != null) {
        _editedRecipe = Provider.of<RecipeProvider>(
          context,
          listen: false,
        ).findById(recipeId);
        _initValues = {
          'title': _editedRecipe.title,
          'calories': _editedRecipe.calories.toString(),
          'prepTime': _editedRecipe.prepTime,
          'cookingTime': _editedRecipe.cookingTime,
          'ingredients': _editedRecipe.ingredients.join(
            '\n',
          ), // New line separated
          'instructions': _editedRecipe.instructions.join(
            '\n',
          ), // New line separated
        };
        _imageUrlController.text = _editedRecipe.imageUrl;
      }
    }
    _isInit = false;
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    _imageUrlFocusNode.removeListener(_updateImageUrl);
    _prepTimeFocusNode.dispose();
    _cookingTimeFocusNode.dispose();
    _caloriesFocusNode.dispose();
    _imageUrlController.dispose();
    _imageUrlFocusNode.dispose();
    super.dispose();
  }

  void _updateImageUrl() {
    if (!_imageUrlFocusNode.hasFocus) {
      setState(() {});
    }
  }

  Future<void> _saveForm() async {
    final isValid = _form.currentState!.validate();
    if (!isValid) {
      return;
    }
    _form.currentState!.save();
    setState(() {
      _isLoading = true;
    });

    try {
      if (_editedRecipe.id != '') {
        await Provider.of<RecipeProvider>(
          context,
          listen: false,
        ).updateRecipe(_editedRecipe.id, _editedRecipe);
      } else {
        await Provider.of<RecipeProvider>(
          context,
          listen: false,
        ).addRecipe(_editedRecipe);
      }
    } catch (error) {
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('An error occurred!'),
          content: const Text('Something went wrong.'),
          actions: [
            TextButton(
              child: const Text('Okay'),
              onPressed: () {
                Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
      );
    }

    setState(() {
      _isLoading = false;
    });
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Edit Recipe',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color.fromARGB(255, 236, 129, 7),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(icon: const Icon(Icons.save), onPressed: _saveForm),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _form,
                child: ListView(
                  children: [
                    TextFormField(
                      initialValue: _initValues['title'],
                      decoration: const InputDecoration(labelText: 'Title'),
                      textInputAction: TextInputAction.next,
                      onFieldSubmitted: (_) {
                        FocusScope.of(context).requestFocus(_caloriesFocusNode);
                      },
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please provide a title.';
                        }
                        return null;
                      },
                      onSaved: (value) {
                        _editedRecipe = Recipe(
                          title: value!,
                          imageUrl: _editedRecipe.imageUrl,
                          calories: _editedRecipe.calories,
                          prepTime: _editedRecipe.prepTime,
                          cookingTime: _editedRecipe.cookingTime,
                          ingredients: _editedRecipe.ingredients,
                          instructions: _editedRecipe.instructions,
                          id: _editedRecipe.id,
                        );
                      },
                    ),
                    TextFormField(
                      initialValue: _initValues['calories'],
                      decoration: const InputDecoration(labelText: 'Calories'),
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.number,
                      focusNode: _caloriesFocusNode,
                      onFieldSubmitted: (_) {
                        FocusScope.of(context).requestFocus(_prepTimeFocusNode);
                      },
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please enter calories.';
                        }
                        if (int.tryParse(value) == null) {
                          return 'Please enter a valid number.';
                        }
                        return null;
                      },
                      onSaved: (value) {
                        _editedRecipe = Recipe(
                          title: _editedRecipe.title,
                          imageUrl: _editedRecipe.imageUrl,
                          calories: int.parse(value!),
                          prepTime: _editedRecipe.prepTime,
                          cookingTime: _editedRecipe.cookingTime,
                          ingredients: _editedRecipe.ingredients,
                          instructions: _editedRecipe.instructions,
                          id: _editedRecipe.id,
                        );
                      },
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          margin: const EdgeInsets.only(top: 8, right: 10),
                          decoration: BoxDecoration(
                            border: Border.all(width: 1, color: Colors.grey),
                          ),
                          child: _imageUrlController.text.isEmpty
                              ? const Text('Enter a URL')
                              : FittedBox(
                                  child: Image.network(
                                    _imageUrlController.text,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                        ),
                        Expanded(
                          child: TextFormField(
                            decoration: const InputDecoration(
                              labelText: 'Image URL',
                            ),
                            keyboardType: TextInputType.url,
                            textInputAction: TextInputAction.done,
                            controller: _imageUrlController,
                            focusNode: _imageUrlFocusNode,
                            onFieldSubmitted: (_) {
                              _saveForm();
                            },
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Please enter an image URL.';
                              }
                              return null;
                            },
                            onSaved: (value) {
                              _editedRecipe = Recipe(
                                title: _editedRecipe.title,
                                imageUrl: value!,
                                calories: _editedRecipe.calories,
                                prepTime: _editedRecipe.prepTime,
                                cookingTime: _editedRecipe.cookingTime,
                                ingredients: _editedRecipe.ingredients,
                                instructions: _editedRecipe.instructions,
                                id: _editedRecipe.id,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    TextFormField(
                      initialValue: _initValues['prepTime'],
                      decoration: const InputDecoration(
                        labelText: 'Prep Time (e.g., 30 mins)',
                      ),
                      textInputAction: TextInputAction.next,
                      focusNode: _prepTimeFocusNode,
                      onFieldSubmitted: (_) {
                        FocusScope.of(
                          context,
                        ).requestFocus(_cookingTimeFocusNode);
                      },
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please provide prep time.';
                        }
                        return null;
                      },
                      // test change
                      onSaved: (value) {
                        _editedRecipe = Recipe(
                          title: _editedRecipe.title,
                          imageUrl: _editedRecipe.imageUrl,
                          calories: _editedRecipe.calories,
                          prepTime: value!,
                          cookingTime: _editedRecipe.cookingTime,
                          ingredients: _editedRecipe.ingredients,
                          instructions: _editedRecipe.instructions,
                          id: _editedRecipe.id,
                        );
                      },
                    ),
                    TextFormField(
                      initialValue: _initValues['cookingTime'],
                      decoration: const InputDecoration(
                        labelText: 'Cooking Time (e.g., 1 hour)',
                      ),
                      textInputAction: TextInputAction.next,
                      focusNode: _cookingTimeFocusNode,
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please provide cooking time.';
                        }
                        return null;
                      },
                      onSaved: (value) {
                        _editedRecipe = Recipe(
                          title: _editedRecipe.title,
                          imageUrl: _editedRecipe.imageUrl,
                          calories: _editedRecipe.calories,
                          prepTime: _editedRecipe.prepTime,
                          cookingTime: value!,
                          ingredients: _editedRecipe.ingredients,
                          instructions: _editedRecipe.instructions,
                          id: _editedRecipe.id,
                        );
                      },
                    ),
                    TextFormField(
                      initialValue: _initValues['ingredients'],
                      decoration: const InputDecoration(
                        labelText: 'Ingredients (One per line)',
                      ),
                      keyboardType: TextInputType.multiline,
                      maxLines: 3,
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please provide ingredients.';
                        }
                        return null;
                      },
                      onSaved: (value) {
                        _editedRecipe = Recipe(
                          title: _editedRecipe.title,
                          imageUrl: _editedRecipe.imageUrl,
                          calories: _editedRecipe.calories,
                          prepTime: _editedRecipe.prepTime,
                          cookingTime: _editedRecipe.cookingTime,
                          ingredients: value!.split('\n'),
                          instructions: _editedRecipe.instructions,
                          id: _editedRecipe.id,
                        );
                      },
                    ),
                    TextFormField(
                      initialValue: _initValues['instructions'],
                      decoration: const InputDecoration(
                        labelText: 'Instructions (One per line)',
                      ),
                      keyboardType: TextInputType.multiline,
                      maxLines: 3,
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please provide instructions.';
                        }
                        return null;
                      },
                      onSaved: (value) {
                        _editedRecipe = Recipe(
                          title: _editedRecipe.title,
                          imageUrl: _editedRecipe.imageUrl,
                          calories: _editedRecipe.calories,
                          prepTime: _editedRecipe.prepTime,
                          cookingTime: _editedRecipe.cookingTime,
                          ingredients: _editedRecipe.ingredients,
                          instructions: value!.split('\n'),
                          id: _editedRecipe.id,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
