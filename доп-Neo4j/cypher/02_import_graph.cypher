// Выполнять на пустой базе graph-lab.
// Проверка, что в базе ещё нет вершин
MATCH (n)
RETURN count(n) AS existingNodes;

// Ограничение уникальности идентификатора автора
CREATE CONSTRAINT author_id IF NOT EXISTS
FOR (a:Author)
REQUIRE a.id IS UNIQUE;

// Импорт вершин
LOAD CSV WITH HEADERS
FROM 'file:///nodes.csv' AS row
CALL {
    WITH row
    CREATE (:Author {id: toInteger(row.id)})
} IN TRANSACTIONS OF 1000 ROWS;

// Проверка числа вершин
MATCH (a:Author)
RETURN count(a) AS authors;

// Импорт уникальных неориентированных связей.
// В CSV каждая пара уже приведена к единому порядку ID и не дублируется.
LOAD CSV WITH HEADERS
FROM 'file:///edges.csv' AS row
CALL {
    WITH row
    MATCH (source:Author {id: toInteger(row.source)})
    MATCH (target:Author {id: toInteger(row.target)})
    MERGE (source)-[:COAUTHORED_WITH]->(target)
} IN TRANSACTIONS OF 1000 ROWS;

// Итоговая проверка графа в базе
MATCH (a:Author)
OPTIONAL MATCH (a)-[r:COAUTHORED_WITH]->()
RETURN
    count(DISTINCT a) AS authors,
    count(r) AS relationships;
