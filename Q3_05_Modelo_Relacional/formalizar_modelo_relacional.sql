BEGIN;

DO $$
BEGIN

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'addresses'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE addresses
            ADD CONSTRAINT pk_addresses
            PRIMARY KEY (id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'attributes'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE attributes
            ADD CONSTRAINT pk_attributes
            PRIMARY KEY (id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'brands'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE brands
            ADD CONSTRAINT pk_brands
            PRIMARY KEY (id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'categories'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE categories
            ADD CONSTRAINT pk_categories
            PRIMARY KEY (id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'customers'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE customers
            ADD CONSTRAINT pk_customers
            PRIMARY KEY (id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'employees'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE employees
            ADD CONSTRAINT pk_employees
            PRIMARY KEY (id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'fiscal_invoices'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE fiscal_invoices
            ADD CONSTRAINT pk_fiscal_invoices
            PRIMARY KEY (id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'goods_receipt_items'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE goods_receipt_items
            ADD CONSTRAINT pk_goods_receipt_items
            PRIMARY KEY (id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'goods_receipts'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE goods_receipts
            ADD CONSTRAINT pk_goods_receipts
            PRIMARY KEY (id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'locations'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE locations
            ADD CONSTRAINT pk_locations
            PRIMARY KEY (id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'order_items'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE order_items
            ADD CONSTRAINT pk_order_items
            PRIMARY KEY (id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'orders'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE orders
            ADD CONSTRAINT pk_orders
            PRIMARY KEY (id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'payments'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE payments
            ADD CONSTRAINT pk_payments
            PRIMARY KEY (id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'product_variants'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE product_variants
            ADD CONSTRAINT pk_product_variants
            PRIMARY KEY (id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'products'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE products
            ADD CONSTRAINT pk_products
            PRIMARY KEY (id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'purchase_order_items'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE purchase_order_items
            ADD CONSTRAINT pk_purchase_order_items
            PRIMARY KEY (id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'purchase_orders'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE purchase_orders
            ADD CONSTRAINT pk_purchase_orders
            PRIMARY KEY (id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'return_items'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE return_items
            ADD CONSTRAINT pk_return_items
            PRIMARY KEY (id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'returns'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE returns
            ADD CONSTRAINT pk_returns
            PRIMARY KEY (id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'stock_movements'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE stock_movements
            ADD CONSTRAINT pk_stock_movements
            PRIMARY KEY (id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'suppliers'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE suppliers
            ADD CONSTRAINT pk_suppliers
            PRIMARY KEY (id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'product_suppliers'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE product_suppliers
            ADD CONSTRAINT pk_product_suppliers
            PRIMARY KEY (product_variant_id, supplier_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'stock_levels'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE stock_levels
            ADD CONSTRAINT pk_stock_levels
            PRIMARY KEY (product_variant_id, location_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'variant_attribute_values'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE variant_attribute_values
            ADD CONSTRAINT pk_variant_attribute_values
            PRIMARY KEY (product_variant_id, attribute_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'categories'::regclass
          AND conname = 'fk_categories_parent_category'
          AND contype = 'f'
    ) THEN
        ALTER TABLE categories
            ADD CONSTRAINT fk_categories_parent_category
            FOREIGN KEY (parent_category_id)
            REFERENCES categories(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'product_variants'::regclass
          AND conname = 'fk_product_variants_product'
          AND contype = 'f'
    ) THEN
        ALTER TABLE product_variants
            ADD CONSTRAINT fk_product_variants_product
            FOREIGN KEY (product_id)
            REFERENCES products(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'products'::regclass
          AND conname = 'fk_products_brand'
          AND contype = 'f'
    ) THEN
        ALTER TABLE products
            ADD CONSTRAINT fk_products_brand
            FOREIGN KEY (brand_id)
            REFERENCES brands(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'products'::regclass
          AND conname = 'fk_products_category'
          AND contype = 'f'
    ) THEN
        ALTER TABLE products
            ADD CONSTRAINT fk_products_category
            FOREIGN KEY (category_id)
            REFERENCES categories(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'product_suppliers'::regclass
          AND conname = 'fk_product_suppliers_product_variant'
          AND contype = 'f'
    ) THEN
        ALTER TABLE product_suppliers
            ADD CONSTRAINT fk_product_suppliers_product_variant
            FOREIGN KEY (product_variant_id)
            REFERENCES product_variants(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'product_suppliers'::regclass
          AND conname = 'fk_product_suppliers_supplier'
          AND contype = 'f'
    ) THEN
        ALTER TABLE product_suppliers
            ADD CONSTRAINT fk_product_suppliers_supplier
            FOREIGN KEY (supplier_id)
            REFERENCES suppliers(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'variant_attribute_values'::regclass
          AND conname = 'fk_variant_attribute_values_attribute'
          AND contype = 'f'
    ) THEN
        ALTER TABLE variant_attribute_values
            ADD CONSTRAINT fk_variant_attribute_values_attribute
            FOREIGN KEY (attribute_id)
            REFERENCES attributes(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'variant_attribute_values'::regclass
          AND conname = 'fk_variant_attribute_values_product_variant'
          AND contype = 'f'
    ) THEN
        ALTER TABLE variant_attribute_values
            ADD CONSTRAINT fk_variant_attribute_values_product_variant
            FOREIGN KEY (product_variant_id)
            REFERENCES product_variants(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'addresses'::regclass
          AND conname = 'fk_addresses_customer'
          AND contype = 'f'
    ) THEN
        ALTER TABLE addresses
            ADD CONSTRAINT fk_addresses_customer
            FOREIGN KEY (customer_id)
            REFERENCES customers(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'orders'::regclass
          AND conname = 'fk_orders_customer'
          AND contype = 'f'
    ) THEN
        ALTER TABLE orders
            ADD CONSTRAINT fk_orders_customer
            FOREIGN KEY (customer_id)
            REFERENCES customers(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'orders'::regclass
          AND conname = 'fk_orders_location'
          AND contype = 'f'
    ) THEN
        ALTER TABLE orders
            ADD CONSTRAINT fk_orders_location
            FOREIGN KEY (location_id)
            REFERENCES locations(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'orders'::regclass
          AND conname = 'fk_orders_salesperson'
          AND contype = 'f'
    ) THEN
        ALTER TABLE orders
            ADD CONSTRAINT fk_orders_salesperson
            FOREIGN KEY (salesperson_id)
            REFERENCES employees(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'order_items'::regclass
          AND conname = 'fk_order_items_order'
          AND contype = 'f'
    ) THEN
        ALTER TABLE order_items
            ADD CONSTRAINT fk_order_items_order
            FOREIGN KEY (order_id)
            REFERENCES orders(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'order_items'::regclass
          AND conname = 'fk_order_items_product_variant'
          AND contype = 'f'
    ) THEN
        ALTER TABLE order_items
            ADD CONSTRAINT fk_order_items_product_variant
            FOREIGN KEY (product_variant_id)
            REFERENCES product_variants(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'payments'::regclass
          AND conname = 'fk_payments_order'
          AND contype = 'f'
    ) THEN
        ALTER TABLE payments
            ADD CONSTRAINT fk_payments_order
            FOREIGN KEY (order_id)
            REFERENCES orders(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'fiscal_invoices'::regclass
          AND conname = 'fk_fiscal_invoices_order'
          AND contype = 'f'
    ) THEN
        ALTER TABLE fiscal_invoices
            ADD CONSTRAINT fk_fiscal_invoices_order
            FOREIGN KEY (order_id)
            REFERENCES orders(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'returns'::regclass
          AND conname = 'fk_returns_order'
          AND contype = 'f'
    ) THEN
        ALTER TABLE returns
            ADD CONSTRAINT fk_returns_order
            FOREIGN KEY (order_id)
            REFERENCES orders(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'returns'::regclass
          AND conname = 'fk_returns_customer'
          AND contype = 'f'
    ) THEN
        ALTER TABLE returns
            ADD CONSTRAINT fk_returns_customer
            FOREIGN KEY (customer_id)
            REFERENCES customers(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'returns'::regclass
          AND conname = 'fk_returns_received_location'
          AND contype = 'f'
    ) THEN
        ALTER TABLE returns
            ADD CONSTRAINT fk_returns_received_location
            FOREIGN KEY (received_at_location_id)
            REFERENCES locations(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'return_items'::regclass
          AND conname = 'fk_return_items_return'
          AND contype = 'f'
    ) THEN
        ALTER TABLE return_items
            ADD CONSTRAINT fk_return_items_return
            FOREIGN KEY (return_id)
            REFERENCES returns(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'return_items'::regclass
          AND conname = 'fk_return_items_order_item'
          AND contype = 'f'
    ) THEN
        ALTER TABLE return_items
            ADD CONSTRAINT fk_return_items_order_item
            FOREIGN KEY (order_item_id)
            REFERENCES order_items(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'return_items'::regclass
          AND conname = 'fk_return_items_exchange_variant'
          AND contype = 'f'
    ) THEN
        ALTER TABLE return_items
            ADD CONSTRAINT fk_return_items_exchange_variant
            FOREIGN KEY (exchange_variant_id)
            REFERENCES product_variants(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'purchase_orders'::regclass
          AND conname = 'fk_purchase_orders_supplier'
          AND contype = 'f'
    ) THEN
        ALTER TABLE purchase_orders
            ADD CONSTRAINT fk_purchase_orders_supplier
            FOREIGN KEY (supplier_id)
            REFERENCES suppliers(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'purchase_orders'::regclass
          AND conname = 'fk_purchase_orders_buyer'
          AND contype = 'f'
    ) THEN
        ALTER TABLE purchase_orders
            ADD CONSTRAINT fk_purchase_orders_buyer
            FOREIGN KEY (buyer_id)
            REFERENCES employees(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'purchase_orders'::regclass
          AND conname = 'fk_purchase_orders_destination_location'
          AND contype = 'f'
    ) THEN
        ALTER TABLE purchase_orders
            ADD CONSTRAINT fk_purchase_orders_destination_location
            FOREIGN KEY (destination_location_id)
            REFERENCES locations(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'purchase_order_items'::regclass
          AND conname = 'fk_purchase_order_items_purchase_order'
          AND contype = 'f'
    ) THEN
        ALTER TABLE purchase_order_items
            ADD CONSTRAINT fk_purchase_order_items_purchase_order
            FOREIGN KEY (purchase_order_id)
            REFERENCES purchase_orders(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'purchase_order_items'::regclass
          AND conname = 'fk_purchase_order_items_product_variant'
          AND contype = 'f'
    ) THEN
        ALTER TABLE purchase_order_items
            ADD CONSTRAINT fk_purchase_order_items_product_variant
            FOREIGN KEY (product_variant_id)
            REFERENCES product_variants(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'goods_receipts'::regclass
          AND conname = 'fk_goods_receipts_purchase_order'
          AND contype = 'f'
    ) THEN
        ALTER TABLE goods_receipts
            ADD CONSTRAINT fk_goods_receipts_purchase_order
            FOREIGN KEY (purchase_order_id)
            REFERENCES purchase_orders(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'goods_receipts'::regclass
          AND conname = 'fk_goods_receipts_received_by_employee'
          AND contype = 'f'
    ) THEN
        ALTER TABLE goods_receipts
            ADD CONSTRAINT fk_goods_receipts_received_by_employee
            FOREIGN KEY (received_by_employee_id)
            REFERENCES employees(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'goods_receipt_items'::regclass
          AND conname = 'fk_goods_receipt_items_goods_receipt'
          AND contype = 'f'
    ) THEN
        ALTER TABLE goods_receipt_items
            ADD CONSTRAINT fk_goods_receipt_items_goods_receipt
            FOREIGN KEY (goods_receipt_id)
            REFERENCES goods_receipts(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'goods_receipt_items'::regclass
          AND conname = 'fk_goods_receipt_items_purchase_order_item'
          AND contype = 'f'
    ) THEN
        ALTER TABLE goods_receipt_items
            ADD CONSTRAINT fk_goods_receipt_items_purchase_order_item
            FOREIGN KEY (purchase_order_item_id)
            REFERENCES purchase_order_items(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'employees'::regclass
          AND conname = 'fk_employees_primary_location'
          AND contype = 'f'
    ) THEN
        ALTER TABLE employees
            ADD CONSTRAINT fk_employees_primary_location
            FOREIGN KEY (primary_location_id)
            REFERENCES locations(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'stock_levels'::regclass
          AND conname = 'fk_stock_levels_location'
          AND contype = 'f'
    ) THEN
        ALTER TABLE stock_levels
            ADD CONSTRAINT fk_stock_levels_location
            FOREIGN KEY (location_id)
            REFERENCES locations(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'stock_levels'::regclass
          AND conname = 'fk_stock_levels_product_variant'
          AND contype = 'f'
    ) THEN
        ALTER TABLE stock_levels
            ADD CONSTRAINT fk_stock_levels_product_variant
            FOREIGN KEY (product_variant_id)
            REFERENCES product_variants(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'stock_movements'::regclass
          AND conname = 'fk_stock_movements_employee'
          AND contype = 'f'
    ) THEN
        ALTER TABLE stock_movements
            ADD CONSTRAINT fk_stock_movements_employee
            FOREIGN KEY (employee_id)
            REFERENCES employees(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'stock_movements'::regclass
          AND conname = 'fk_stock_movements_location'
          AND contype = 'f'
    ) THEN
        ALTER TABLE stock_movements
            ADD CONSTRAINT fk_stock_movements_location
            FOREIGN KEY (location_id)
            REFERENCES locations(id);
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'stock_movements'::regclass
          AND conname = 'fk_stock_movements_product_variant'
          AND contype = 'f'
    ) THEN
        ALTER TABLE stock_movements
            ADD CONSTRAINT fk_stock_movements_product_variant
            FOREIGN KEY (product_variant_id)
            REFERENCES product_variants(id);
    END IF;

END
$$;

COMMIT;


-- ============================================================
-- CONFERÊNCIA FINAL
-- ============================================================

SELECT
    constraint_type,
    COUNT(*) AS quantidade_constraints
FROM information_schema.table_constraints
WHERE table_schema = 'public'
  AND constraint_type IN (
      'PRIMARY KEY',
      'FOREIGN KEY'
  )
GROUP BY constraint_type
ORDER BY constraint_type;


SELECT
    table_constraints.table_name,
    table_constraints.constraint_name,
    table_constraints.constraint_type,
    STRING_AGG(
        key_column_usage.column_name,
        ', '
        ORDER BY key_column_usage.ordinal_position
    ) AS colunas
FROM information_schema.table_constraints
LEFT JOIN information_schema.key_column_usage
    ON table_constraints.constraint_name
        = key_column_usage.constraint_name
   AND table_constraints.table_schema
        = key_column_usage.table_schema
   AND table_constraints.table_name
        = key_column_usage.table_name
WHERE table_constraints.table_schema = 'public'
  AND table_constraints.constraint_type IN (
      'PRIMARY KEY',
      'FOREIGN KEY'
  )
GROUP BY
    table_constraints.table_name,
    table_constraints.constraint_name,
    table_constraints.constraint_type
ORDER BY
    table_constraints.table_name,
    table_constraints.constraint_type,
    table_constraints.constraint_name;
