const reviewModel = require("../models/reviewModel");

const createReview = async (req, res) => {
    try {
        // Get member ID from authenticated user
        const memberId = req.user.id;

        // Get review details from request
        const { productId, rating, reviewText } = req.body;

        const review = await reviewModel.createReview(
            memberId,
            productId,
            rating,
            reviewText
        );

        res.status(201).json({
            success: true,
            message: "Review created successfully.",
            review
        });

    } catch (err) {
        console.error(err);

        // Return validation errors from PostgreSQL
        if (err.code === "P0001") {
            return res.status(400).json({
                success: false,
                message: err.message
            });
        }

        res.status(500).json({
            success: false,
            message: "Server error."
        });
    }
};

module.exports = { createReview };