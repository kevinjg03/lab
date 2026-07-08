require "test_helper"

# EJERCICIO 4: cargar objetos completos cuando solo hacen falta dos columnas.
class Exercise4AuthorsIndexTest < ActionDispatch::IntegrationTest
  setup do
    Author.create!(name: "Autor Grande", email: "grande@lab.test", bio: "x" * 5000)
  end

  test "GET /authors no trae la columna bio (no la necesita el <select>)" do
    queries = capture_queries { get authors_path }

    assert_response :success
    authors_query = queries.find { |sql| sql.match?(/FROM\s+"?authors"?/i) }
    refute_nil authors_query, "No se encontró ninguna query sobre authors"
    assert_no_match(/"authors"\.\*/, authors_query,
      "AuthorsController#index trae todas las columnas de authors (incluido bio) " \
      "con SELECT *. Usa Author.order(:name).pluck(:id, :name) en vez de .all. " \
      "Ver EXERCISES.md, ejercicio 4.")
  end
end
