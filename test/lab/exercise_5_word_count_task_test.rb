require "test_helper"
require "rake"

# EJERCICIO 5: procesar una tabla grande sin cargarla completa en memoria.
class Exercise5WordCountTaskTest < ActiveSupport::TestCase
  setup do
    Rails.application.load_tasks unless Rake::Task.task_defined?("lab:word_count")
    Rake::Task["lab:word_count"].reenable

    author = Author.create!(name: "Autor", email: "batch@lab.test")
    Post.create!(title: "A", body: "una dos tres", author: author)
    Post.create!(title: "B", body: "cuatro cinco", author: author)
  end

  test "lib/tasks/lab.rake usa find_each/in_batches en vez de Post.all.each" do
    queries = capture_queries { Rake::Task["lab:word_count"].invoke }

    batched = queries.any? { |sql| sql.match?(/ORDER BY "?posts"?\."?id"?.*LIMIT/i) }
    assert batched,
      "La tarea lab:word_count sigue usando Post.all.each. Con una tabla " \
      "grande eso carga todas las filas en memoria de una sola vez. " \
      "Cambia a Post.find_each { |post| ... }. Ver EXERCISES.md, ejercicio 5."
  end
end
