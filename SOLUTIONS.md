# Soluciones (para el instructor)

No compartas este archivo con los estudiantes antes de que intenten el
laboratorio. Ver `EXERCISES.md` para el enunciado de cada ejercicio.

## Ejercicio 1 y 2

`app/controllers/posts_controller.rb`:

```ruby
def index
  @posts = Post.includes(:author, :comments).order(created_at: :desc).limit(50)
end
```

Con esto la vista sin cambios ya queda en 3 queries (posts, autores,
comentarios) en vez de 1 + 50 + 50.

Alternativa para el ejercicio 2 con `counter_cache` (más rápida en listas
grandes, más trabajo de setup):

```bash
bin/rails g migration AddCommentsCountToPosts comments_count:integer
```

```ruby
# en la migración generada
def change
  add_column :posts, :comments_count, :integer, null: false, default: 0
  reversible do |dir|
    dir.up { Post.reset_column_information; Post.find_each { |p| Post.reset_counters(p.id, :comments) } }
  end
end
```

```ruby
# app/models/comment.rb
belongs_to :post, counter_cache: true
```

## Ejercicio 3

`app/controllers/tags_controller.rb`:

```ruby
def show
  @tag = Tag.find(params[:id])
  @posts = @tag.posts.includes(:author).order(:title)
end
```

## Ejercicio 4

`app/controllers/authors_controller.rb`:

```ruby
def index
  @authors = Author.order(:name).pluck(:id, :name)
end
```

`app/views/authors/index.html.erb`:

```erb
<% @authors.each do |id, name| %>
  <option value="<%= id %>"><%= name %></option>
<% end %>
```

## Ejercicio 5

`lib/tasks/lab.rake`:

```ruby
Post.find_each { |post| total += post.body.to_s.split.size }
```

## Verificación

```bash
bin/rails test test/lab
```

Los 5 tests deben pasar con las soluciones de arriba. Todos verifican
comportamiento (cantidad de queries SQL disparadas o el SQL exacto vía
`ActiveSupport::Notifications`), no implementación exacta — cualquier fix
razonable que baje el número de queries pasa el bound, no hace falta
copiar el código literal de esta guía.
