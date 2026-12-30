class User
end

class Admin < User
end

admin = Admin.new

puts "--- 探す順番 ---"
puts Admin.ancestors

puts "--- 見つかった場所 ---"
puts "class: #{admin.method(:class).owner}"
puts "puts: #{admin.method(:puts).owner}"
puts "equal?: #{admin.method(:equal?).owner}"

puts "--- Kernelの正体 ---"
puts "Kernel.class: #{Kernel.class}"
puts "Object.superclass: #{Object.superclass}"
