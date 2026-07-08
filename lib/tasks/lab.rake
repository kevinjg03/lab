namespace :lab do
  desc "EJERCICIO 5: cuenta palabras en el body de todos los posts. Usa Post.all.each a propósito: con una tabla grande, esto carga cada fila completa en memoria de una sola vez. Cambia a find_each/in_batches."
  task word_count: :environment do
    total = 0
    Post.all.each { |post| total += post.body.to_s.split.size }
    puts "Total de palabras: #{total}"
  end
end
