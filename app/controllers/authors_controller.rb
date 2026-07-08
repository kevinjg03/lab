class AuthorsController < ApplicationController
  # EJERCICIO 4: este selector solo necesita id y name, pero carga el
  # objeto Author completo (todas las columnas, incluido el bio de texto
  # largo) para 30 autores. Revisa EXERCISES.md.
  def index
    @authors = Author.order(:name).all
  end
end
