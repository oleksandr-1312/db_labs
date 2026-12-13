USE Labor_SQL;

SELECT name, class 
FROM Ships 
WHERE name = class 
ORDER BY name ASC;

SELECT SUBSTRING_INDEX(TRIM(name), ' ', -1) AS surname 
FROM Passenger 
WHERE SUBSTRING_INDEX(TRIM(name), ' ', -1) LIKE 'C%';

SELECT L1.model AS model_1, L2.model AS model_2, L1.hd, L1.ram 
FROM Laptop L1 
JOIN Laptop L2 ON L1.hd = L2.hd AND L1.ram = L2.ram 
WHERE L1.model > L2.model;

SELECT DISTINCT maker 
FROM Product 
WHERE type = 'PC' AND NOT maker = ANY (
    SELECT maker FROM Product WHERE type = 'Laptop'
);

SELECT DISTINCT maker 
FROM Product 
WHERE type = 'Printer' AND maker IN (
    SELECT maker 
    FROM Product 
    JOIN PC ON Product.model = PC.model 
    WHERE ram = (SELECT MIN(ram) FROM PC)
);

SELECT *, CONCAT('from ', TRIM(town_from), ' to ', TRIM(town_to)) AS route_description 
FROM Trip;

SELECT model, price 
FROM PC 
WHERE price > (SELECT MIN(price) FROM Laptop);

SELECT DISTINCT maker, 
       (SELECT MIN(speed) FROM PC JOIN Product P ON PC.model = P.model WHERE P.maker = Product.maker) AS min_speed 
FROM Product 
WHERE type = 'PC' 
HAVING min_speed >= 500;

WITH agg_outcome AS (
    SELECT point, date, SUM(`out`) AS out_sum 
    FROM Outcome 
    GROUP BY point, date
),
joined_data AS (
    SELECT o1.point AS p1, o1.date AS d1, o1.out_sum, o2.point AS p2, o2.date AS d2, o2.`out` AS out_o 
    FROM agg_outcome o1 
    LEFT JOIN Outcome_o o2 ON o1.point = o2.point AND o1.date = o2.date
    UNION
    SELECT o1.point AS p1, o1.date AS d1, o1.out_sum, o2.point AS p2, o2.date AS d2, o2.`out` AS out_o 
    FROM agg_outcome o1 
    RIGHT JOIN Outcome_o o2 ON o1.point = o2.point AND o1.date = o2.date
)
SELECT COALESCE(p1, p2) AS point, COALESCE(d1, d2) AS date,
       CASE 
           WHEN IFNULL(out_o, 0) > IFNULL(out_sum, 0) THEN 'once a day'
           WHEN IFNULL(out_sum, 0) > IFNULL(out_o, 0) THEN 'more than once a day'
           ELSE 'both'
       END AS text_result
FROM joined_data;

SELECT p.type, p.model, AVG(u.price) AS avg_price
FROM Product p
JOIN (
    SELECT model, price FROM PC
    UNION ALL
    SELECT model, price FROM Laptop
    UNION ALL
    SELECT model, price FROM Printer
) u ON p.model = u.model
GROUP BY p.type, p.model;