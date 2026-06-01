// Запит 1. Знайти всі фільми жанру «Thriller» із середнім рейтингом вище 4.0
MATCH (m:Movie)-[:HAS_GENRE]->(g:Genre {name: "Thriller"})
MATCH (u:User)-[r:RATED]->(m)
WITH m, avg(r.rating) AS avgRating, count(r) AS ratingCount
WHERE avgRating > 4.0
RETURN m.movieId AS movieId, m.title AS title, m.year AS year, avgRating, ratingCount
ORDER BY avgRating DESC
LIMIT 10;

// Запит 2. Знайти користувачів, які поставили оцінку 5 більш ніж 50 фільмам
MATCH (u:User)-[r:RATED]->(m:Movie)
WHERE r.rating = 5
WITH u, count(m) AS countFiveStars
WHERE countFiveStars > 50
RETURN u.userId AS userId, u.gender AS gender, u.age AS age, countFiveStars
ORDER BY countFiveStars DESC
LIMIT 10;

// Запит 3. Знайти фільми, які обидва користувачі (наприклад, userId=1 і userId=2) оцінили високо (рейтинг ≥ 4)
MATCH (u1:User {userId: 1})-[r1:RATED]->(m:Movie)<-[r2:RATED]-(u2:User {userId: 2})
WHERE r1.rating >= 4 AND r2.rating >= 4
RETURN m.movieId AS movieId, m.title AS title, r1.rating AS ratingUser1, r2.rating AS ratingUser2;

// Запит 4. Знайти жанри, чиї фільми стабільно отримують високі оцінки — середній рейтинг і кількість оцінок
MATCH (g:Genre)<-[:HAS_GENRE]-(m:Movie)<-[r:RATED]-(u:User)
WITH g, avg(r.rating) AS avgRating, count(r) AS ratingCount
RETURN g.name AS genre, avgRating, ratingCount
ORDER BY avgRating DESC;

// Запит 5. Рекомендація «користувачі зі схожими смаками також дивилися»
// Для заданого користувача (userId=1) знайти фільми, які він ще не дивився, але високо оцінили користувачі з подібними смаками
MATCH (u:User {userId: 1})-[r1:RATED]->(m:Movie)<-[r2:RATED]-(peer:User)
WHERE r1.rating >= 4 AND r2.rating >= 4 AND u <> peer
WITH u, peer, count(m) AS sharedHighRatedMovies
WHERE sharedHighRatedMovies >= 5
MATCH (peer)-[r3:RATED]->(recMovie:Movie)
WHERE r3.rating >= 4 AND NOT EXISTS { (u)-[:RATED]->(recMovie) }
WITH recMovie, avg(r3.rating) AS recommendationScore, count(peer) AS recommendedByCount
RETURN recMovie.movieId AS movieId, recMovie.title AS title, recommendationScore, recommendedByCount
ORDER BY recommendationScore DESC, recommendedByCount DESC
LIMIT 10;

// Запит 6. Знайти найкоротший ланцюжок зв’язку між двома користувачами (наприклад, userId=1 та userId=99) через спільні фільми
MATCH p = shortestPath((u1:User {userId: 1})-[:RATED*]-(u2:User {userId: 99}))
RETURN [node in nodes(p) | coalesce(node.title, node.userId)] AS pathNodes, length(p) AS pathLength;
