// Проверка первых пяти вершин
LOAD CSV WITH HEADERS
FROM 'file:///nodes.csv' AS row
RETURN row.id AS id
LIMIT 5;

// Проверка первых пяти рёбер
LOAD CSV WITH HEADERS
FROM 'file:///edges.csv' AS row
RETURN row.source AS source, row.target AS target
LIMIT 5;

// Проверка первых пяти случайных пар
LOAD CSV WITH HEADERS
FROM 'file:///pairs.csv' AS row
RETURN row.source AS source, row.target AS target
LIMIT 5;

// Проверка количества пар
LOAD CSV WITH HEADERS
FROM 'file:///pairs.csv' AS row
RETURN count(row) AS totalPairs;
