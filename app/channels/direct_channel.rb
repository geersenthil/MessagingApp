# One stream per pair of users, so both people in a DM see new messages live.
class DirectChannel < ApplicationCable::Channel
  def self.key(a, b)
    "dm:#{[a.id, b.id].sort.join(':')}"
  end

  def subscribed
    other = User.find_by(id: params[:user_id])
    other ? stream_for(self.class.key(current_user, other)) : reject
  end
end
