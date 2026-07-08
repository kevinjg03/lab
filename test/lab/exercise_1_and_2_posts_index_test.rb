require "test_helper"

# EJERCICIO 1 (N+1 belongs_to) y EJERCICIO 2 (N+1 de conteo / counter_cache).
# Corre solo este archivo con: bin/rails test test/lab/exercise_1_and_2_posts_index_test.rb
class Exercise1And2PostsIndexTest < ActionDispatch::IntegrationTest
  MAX_QUERIES = 6

  setup do
    3.times do |i|
      author = Author.create!(name: "Autor #{i}", email: "autor#{i}@lab.test")
      3.times do |j|
        post = Post.create!(title: "Post #{i}-#{j}", body: "body", author: author)
        2.times { post.comments.create!(commenter_name: "Lector", body: "buen post") }
      end
    end
  end

  test "GET /posts no dispara una query por autor ni por post para contar comentarios" do
    queries = count_queries { get posts_path }

    assert_response :success
    assert_operator queries, :<=, MAX_QUERIES,
      "posts#index disparó #{queries} queries para 9 posts. " \
      "Eso huele a N+1: revisa PostsController#index y usa .includes " \
      "para autor, y counter_cache (o includes de comments) para el conteo. " \
      "Ver EXERCISES.md, ejercicios 1 y 2."
  end
end
