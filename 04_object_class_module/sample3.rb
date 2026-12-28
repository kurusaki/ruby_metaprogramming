class User
end

[BasicObject, Object, Module, Class].each do |target|
  puts "#{target}.class: #{target.class}"
  puts "#{target}.superclass: #{target.superclass.inspect}"
end

puts "ObjectはClassのインスタンス？: #{Object.instance_of?(Class)}"
puts "ClassはObjectを継承している？: #{Class < Object}"
puts "UserをObjectとして扱える？: #{User.is_a?(Object)}"
