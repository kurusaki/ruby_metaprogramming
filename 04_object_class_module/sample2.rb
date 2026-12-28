class User
end

module Greeting
end

puts "User.class: #{User.class}"
puts "Greeting.class: #{Greeting.class}"
puts "Userはnewできる？: #{User.respond_to?(:new)}"
puts "Greetingはnewできる？: #{Greeting.respond_to?(:new)}"
puts "newを定義しているのは: #{User.method(:new).owner}"
puts "define_methodを定義しているのは: #{User.method(:define_method).owner}"
