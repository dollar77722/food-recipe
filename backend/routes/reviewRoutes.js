const express = require('express');
const router = express.Router();
const reviewController = require('../controllers/reviewController');
const { protect, admin } = require('../middleware/authMiddleware');

router.post('/', protect, reviewController.addReview);
router.get('/', protect, admin, reviewController.getAllReviews);

module.exports = router;
