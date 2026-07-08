require "test_helper"

# EJERCICIO 3: N+1 anidado a través de una relación many-to-many (Tag -> Post -> Author).
class Exercise3TagsShowTest < ActionDispatch::IntegrationTest
  MAX_QUERIES = 4

  setup do
    @tag = Tag.create!(name: "rails-lab")
    4.times do |i|
      author = Author.create!(name: "Autor #{i}", email: "tag-autor#{i}@lab.test")
      post = Post.create!(title: "Post con tag #{i}", body: "body", author: author)
      post.tags << @tag
    end
  end

  test "GET /tags/:id no dispara una query por autor" do
    queries = count_queries { get tag_path(@tag) }

    assert_response :success
    assert_operator queries, :<=, MAX_QUERIES,
      "tags#show disparó #{queries} queries para 4 posts. " \
      "Revisa TagsController#show: @tag.posts.includes(:author). " \
      "Ver EXERCISES.md, ejercicio 3."
  end
end
