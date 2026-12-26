# A message posted in a public chat room.
class Message < ApplicationRecord
  belongs_to :room, inverse_of: :messages
  belongs_to :user

  validates :chattext, presence: true, length: { maximum: 2000 }

  after_create_commit do
    RoomChannel.broadcast_to(room, html: ApplicationController.render(partial: 'shared/message',
                                                                      locals: { author: user, body: chattext, sent_at: created_at }))
  end
end
