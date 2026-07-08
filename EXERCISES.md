# Laboratorio: performance y buenas prácticas en Rails

Esta app tiene 5 problemas de performance metidos a propósito. Cada uno
tiene un test en `test/lab/` que hoy **falla**. Tu trabajo es arreglar el
código de la app (no los tests) hasta que pasen.

## Cómo trabajar

1. Levanta el servidor: `bin/rails server` y navega la app en `http://localhost:3000`.
2. Mira el log de la consola (o el pie de página de cada vista): el gem
   `bullet` te va a avisar ahí mismo cuándo detecta una N+1.
3. Corre un ejercicio puntual: `bin/rails test test/lab/exercise_1_and_2_posts_index_test.rb`
4. Corre todo el laboratorio: `bin/rails test test/lab`
5. Cuando los 5 pasen, terminaste. `SOLUTIONS.md` tiene el fix de referencia
   del instructor — no lo mires hasta intentarlo.

---

## Ejercicio 1 — N+1 clásico (`belongs_to`)

**Dónde:** `app/controllers/posts_controller.rb#index` +
`app/views/posts/index.html.erb`

La vista muestra `post.author.name` para cada post. Como `@posts` no trae
los autores precargados, cada iteración del `each` dispara su propia
query: 1 query para traer los posts + 1 query por post para su autor.
Con 50 posts en pantalla son 51 queries para una sola página.

**Pista:** `Post.includes(:author)`. Investiga la diferencia entre
`includes`, `preload` y `eager_load` — no siempre generan el mismo SQL.

## Ejercicio 2 — N+1 al contar una asociación (`has_many`)

**Mismo lugar que el ejercicio 1.** La vista también llama
`post.comments.size` por cada post. Si el post no tiene los comentarios
precargados, `.size` dispara un `SELECT COUNT(*)` por post.

Hay dos formas válidas de arreglarlo — investiga las dos y elige una:

- **Eager loading:** agregar `:comments` al `includes` del ejercicio 1.
  Una vez que la asociación está cargada en memoria, `.size` no dispara
  ninguna query.
- **`counter_cache`:** agregar una columna `comments_count` a `posts`
  (con una migración) y declarar `belongs_to :post, counter_cache: true`
  en `Comment`. Rails mantiene el contador actualizado en cada
  create/destroy, y `.size` lo lee directo de la columna sin tocar la
  tabla de comentarios. No te olvides de backfillear los posts que ya
  tienen comentarios (`Post.update_all` o un `rails runner`).

**¿Cuándo conviene cada una?** `includes` es más simple pero trae todos
los comentarios a memoria aunque solo quieras el número. `counter_cache`
es más rápido para listas grandes, pero es una columna más que mantener
sincronizada.

## Ejercicio 3 — N+1 anidado a través de una relación many-to-many

**Dónde:** `app/controllers/tags_controller.rb#show` +
`app/views/tags/show.html.erb`

`@tag.posts` ya es una asociación `has_many :through`, así que traer los
posts de un tag es 1 sola query. El problema aparece un nivel más abajo:
la vista imprime `post.author.name` por cada post del tag, y esos autores
no están precargados.

**Pista:** el `includes` no tiene que ir en el modelo, va en la query del
controller: `@tag.posts.includes(:author)`.

## Ejercicio 4 — Traer más datos de los que hacen falta

**Dónde:** `app/controllers/authors_controller.rb#index` +
`app/views/authors/index.html.erb`

Esta pantalla solo necesita `id` y `name` de cada autor para armar un
`<select>`, pero el controller hace `Author.all`, que trae **todas** las
columnas — incluida `bio`, un texto largo que no se usa en la vista. No
es un N+1 (sigue siendo 1 sola query), pero es una query cargando bytes
que nunca se van a usar, multiplicado por cada fila.

**Pista:** `Author.pluck(:id, :name)` devuelve arrays `[id, name]`, no
objetos `Author` — vas a tener que ajustar la vista también. Si en algún
otro lado necesitaras los objetos completos pero con menos columnas, la
alternativa es `.select(:id, :name)`.

## Ejercicio 5 — Cargar una tabla completa en memoria

**Dónde:** `lib/tasks/lab.rake`

La tarea `lab:word_count` recorre **todos** los posts para contar
palabras: `Post.all.each { ... }`. Con 300 posts no se nota, pero
`Post.all` materializa cada fila como objeto Ruby antes de arrancar el
loop — con una tabla de millones de filas esto se come toda la memoria
del proceso (o directamente explota).

Corré la tarea para verla funcionar: `bin/rails lab:word_count`

**Pista:** `Post.find_each { |post| ... }` procesa en lotes de 1000 sin
cargar la tabla entera de una. Si necesitás además saber en qué lote vas,
`find_in_batches` te da el array de cada lote.
