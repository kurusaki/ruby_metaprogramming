class User
  def introduce
    "ユーザーです。"
  end
end

class Admin < User
  def introduce
    super + "管理者でもあります。"
  end
end

admin = Admin.new

puts admin.introduce

begin
  admin.fly
rescue NoMethodError => error
  puts "エラー: #{error.class}"
  puts error.message
end
