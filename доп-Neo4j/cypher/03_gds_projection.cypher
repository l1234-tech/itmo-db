// Создание проекции GDS с неориентированными связями
CALL gds.graph.project(
    'caGrQc',
    'Author',
    {
        COAUTHORED_WITH: {
            orientation: 'UNDIRECTED'
        }
    }
)
YIELD graphName, nodeCount, relationshipCount, projectMillis
RETURN graphName, nodeCount, relationshipCount, projectMillis;

// Проверка существующей проекции
CALL gds.graph.list()
YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;
