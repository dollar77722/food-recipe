const express = require('express');
const router = express.Router();
const { getRecipes, createRecipe, updateRecipe, deleteRecipe } = require('../controllers/recipeController');
const { protect, admin } = require('../middleware/authMiddleware');

router.route('/')
    .get(getRecipes)
    .post(protect, admin, createRecipe);

router.route('/:id')
    .put(protect, admin, updateRecipe)
    .delete(protect, admin, deleteRecipe);

module.exports = router;
