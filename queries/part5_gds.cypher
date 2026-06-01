// ==========================================
// 5.1. PageRank на графі фільмів
// ==========================================

// Крок 1: матеріалізація ребер фільм-фільм через спільних користувачів
MATCH (m1:Movie)<-[r1:RATED]-(u:User)-[r2:RATED]->(m2:Movie)
WHERE r1.rating = 5 AND r2.rating = 5 AND m1.movieId < m2.movieId
WITH m1, m2, count(u) AS weight
WHERE count{ (m1)<-[:RATED]-() } > 50 AND count{ (m2)<-[:RATED]-() } > 50
WITH m1, m2, weight
ORDER BY weight DESC
LIMIT 20000
MERGE (m1)-[co:CO_RATED]-(m2)
SET co.weight = weight;

// Крок 2: створення проєкції
CALL gds.graph.project(
  'movieGraph',
  'Movie',
  { CO_RATED: { orientation: 'UNDIRECTED', properties: 'weight' } }
)
YIELD graphName, nodeCount, relationshipCount;

// Крок 3: запуск PageRank
CALL gds.pageRank.stream('movieGraph', {
  relationshipWeightProperty: 'weight'
})
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).movieId AS movieId, 
       gds.util.asNode(nodeId).title AS title, 
       score
ORDER BY score DESC
LIMIT 10;

// Крок 4: очищення проєкції та тимчасових ребер
CALL gds.graph.drop('movieGraph');
MATCH ()-[co:CO_RATED]-() DELETE co;


// ==========================================
// 5.2. Louvain (Виявлення спільнот)
// ==========================================

// Крок 1: матеріалізація ребер користувач-користувач
MATCH (u1:User)-[r1:RATED]->(m:Movie)<-[r2:RATED]-(u2:User)
WHERE r1.rating = 5 AND r2.rating = 5 AND u1.userId < u2.userId
WITH u1, u2, count(m) AS weight
WITH u1, u2, weight
ORDER BY weight DESC
LIMIT 20000
MERGE (u1)-[sim:SIMILAR]-(u2)
SET sim.weight = weight;

// Крок 2: створення проєкції
CALL gds.graph.project(
  'userSimilarity',
  'User',
  { SIMILAR: { orientation: 'UNDIRECTED', properties: 'weight' } }
)
YIELD graphName, nodeCount, relationshipCount;

// Крок 3: запуск Louvain для підрахунку розмірів спільнот
CALL gds.louvain.stream('userSimilarity', {
  relationshipWeightProperty: 'weight'
})
YIELD nodeId, communityId
WITH communityId, count(nodeId) AS communitySize
RETURN communityId, communitySize
ORDER BY communitySize DESC
LIMIT 10;

// Крок 4: запис спільнот у вузли для аналізу жанрів
CALL gds.louvain.write('userSimilarity', {
  relationshipWeightProperty: 'weight',
  writeProperty: 'community'
})
YIELD modularity, nodePropertiesWritten;

// Крок 5: аналіз топ-3 жанрів для найбільших спільнот
MATCH (u:User)
WITH u.community AS community, count(u) AS communitySize
ORDER BY communitySize DESC
LIMIT 5
MATCH (u:User {community: community})-[r:RATED]->(m:Movie)-[:HAS_GENRE]->(g:Genre)
WHERE r.rating >= 4
WITH community, communitySize, g.name AS genre, count(r) AS genreCount
ORDER BY community, genreCount DESC
WITH community, communitySize, collect(genre + " (" + genreCount + ")")[..3] AS topGenres
RETURN community, communitySize, topGenres
ORDER BY communitySize DESC;

// Крок 6: очищення Louvain проєкції та ребер
CALL gds.graph.drop('userSimilarity');
MATCH ()-[sim:SIMILAR]-() DELETE sim;


// ==========================================
// 5.3. Найкоротший шлях (Dijkstra)
// ==========================================

// Крок 1: відтворюємо ребра та проєкцію (якщо видалили)
MATCH (u1:User)-[r1:RATED]->(m:Movie)<-[r2:RATED]-(u2:User)
WHERE r1.rating = 5 AND r2.rating = 5 AND u1.userId < u2.userId
WITH u1, u2, count(m) AS weight
WITH u1, u2, weight
ORDER BY weight DESC
LIMIT 20000
MERGE (u1)-[sim:SIMILAR]-(u2)
SET sim.weight = weight;

CALL gds.graph.project(
  'userGraph',
  'User',
  { SIMILAR: { orientation: 'UNDIRECTED', properties: 'weight' } }
)
YIELD graphName, nodeCount, relationshipCount;

// Крок 2: запуск алгоритму Dijkstra для пошуку найкоротшого шляху між користувачами 1285 та 5795
MATCH (source:User {userId: 1285}), (target:User {userId: 5795})
CALL gds.shortestPath.dijkstra.stream('userGraph', {
  sourceNode: source,
  targetNode: target,
  relationshipWeightProperty: 'weight'
})
YIELD index, sourceNode, targetNode, totalCost, nodeIds, costs
RETURN index, totalCost, [nodeId in nodeIds | gds.util.asNode(nodeId).userId] AS userIds;

// Крок 3: очищення
CALL gds.graph.drop('userGraph');
MATCH ()-[sim:SIMILAR]-() DELETE sim;
MATCH (u:User) REMOVE u.community;
