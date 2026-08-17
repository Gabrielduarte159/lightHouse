CREATE OR REPLACE VIEW calendario_orders_pos_paid AS

SELECT
    calendario.data,
    calendario.dia_semana,

    orders.id AS order_id,
    COALESCE(orders.total, 0) AS total,

    orders.salesperson_id,
    employees.full_name AS salesperson_name,

    orders.location_id,
    locations.name AS location_name,
    locations.city AS city_name,
    locations.state

FROM dim_calendario AS calendario

LEFT JOIN orders
    ON orders.placed_at::date = calendario.data
   AND LOWER(orders.channel) = 'pos'
   AND orders.status = 'paid'

LEFT JOIN employees
    ON employees.id = orders.salesperson_id

LEFT JOIN locations
    ON locations.id = orders.location_id;
