class User
  def greet
    "こんにちは！"
  end

  def role
    "一般ユーザー"
  end
end

class Admin < User
  def role
    "管理者"
  end
end

admin = Admin.new

puts "admin.role: #{admin.role}"
puts "admin.greet: #{admin.greet}"
puts "roleが見つかった場所: #{admin.method(:role).owner}"
puts "greetが見つかった場所: #{admin.method(:greet).owner}"
