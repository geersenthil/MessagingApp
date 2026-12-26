# Sample data for local development: `bin/rails db:seed`
# Every demo account uses the password "password".

people = [
  %w[Ada Lovelace ada@example.com],
  %w[Alan Turing alan@example.com],
  %w[Grace Hopper grace@example.com]
].map do |first, last, email|
  User.find_or_create_by!(email: email) do |u|
    u.firstname = first
    u.lastname = last
    u.password = u.password_confirmation = 'password'
  end
end
ada, alan, grace = people

general = Room.find_or_create_by!(name: 'general')
Room.find_or_create_by!(name: 'random')
Room.find_or_create_by!(name: 'book-club')

if general.messages.none?
  general.messages.create!(user: ada, chattext: 'Hello everyone! Welcome to #general.')
  general.messages.create!(user: alan, chattext: 'Glad to be here.')
  general.messages.create!(user: grace, chattext: 'Has anyone found a bug today? 🐛')
end

if PrivateMessage.between(ada, alan).none?
  PrivateMessage.create!(sender: ada, user: alan, directmessage: 'Hi Alan, got a minute?')
  PrivateMessage.create!(sender: alan, user: ada, directmessage: 'Sure, what is up?')
end

puts 'Seeded: log in as ada@example.com / password'
