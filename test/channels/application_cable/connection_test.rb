require 'test_helper'

class ApplicationCable::ConnectionTest < ActionCable::Connection::TestCase
  test 'rejects connections without a logged-in session' do
    assert_reject_connection { connect }
  end
end
