require 'test_helper'

class ChatFlowTest < ActionDispatch::IntegrationTest
  include ActionCable::TestHelper

  def log_in_as(user)
    post login_path, params: { email: user.email, password: 'password' }
  end

  test 'logged-out visitors see the landing page and are sent to login elsewhere' do
    get root_path
    assert_response :success
    assert_select 'h1', /real time/

    get rooms_path
    assert_redirected_to login_path
  end

  test 'sign up logs you in' do
    assert_difference 'User.count', 1 do
      post users_path, params: { user: { firstname: 'Grace', lastname: 'Hopper', email: 'grace@example.com',
                                         password: 'secret1', password_confirmation: 'secret1' } }
    end
    assert_redirected_to root_path
    follow_redirect!
    assert_select 'h1', /Hi Grace/
  end

  test 'invalid sign up shows errors' do
    post users_path, params: { user: { firstname: '', lastname: '', email: 'bad', password: '1' } }
    assert_response :unprocessable_entity
    assert_select '.form-errors'
  end

  test 'bad login is rejected' do
    post login_path, params: { email: 'ada@example.com', password: 'wrong' }
    assert_response :unprocessable_entity
  end

  test 'posting in a room goes to that room, not the first one' do
    log_in_as users(:ada)
    room = rooms(:random)
    assert_difference -> { room.messages.count }, 1 do
      post room_messages_path(room), params: { message: { chattext: 'hey random' } }, xhr: true
    end
    assert_response :created

    get room_path(room)
    assert_response :success
    assert_select '.bubble', 'hey random'
  end

  test 'broadcasts new room messages' do
    log_in_as users(:ada)
    room = rooms(:general)
    assert_broadcasts(RoomChannel.broadcasting_for(room), 1) do
      post room_messages_path(room), params: { message: { chattext: 'live!' } }, xhr: true
    end
  end

  test 'blank messages are not saved' do
    log_in_as users(:ada)
    assert_no_difference 'Message.count' do
      post room_messages_path(rooms(:general)), params: { message: { chattext: '' } }, xhr: true
    end
  end

  test 'creating rooms, including duplicate names' do
    log_in_as users(:ada)
    post rooms_path, params: { room: { name: 'books' } }
    assert_redirected_to room_path(Room.find_by(name: 'books'))

    post rooms_path, params: { room: { name: 'GENERAL' } }
    assert_response :unprocessable_entity
  end

  test 'direct messages between two users' do
    log_in_as users(:alan)
    ada = users(:ada)
    post conversation_path(ada), params: { private_message: { directmessage: 'Hi Ada!' } }, xhr: true
    assert_response :created

    get conversation_path(ada)
    assert_response :success
    assert_select '.bubble', 'Hi Alan'
    assert_select '.bubble', 'Hi Ada!'

    get inbox_path
    assert_select '.sidebar-item', /Ada Lovelace/
  end

  test 'users can only edit themselves and can update without a password' do
    log_in_as users(:ada)
    patch user_path(users(:alan)), params: { user: { firstname: 'Hacked' } }
    assert_redirected_to users_path
    assert_equal 'Alan', users(:alan).reload.firstname

    patch user_path(users(:ada)), params: { user: { firstname: 'Augusta', password: '', password_confirmation: '' } }
    assert_redirected_to user_path(users(:ada))
    assert_equal 'Augusta', users(:ada).reload.firstname
  end

  test 'deleting an account removes its messages' do
    log_in_as users(:ada)
    assert_difference ['User.count', 'Message.count', 'PrivateMessage.count'], -1 do
      delete user_path(users(:ada))
    end
  end
end
