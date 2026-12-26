class StaticPagesController < ApplicationController
  skip_before_action :require_login

  def home
    return unless logged_in?

    @rooms = Room.order(updated_at: :desc).limit(5)
    @partners = current_user.conversation_partners.first(5)
  end
end
