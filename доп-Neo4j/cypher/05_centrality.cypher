// Топ-10 по степени (числу непосредственных соседей)
CALL gds.degree.stream('caGrQc')
YIELD nodeId, score
WITH gds.util.asNode(nodeId) AS author, score
RETURN author.id AS authorId, toInteger(score) AS degree
ORDER BY degree DESC, authorId ASC
LIMIT 10;

// Топ-10 по центральности посредничества
CALL gds.betweenness.stream('caGrQc')
YIELD nodeId, score
WITH gds.util.asNode(nodeId) AS author, score
RETURN author.id AS authorId, score AS betweenness
ORDER BY betweenness DESC, authorId ASC
LIMIT 10;

// Сравнение двух топ-10 и поиск общих авторов
CALL {
    CALL gds.degree.stream('caGrQc')
    YIELD nodeId, score
    WITH gds.util.asNode(nodeId) AS author, score
    ORDER BY score DESC, author.id ASC
    LIMIT 10
    RETURN collect({authorId: author.id, score: toInteger(score)}) AS degreeTop
}
CALL {
    CALL gds.betweenness.stream('caGrQc')
    YIELD nodeId, score
    WITH gds.util.asNode(nodeId) AS author, score
    ORDER BY score DESC, author.id ASC
    LIMIT 10
    RETURN collect({authorId: author.id, score: score}) AS betweennessTop
}
WITH
    degreeTop,
    betweennessTop,
    [d IN degreeTop
        WHERE d.authorId IN [b IN betweennessTop | b.authorId]
        | d.authorId
    ] AS commonAuthors,
    [d IN degreeTop | {
        metric: 'Degree', authorId: d.authorId, value: d.score
    }]
    +
    [b IN betweennessTop | {
        metric: 'Betweenness', authorId: b.authorId, value: b.score
    }] AS allRows
UNWIND allRows AS row
RETURN
    row.metric AS metric,
    row.authorId AS authorId,
    row.value AS score,
    commonAuthors
ORDER BY metric, score DESC;
