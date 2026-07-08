# Genera datos suficientes para que el problema de N+1 sea visible y doloroso.
# Sin gems externas: nombres armados combinando arrays con Array#sample.

FIRST_NAMES = %w[Ana Luis Marta Carlos Sofia Diego Elena Pablo Laura Jorge Valentina Mateo Camila Andres Paula Ricardo Daniela Hugo Ines Tomas]
LAST_NAMES  = %w[Garcia Rodriguez Martinez Lopez Perez Gomez Sanchez Diaz Torres Ramirez Flores Vega Castro Reyes Ortiz]
TAG_NAMES   = %w[rails ruby performance testing databases activerecord frontend deployment security refactoring api graphql caching devops opensource]
WORDS       = %w[refactor query cache index modelo controlador servicio vista performance escalabilidad arquitectura testing deploy]

puts "Limpiando datos..."
Tagging.delete_all
Comment.delete_all
Post.delete_all
Tag.delete_all
Author.delete_all

puts "Creando autores..."
authors = 30.times.map do |i|
  name = "#{FIRST_NAMES.sample} #{LAST_NAMES.sample}"
  Author.create!(name: name, email: "autor#{i}@example.com", bio: "Bio de #{name}.")
end

puts "Creando tags..."
tags = TAG_NAMES.map { |name| Tag.create!(name: name) }

puts "Creando posts, comentarios y tags asociados..."
300.times do |i|
  post = Post.create!(
    title: "#{WORDS.sample.capitalize} #{WORDS.sample} ##{i}",
    body: (WORDS.sample(6) + WORDS.sample(6)).join(" ").capitalize + ".",
    author: authors.sample,
    published_at: [ nil, rand(1..365).days.ago ].sample
  )

  rand(0..8).times do
    post.comments.create!(
      commenter_name: "#{FIRST_NAMES.sample} #{LAST_NAMES.sample}",
      body: WORDS.sample(8).join(" ").capitalize + "."
    )
  end

  tags.sample(rand(1..3)).each { |tag| post.tags << tag unless post.tags.include?(tag) }
end

puts "Listo: #{Author.count} autores, #{Post.count} posts, #{Comment.count} comentarios, #{Tag.count} tags, #{Tagging.count} taggings."
