# Chatify

A simple Ruby on Rails chat app. Create an account, then chat with others in public **rooms** or through private **direct messages**. Messages appear live (via Action Cable WebSockets), with no page refresh.

## Features

- Sign up, log in, edit or delete your profile
- Public chat rooms anyone can create and join
- One-to-one direct messages with an inbox of your conversations
- Real-time delivery in rooms and DMs
- Avatars (initials, or your Gravatar if you have one)
- Responsive layout that works on phones

## Running it locally

Requires Ruby 3.0.1 and SQLite. No Node.js or Yarn needed.

```sh
bundle install
bin/rails db:prepare   # creates the database and loads sample data
bin/rails server
```

Then open http://localhost:3000. The sample data includes three accounts:
`ada@example.com`, `alan@example.com` and `grace@example.com`, all with the password `password`.
To see real-time chat, log in as two different users in two browsers (or a normal and a private window).

## Tests

```sh
bin/rails test
```
