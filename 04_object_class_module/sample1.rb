class User
end

def print_superclasses(start_class)
  current = start_class

  until current.nil?
    puts current
    current = current.superclass
  end
end

puts "--- Userからたどる ---"
print_superclasses(User)

puts "--- Classからたどる ---"
print_superclasses(Class)
