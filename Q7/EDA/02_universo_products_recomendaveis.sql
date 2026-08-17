SELECT
    products.id AS product_id,
    products.name AS product_name,
    COUNT(product_variants.id) FILTER (
        WHERE product_variants.is_active = TRUE
    ) AS product_variants_active,
    COUNT(product_variants.id) FILTER (
        WHERE product_variants.is_active = FALSE
    ) AS product_variants_inactive

FROM products

INNER JOIN product_variants
    ON product_variants.product_id = products.id

GROUP BY
    products.id,
    products.name

HAVING
    COUNT(product_variants.id) FILTER (
        WHERE product_variants.is_active = TRUE
    ) > 0

ORDER BY
    products.id;