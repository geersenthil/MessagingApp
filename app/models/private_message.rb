# A direct message. `user` is the recipient, `sender` wrote it.
class PrivateMessage < ApplicationRecord
  belongs_to :user
  belongs_to :sender, class_name: 'User'

  validates :directmessage, presence: true, length: { maximum: 2000 }

  scope :between, lambda { |a, b|
    where(sender_id: a.id, user_id: b.id).or(where(sender_id: b.id, user_id: a.id))
  }

  after_create_commit do
    html = ApplicationController.render(partial: 'shared/message',
                                        locals: { author: sender, body: directmessage, sent_at: created_at })
    DirectChannel.broadcast_to(DirectChannel.key(sender, user), html: html)
  end
end
