# Rails N+1 Lab

Proyecto base para el laboratorio de la clase de buenas prácticas en Ruby
on Rails. Blog simple (autores, posts, comentarios, tags) con 5 problemas
de performance metidos a propósito para que los resuelvas.

## Setup

Requiere Ruby 3.2+ y Rails 8.

```bash
bundle install
bin/rails db:setup   # crea la DB, corre migraciones y siembra datos
bin/rails server
```

Abrí `http://localhost:3000`.

## El laboratorio

Ver [EXERCISES.md](EXERCISES.md) — 5 ejercicios, cada uno con un test que
falla hasta que lo resuelvas:

```bash
bin/rails test test/lab
```

El gem `bullet` está activo en development y va a avisarte en el log y al
pie de cada página cuándo detecta una N+1, además de los tests.

## Estructura

- `app/models` — Author, Post, Comment, Tag, Tagging (many-to-many vía `has_many :through`)
- `app/controllers` / `app/views` — Posts, Authors, Tags
- `db/seeds.rb` — 30 autores, 300 posts, ~1200 comentarios, 15 tags
- `lib/tasks/lab.rake` — tarea de batch processing (ejercicio 5)
- `test/lab/` — un test por ejercicio, no los edites
