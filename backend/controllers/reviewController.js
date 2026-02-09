const Review = require('../models/Review');
const Recipe = require('../models/Recipe');

exports.addReview = async (req, res) => {
    const { recipeId, rating, comment } = req.body;

    try {
        const review = new Review({
            user: req.user._id, // From auth middleware
            recipe: recipeId,
            rating,
            comment
        });

        await review.save();

        res.status(201).json({ message: 'Review added successfully', review });
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Server error' });
    }
};

exports.getAllReviews = async (req, res) => {
    try {
        const reviews = await Review.find()
            .populate('user', 'name')
            .populate('recipe', 'title');
        res.status(200).json(reviews);
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Server error' });
    }
};
