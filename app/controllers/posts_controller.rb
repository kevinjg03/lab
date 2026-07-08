class PostsController < ApplicationController
  # EJERCICIO 1 y 2: esta acción tiene dos problemas de N+1 a propósito.
  # Revisa app/views/posts/index.html.erb para ver qué datos usa la vista
  # y luego lee EXERCISES.md para las pistas.
  def index
    @posts = Post.order(created_at: :desc).limit(50)
  end

  def show
    @post = Post.includes(:author, :comments, :tags).find(params[:id])
  end
end
