// 1. Версия Neo4j и редакция
CALL dbms.components()
YIELD name, versions, edition
RETURN name, versions, edition;

// 2. Версия Graph Data Science
RETURN gds.version() AS gdsVersion;

// 3. Проверка алгоритмов, используемых в работе
CALL gds.list()
YIELD name
WHERE name IN [
    'gds.betweenness.stream',
    'gds.wcc.stream',
    'gds.louvain.stream'
]
RETURN name
ORDER BY name;
