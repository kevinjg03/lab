class TagsController < ApplicationController
  # Este conteo ya usa una sola query agregada (GROUP BY) a propósito,
  # como contraste con el N+1 que vas a resolver en #show.
  def index
    @post_counts = Tag.left_joins(:posts).group(:id).count(:"posts.id")
    @tags = Tag.order(:name)
  end

  # EJERCICIO 3: N+1 anidado a través de una relación many-to-many.
  # Revisa app/views/tags/show.html.erb y EXERCISES.md.
  def show
    @tag = Tag.find(params[:id])
    @posts = @tag.posts.order(:title)
  end
end
