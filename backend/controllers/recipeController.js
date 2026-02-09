const Recipe = require('../models/Recipe');

// @desc    Get all recipes
// @route   GET /api/recipes
// @access  Public
const getRecipes = async (req, res) => {
    try {
        const recipes = await Recipe.find({});
        res.json(recipes);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

// @desc    Create a recipe
// @route   POST /api/recipes
// @access  Private/Admin
const createRecipe = async (req, res) => {
    const { title, imageUrl, calories, prepTime, cookingTime, ingredients, instructions } = req.body;

    try {
        const recipe = new Recipe({
            title,
            imageUrl,
            calories,
            prepTime,
            cookingTime,
            ingredients,
            instructions,
            createdBy: req.user._id,
        });

        const createdRecipe = await recipe.save();
        res.status(201).json(createdRecipe);
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

// @desc    Update a recipe
// @route   PUT /api/recipes/:id
// @access  Private/Admin
const updateRecipe = async (req, res) => {
    try {
        const recipe = await Recipe.findById(req.params.id);

        if (recipe) {
            recipe.title = req.body.title || recipe.title;
            recipe.imageUrl = req.body.imageUrl || recipe.imageUrl;
            recipe.calories = req.body.calories || recipe.calories;
            recipe.prepTime = req.body.prepTime || recipe.prepTime;
            recipe.cookingTime = req.body.cookingTime || recipe.cookingTime;
            recipe.ingredients = req.body.ingredients || recipe.ingredients;
            recipe.instructions = req.body.instructions || recipe.instructions;

            const updatedRecipe = await recipe.save();
            res.json(updatedRecipe);
        } else {
            res.status(404).json({ message: 'Recipe not found' });
        }
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

// @desc    Delete a recipe
// @route   DELETE /api/recipes/:id
// @access  Private/Admin
const deleteRecipe = async (req, res) => {
    try {
        const recipe = await Recipe.findById(req.params.id);

        if (recipe) {
            await recipe.deleteOne();
            res.json({ message: 'Recipe removed' });
        } else {
            res.status(404).json({ message: 'Recipe not found' });
        }
    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

module.exports = { getRecipes, createRecipe, updateRecipe, deleteRecipe };
