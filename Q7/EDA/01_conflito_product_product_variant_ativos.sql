WITH validacao_produtos AS (
    SELECT
        products.id AS product_id,
        products.name AS product_name,
        products.is_active AS product_is_active,
        products.updated_at AS product_updated_at,

        COUNT(product_variants.id) AS quantidade_variants,

        COUNT(product_variants.id) FILTER (
            WHERE product_variants.is_active = TRUE
        ) AS variants_active,

        COUNT(product_variants.id) FILTER (
            WHERE product_variants.is_active = FALSE
        ) AS variants_inactive,

        MIN(product_variants.updated_at)
            AS primeira_variant_updated_at,

        MAX(product_variants.updated_at)
            AS ultima_variant_updated_at

    FROM products

    LEFT JOIN product_variants
        ON product_variants.product_id = products.id

    GROUP BY
        products.id,
        products.name,
        products.is_active,
        products.updated_at
)

SELECT
    *,

    CASE
        WHEN product_is_active = FALSE
             AND variants_active > 0
            THEN 'PRODUCT INATIVO / VARIANT ATIVA'

        WHEN product_is_active = TRUE
             AND variants_active = 0
            THEN 'PRODUCT ATIVO / SEM VARIANT ATIVA'

        ELSE 'SEM DIVERGENCIA RELEVANTE'
    END AS situacao_is_active

FROM validacao_produtos

WHERE
       (product_is_active = FALSE AND variants_active > 0)
    OR (product_is_active = TRUE AND variants_active = 0)

ORDER BY
    situacao_is_active,
    product_id;