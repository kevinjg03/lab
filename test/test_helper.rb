ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...

    # Cuenta las queries SQL (sin contar caché ni queries de esquema)
    # ejecutadas dentro del bloque. Usado por los tests de test/lab
    # para detectar N+1 sin atarse a una estrategia de fix concreta.
    def count_queries(&block)
      capture_queries(&block).size
    end

    # Igual que count_queries, pero devuelve el SQL de cada query para
    # poder inspeccionar qué columnas se pidieron (ver ejercicio 4).
    def capture_queries(&block)
      queries = []
      collector = ->(*, payload) { queries << payload[:sql] unless payload[:cached] || payload[:name] == "SCHEMA" }
      ActiveSupport::Notifications.subscribed(collector, "sql.active_record", &block)
      queries
    end
  end
end
