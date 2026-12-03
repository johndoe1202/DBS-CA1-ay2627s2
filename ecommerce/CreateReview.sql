-- ============================================
-- CREATE REVIEW TABLE
-- ============================================

CREATE TABLE IF NOT EXISTS public.review (
    id SERIAL PRIMARY KEY,
    member_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    review_text TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_review_member
        FOREIGN KEY (member_id)
        REFERENCES public.member(id),

    CONSTRAINT fk_review_product
        FOREIGN KEY (product_id)
        REFERENCES public.product(id)
);


-- ============================================
-- FUNCTION: CREATE REVIEW
-- ============================================

CREATE OR REPLACE FUNCTION public.create_review(
    p_member_id INTEGER,
    p_product_id INTEGER,
    p_rating INTEGER,
    p_review_text TEXT
)
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_review_id INTEGER;
BEGIN

    -- Check if member exists
    IF NOT EXISTS (
        SELECT 1
        FROM public.member
        WHERE id = p_member_id
    ) THEN
        RAISE EXCEPTION 'Member does not exist.';
    END IF;

    -- Check if product exists
    IF NOT EXISTS (
        SELECT 1
        FROM public.product
        WHERE id = p_product_id
    ) THEN
        RAISE EXCEPTION 'Product does not exist.';
    END IF;

    -- Validate rating
    IF p_rating IS NULL OR p_rating NOT BETWEEN 1 AND 5 THEN
        RAISE EXCEPTION 'Rating must be between 1 and 5.';
    END IF;

    -- Validate review text
    IF p_review_text IS NULL OR TRIM(p_review_text) = '' THEN
        RAISE EXCEPTION 'Review text cannot be empty.';
    END IF;

    -- Check if member purchased the product
    -- under a completed order
    IF NOT EXISTS (
        SELECT 1
        FROM public.sale_order so
        JOIN public.sale_order_item soi
            ON so.id = soi.sale_order_id
        WHERE so.member_id = p_member_id
          AND soi.product_id = p_product_id
          AND so.status = 'COMPLETED'
    ) THEN
        RAISE EXCEPTION
            'You can only review products from completed orders.';
    END IF;

    -- Insert new review
    INSERT INTO public.review (
        member_id,
        product_id,
        rating,
        review_text
    )
    VALUES (
        p_member_id,
        p_product_id,
        p_rating,
        p_review_text
    )
    RETURNING id INTO v_review_id;

    -- Return the newly created review ID
    RETURN v_review_id;

END;
$$;